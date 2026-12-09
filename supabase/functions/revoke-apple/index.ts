// Edge Function — révoque le jeton Sign in with Apple d'un utilisateur qui supprime son compte
// (Apple App Review 5.1.1(v) : « revoke tokens » lors de la suppression de compte).
//
// Flux : l'app iOS redemande une autorisation Apple juste avant la suppression et envoie le
// `authorizationCode` (usage unique, ~5 min). On l'échange contre un refresh token sur
// appleid.apple.com/auth/token, puis on le révoque via /auth/revoke.
//
// Déploiement (JWT vérifié : seul un utilisateur connecté peut l'appeler) :
//   supabase functions deploy revoke-apple
//   supabase secrets set APPLE_TEAM_ID=YYYYYYYYYY APPLE_KEY_ID=ZZZZZZZZZZ \
//     APPLE_CLIENT_ID=com.novaparticipations.petitvote APPLE_P8="$(cat AuthKey_ZZZZZZZZZZ.p8)"
// La clé .p8 doit avoir la capacité « Sign in with Apple » (Keys → + → Sign in with Apple,
// Primary App ID = l'App ID de l'app). APPLE_CLIENT_ID = bundle ID (connexion native iOS).

const cors = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers': 'authorization, x-client-info, apikey, content-type',
}

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, 'content-type': 'application/json' } })

function b64url(data: ArrayBuffer | string): string {
  const bytes = typeof data === 'string' ? new TextEncoder().encode(data) : new Uint8Array(data)
  let bin = ''
  for (const b of bytes) bin += String.fromCharCode(b)
  return btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '')
}

// « client secret » : JWT ES256 signé avec la clé .p8 (validité courte, usage immédiat).
async function clientSecret(teamId: string, keyId: string, clientId: string, p8: string): Promise<string> {
  const pem = p8.replace(/\\n/g, '\n')
  const der = Uint8Array.from(atob(pem.replace(/-----[^-]+-----/g, '').replace(/\s+/g, '')), (c) => c.charCodeAt(0))
  const key = await crypto.subtle.importKey('pkcs8', der, { name: 'ECDSA', namedCurve: 'P-256' }, false, ['sign'])
  const now = Math.floor(Date.now() / 1000)
  const unsigned = `${b64url(JSON.stringify({ alg: 'ES256', kid: keyId, typ: 'JWT' }))}.${b64url(JSON.stringify({
    iss: teamId, iat: now, exp: now + 300, aud: 'https://appleid.apple.com', sub: clientId,
  }))}`
  const sig = await crypto.subtle.sign({ name: 'ECDSA', hash: 'SHA-256' }, key, new TextEncoder().encode(unsigned))
  return `${unsigned}.${b64url(sig)}`
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors })
  if (req.method !== 'POST') return json({ error: 'method not allowed' }, 405)

  const teamId = Deno.env.get('APPLE_TEAM_ID')
  const keyId = Deno.env.get('APPLE_KEY_ID')
  const clientId = Deno.env.get('APPLE_CLIENT_ID')
  const p8 = Deno.env.get('APPLE_P8')
  if (!teamId || !keyId || !clientId || !p8) return json({ error: 'apple secrets not configured' }, 500)

  let code = ''
  try { code = String((await req.json()).code ?? '') } catch { /* corps invalide */ }
  if (!code) return json({ error: 'missing code' }, 400)

  try {
    const secret = await clientSecret(teamId, keyId, clientId, p8)

    const tokenRes = await fetch('https://appleid.apple.com/auth/token', {
      method: 'POST',
      headers: { 'content-type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({ client_id: clientId, client_secret: secret, code, grant_type: 'authorization_code' }),
    })
    const tokens = await tokenRes.json().catch(() => ({}))
    if (!tokenRes.ok || !tokens.refresh_token) {
      console.error('[revoke-apple] token exchange failed:', tokenRes.status, tokens?.error)
      return json({ error: 'token exchange failed' }, 502)
    }

    const revokeRes = await fetch('https://appleid.apple.com/auth/revoke', {
      method: 'POST',
      headers: { 'content-type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        client_id: clientId, client_secret: secret, token: tokens.refresh_token, token_type_hint: 'refresh_token',
      }),
    })
    if (!revokeRes.ok) {
      console.error('[revoke-apple] revoke failed:', revokeRes.status)
      return json({ error: 'revoke failed' }, 502)
    }
    return json({ ok: true })
  } catch (e) {
    console.error('[revoke-apple]', e)
    return json({ error: 'internal error' }, 500)
  }
})
