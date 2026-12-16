// Edge Function — envoie les notifications push arrivées à échéance.
// Appelée chaque minute par pg_cron (cf. supabase/notifications_schema.sql).
//
// Déploiement (le JWT est remplacé par un secret partagé) :
//   supabase functions deploy send-notifications --no-verify-jwt
//   supabase secrets set VAPID_PUBLIC_KEY=... VAPID_PRIVATE_KEY=... \
//     VAPID_SUBJECT=mailto:toi@exemple.fr
// L'appelant (pg_cron) s'authentifie avec le secret « cron_secret » du Vault,
// vérifié via la fonction SQL verify_cron_secret().
//
// Notifications natives iOS (APNs) — facultatif, activé si les 4 secrets existent :
//   supabase secrets set APNS_KEY_P8="$(cat AuthKey_XXXXXXXXXX.p8)" \
//     APNS_KEY_ID=XXXXXXXXXX APNS_TEAM_ID=YYYYYYYYYY \
//     APNS_BUNDLE_ID=com.novaparticipations.petitvote
//
// SUPABASE_URL et SUPABASE_SERVICE_ROLE_KEY sont fournis automatiquement.

import { createClient } from 'jsr:@supabase/supabase-js@2'
import webpush from 'npm:web-push@3.6.7'

const supabase = createClient(
  Deno.env.get('SUPABASE_URL')!,
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
)

webpush.setVapidDetails(
  Deno.env.get('VAPID_SUBJECT')!,
  Deno.env.get('VAPID_PUBLIC_KEY')!,
  Deno.env.get('VAPID_PRIVATE_KEY')!,
)

// ── APNs (iOS natif) ────────────────────────────────────────
const APNS_KEY_P8 = Deno.env.get('APNS_KEY_P8')
const APNS_KEY_ID = Deno.env.get('APNS_KEY_ID')
const APNS_TEAM_ID = Deno.env.get('APNS_TEAM_ID')
const APNS_BUNDLE_ID = Deno.env.get('APNS_BUNDLE_ID')
const apnsEnabled = !!(APNS_KEY_P8 && APNS_KEY_ID && APNS_TEAM_ID && APNS_BUNDLE_ID)

function b64url(data: ArrayBuffer | string): string {
  const bytes = typeof data === 'string' ? new TextEncoder().encode(data) : new Uint8Array(data)
  let bin = ''
  for (const b of bytes) bin += String.fromCharCode(b)
  return btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '')
}

let apnsKey: CryptoKey | null = null
let apnsJwt: { token: string; at: number } | null = null
let apnsJwtPending: Promise<string> | null = null

async function signApnsToken(): Promise<string> {
  if (!apnsKey) {
    // Le secret peut contenir de vrais retours à la ligne ou des « \n » littéraux.
    const pem = APNS_KEY_P8!.replace(/\\n/g, '\n')
    const der = Uint8Array.from(
      atob(pem.replace(/-----[^-]+-----/g, '').replace(/\s+/g, '')),
      (c) => c.charCodeAt(0),
    )
    apnsKey = await crypto.subtle.importKey('pkcs8', der, { name: 'ECDSA', namedCurve: 'P-256' }, false, ['sign'])
  }
  const now = Math.floor(Date.now() / 1000)
  const unsigned = `${b64url(JSON.stringify({ alg: 'ES256', kid: APNS_KEY_ID }))}.${b64url(JSON.stringify({ iss: APNS_TEAM_ID, iat: now }))}`
  // WebCrypto renvoie la signature au format brut r||s, attendu par JWT.
  const sig = await crypto.subtle.sign({ name: 'ECDSA', hash: 'SHA-256' }, apnsKey, new TextEncoder().encode(unsigned))
  apnsJwt = { token: `${unsigned}.${b64url(sig)}`, at: Date.now() }
  return apnsJwt.token
}

// JWT ES256 signé avec la clé .p8 ; Apple demande de le renouveler entre 20 et 60 min,
// et refuse (TooManyProviderTokenUpdates) un jeton régénéré plus d'une fois par 20 min.
// Les envois sont parallèles : la génération est donc partagée via une promesse unique,
// sinon chaque envoi concurrent fabriquerait son propre jeton.
function apnsToken(): Promise<string> {
  if (apnsJwt && Date.now() - apnsJwt.at < 40 * 60 * 1000) return Promise.resolve(apnsJwt.token)
  apnsJwtPending ??= signApnsToken().finally(() => { apnsJwtPending = null })
  return apnsJwtPending
}

// Envoie une notification à un token ; renvoie 'ok', 'dead' (token à supprimer) ou 'error'.
async function sendApns(token: string, n: Planning, host: string): Promise<{ result: 'ok' | 'dead' | 'bad' | 'error'; reason?: string }> {
  const res = await fetch(`https://${host}/3/device/${token}`, {
    method: 'POST',
    headers: {
      authorization: `bearer ${await apnsToken()}`,
      'apns-topic': APNS_BUNDLE_ID!,
      'apns-push-type': 'alert',
      'apns-priority': '10',
      'apns-expiration': String(Math.floor(Date.now() / 1000) + 60 * 60 * 6),
      'apns-collapse-id': n.id.slice(0, 64),
    },
    body: JSON.stringify({
      aps: { alert: { title: n.titre, body: n.message }, sound: 'default' },
      url: n.lien || '/',
      tag: n.categorie,
    }),
  })
  if (res.ok) {
    await res.body?.cancel()
    return { result: 'ok' }
  }
  const reason = ((await res.json().catch(() => ({}))) as { reason?: string }).reason
  if (res.status === 410 || reason === 'Unregistered' || reason === 'DeviceTokenNotForTopic') return { result: 'dead', reason }
  // BadDeviceToken : le plus souvent un token « sandbox » (build Xcode de dev) envoyé en production.
  if (reason === 'BadDeviceToken') return { result: 'bad', reason }
  return { result: 'error', reason }
}

// Production d'abord (TestFlight / App Store) ; si le token est refusé, on tente le sandbox (builds de dev).
async function sendApnsAuto(token: string, n: Planning): Promise<{ result: 'ok' | 'dead' | 'error'; reason?: string }> {
  let prod = await sendApns(token, n, 'api.push.apple.com')
  // Erreur passagère côté Apple (limitation, 5xx…) : une seule nouvelle tentative après une courte pause.
  if (prod.result === 'error') {
    await new Promise((r) => setTimeout(r, 2000))
    prod = await sendApns(token, n, 'api.push.apple.com')
  }
  if (prod.result !== 'bad') return prod as { result: 'ok' | 'dead' | 'error'; reason?: string }
  const sandbox = await sendApns(token, n, 'api.sandbox.push.apple.com')
  if (sandbox.result === 'bad') return { result: 'dead', reason: 'BadDeviceToken' }
  return sandbox as { result: 'ok' | 'dead' | 'error'; reason?: string }
}

const BATCH = 25
const PAGE = 1000

interface Planning {
  id: string
  categorie: string
  titre: string
  message: string
  lien: string
}

// Envoie une notification à tous les abonnés ; renvoie le nombre d'appareils atteints.
async function broadcast(n: Planning): Promise<number> {
  const payload = JSON.stringify({ title: n.titre, body: n.message, url: n.lien || '/', tag: n.categorie })
  let delivered = 0
  const dead: string[] = []

  for (let from = 0; ; from += PAGE) {
    const { data, error } = await supabase
      .from('push_subscriptions')
      .select('id,endpoint,p256dh,auth')
      .order('created_at')
      .range(from, from + PAGE - 1)
    if (error) throw error
    if (!data || data.length === 0) break

    for (let i = 0; i < data.length; i += BATCH) {
      await Promise.all(data.slice(i, i + BATCH).map(async (sub) => {
        try {
          await webpush.sendNotification(
            { endpoint: sub.endpoint, keys: { p256dh: sub.p256dh, auth: sub.auth } },
            payload,
            { TTL: 60 * 60 * 6, urgency: 'normal' },
          )
          delivered++
        } catch (e) {
          const code = (e as { statusCode?: number }).statusCode
          if (code === 404 || code === 410) dead.push(sub.id) // abonnement expiré / révoqué
          else console.error('[send-notifications] push failed', code, (e as Error).message)
        }
      }))
    }
    if (data.length < PAGE) break
  }

  if (dead.length) await supabase.from('push_subscriptions').delete().in('id', dead)

  // iOS natif (APNs)
  if (apnsEnabled) {
    await apnsToken() // un seul jeton, créé avant les envois parallèles
    const deadTokens: string[] = []
    for (let from = 0; ; from += PAGE) {
      const { data, error } = await supabase
        .from('device_tokens')
        .select('id,token')
        .order('created_at')
        .range(from, from + PAGE - 1)
      if (error) throw error
      if (!data || data.length === 0) break

      for (let i = 0; i < data.length; i += BATCH) {
        await Promise.all(data.slice(i, i + BATCH).map(async (d) => {
          try {
            const r = await sendApnsAuto(d.token, n)
            if (r.result === 'ok') delivered++
            else if (r.result === 'dead') deadTokens.push(d.id)
            else console.error('[send-notifications] apns failed', r.reason)
          } catch (e) {
            console.error('[send-notifications] apns error', (e as Error).message)
          }
        }))
      }
      if (data.length < PAGE) break
    }
    if (deadTokens.length) await supabase.from('device_tokens').delete().in('id', deadTokens)
  }
  return delivered
}

Deno.serve(async (req) => {
  const given = req.headers.get('x-cron-secret') ?? ''
  const { data: ok } = given ? await supabase.rpc('verify_cron_secret', { p_secret: given }) : { data: false }
  if (ok !== true) return new Response('Unauthorized', { status: 401 })

  const { data, error } = await supabase.rpc('claim_due_notifications')
  if (error) {
    console.error('[send-notifications] claim failed', error.message)
    return new Response(error.message, { status: 500 })
  }

  const results: { id: string; titre: string; envois: number }[] = []
  for (const n of (data as Planning[] | null) ?? []) {
    let envois = 0
    try {
      envois = await broadcast(n)
    } catch (e) {
      console.error('[send-notifications] broadcast failed', n.id, (e as Error).message)
    }
    await supabase.from('notifications_planning').update({ nb_envois: envois }).eq('id', n.id)
    results.push({ id: n.id, titre: n.titre, envois })
  }

  return Response.json({ sent: results })
})
