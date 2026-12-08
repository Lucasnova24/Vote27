#!/usr/bin/env node
// Génère le « Secret Key » (JWT ES256) demandé par Supabase pour Sign in with Apple (flux web).
// Aucune dépendance : seulement le module crypto de Node. La clé .p8 reste sur ta machine.
//
// Usage :
//   node scripts/apple-client-secret.mjs --team ABCDE12345 --key-id K1234567 \
//     --services-id com.novaparticipations.petitvote.web --p8 ~/Downloads/AuthKey_K1234567.p8
//
// Ou via variables d'environnement : APPLE_TEAM_ID, APPLE_KEY_ID, APPLE_SERVICES_ID, APPLE_P8_PATH.
// Option : --days 180 (durée de validité, 180 max : Apple refuse au-delà de 6 mois).
//
// Le JWT expire : le régénérer avant l'échéance (rappel à ~5 mois) et le recoller dans
// Supabase → Authentication → Providers → Apple → Secret Key.

import { readFileSync } from 'node:fs'
import { createPrivateKey, sign } from 'node:crypto'
import { homedir } from 'node:os'

const MAX_DAYS = 180

function parseArgs(argv) {
  const out = {}
  for (let i = 0; i < argv.length; i++) {
    if (!argv[i].startsWith('--')) continue
    out[argv[i].slice(2)] = argv[i + 1]
    i++
  }
  return out
}

const a = parseArgs(process.argv.slice(2))
const teamId = a.team ?? process.env.APPLE_TEAM_ID
const keyId = a['key-id'] ?? process.env.APPLE_KEY_ID
const servicesId = a['services-id'] ?? process.env.APPLE_SERVICES_ID
const p8Path = (a.p8 ?? process.env.APPLE_P8_PATH ?? '').replace(/^~(?=$|\/)/, homedir())
const days = Number(a.days ?? MAX_DAYS)

const missing = [['--team', teamId], ['--key-id', keyId], ['--services-id', servicesId], ['--p8', p8Path]]
  .filter(([, v]) => !v).map(([k]) => k)
if (missing.length) {
  console.error(`Paramètres manquants : ${missing.join(', ')}\nVoir l'en-tête du script pour l'usage.`)
  process.exit(1)
}
if (!Number.isFinite(days) || days <= 0 || days > MAX_DAYS) {
  console.error(`--days doit être compris entre 1 et ${MAX_DAYS}.`)
  process.exit(1)
}

const b64url = (v) => Buffer.from(typeof v === 'string' ? v : JSON.stringify(v)).toString('base64url')

const now = Math.floor(Date.now() / 1000)
const header = { alg: 'ES256', kid: keyId, typ: 'JWT' }
const payload = { iss: teamId, iat: now, exp: now + days * 86400, aud: 'https://appleid.apple.com', sub: servicesId }

const signingInput = `${b64url(header)}.${b64url(payload)}`
const key = createPrivateKey(readFileSync(p8Path))
// ieee-p1363 = signature brute r||s attendue par JWT (et non le DER par défaut de Node).
const signature = sign('sha256', Buffer.from(signingInput), { key, dsaEncoding: 'ieee-p1363' }).toString('base64url')

console.error(`JWT valable ${days} jours, expire le ${new Date(payload.exp * 1000).toLocaleDateString('fr-FR')}.`)
console.error('Colle la ligne ci-dessous dans Supabase → Authentication → Providers → Apple → Secret Key :\n')
console.log(`${signingInput}.${signature}`)
