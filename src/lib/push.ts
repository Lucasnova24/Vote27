import { supabase } from './supabaseClient'
import { PushNotifications } from '@capacitor/push-notifications'
import { isNative, nativePlatform } from './native'

const VAPID_PUBLIC_KEY = import.meta.env.VITE_VAPID_PUBLIC_KEY as string | undefined

export type PushStatus =
  | 'unsupported'   // navigateur sans Web Push
  | 'needs-install' // iPhone/iPad : l'app doit d'abord être ajoutée à l'écran d'accueil
  | 'denied'        // permission refusée dans le navigateur
  | 'off'           // possible mais pas (encore) activé
  | 'on'            // activé sur cet appareil

// Push natif (APNs) : uniquement dans l'app iOS Capacitor. Android n'est pas
// configuré (il faudrait Firebase / google-services.json).
const nativePush = isNative && nativePlatform === 'ios'

function isIos(): boolean {
  const ua = navigator.userAgent
  // iPadOS se présente comme un Mac avec écran tactile.
  return /iPad|iPhone|iPod/.test(ua) || (ua.includes('Macintosh') && navigator.maxTouchPoints > 1)
}

function isStandalone(): boolean {
  return window.matchMedia('(display-mode: standalone)').matches || (navigator as { standalone?: boolean }).standalone === true
}

function pushSupported(): boolean {
  return 'serviceWorker' in navigator && 'PushManager' in window && 'Notification' in window && !!VAPID_PUBLIC_KEY
}

// Web Push / service worker : web uniquement (pas d'enregistrement en natif Capacitor).
export function registerServiceWorker() {
  if (isNative) return
  if (!('serviceWorker' in navigator)) return
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('/sw.js').catch((e) => console.error('[push] service worker:', e))
  })
}

// ── Push natif iOS (APNs) ───────────────────────────────────
// Le token d'appareil est enregistré dans Supabase (table device_tokens) via la
// fonction register_device_token ; l'Edge Function send-notifications l'utilise.
const NATIVE_TOKEN_KEY = 'mpv_apns_token'

function storedNativeToken(): string | null {
  try { return localStorage.getItem(NATIVE_TOKEN_KEY) } catch { return null }
}

function storeNativeToken(token: string | null) {
  try {
    if (token) localStorage.setItem(NATIVE_TOKEN_KEY, token)
    else localStorage.removeItem(NATIVE_TOKEN_KEY)
  } catch { /* storage unavailable */ }
}

// Demande au système un token APNs (la permission doit déjà être accordée).
function fetchNativeToken(): Promise<string> {
  return new Promise((resolve, reject) => {
    const handles: Promise<{ remove: () => Promise<void> }>[] = []
    const cleanup = () => handles.forEach((h) => h.then((x) => x.remove()).catch(() => {}))
    const timer = setTimeout(() => { cleanup(); reject(new Error('Délai dépassé (token APNs)')) }, 15000)
    handles.push(PushNotifications.addListener('registration', (t) => {
      clearTimeout(timer); cleanup(); resolve(t.value)
    }))
    handles.push(PushNotifications.addListener('registrationError', (e) => {
      clearTimeout(timer); cleanup(); reject(new Error(e.error))
    }))
    PushNotifications.register().catch((e) => { clearTimeout(timer); cleanup(); reject(e) })
  })
}

async function saveNativeToken(token: string): Promise<void> {
  const { data: { user } } = await supabase.auth.getUser()
  if (!user) throw new Error('Pas de session')
  const { error } = await supabase.rpc('register_device_token', { p_token: token, p_platform: 'ios' })
  if (error) throw error
  storeNativeToken(token)
}

async function nativeStatus(): Promise<PushStatus> {
  const { receive } = await PushNotifications.checkPermissions()
  if (receive === 'denied') return 'denied'
  return receive === 'granted' && storedNativeToken() ? 'on' : 'off'
}

async function enableNativePush(): Promise<PushStatus> {
  let { receive } = await PushNotifications.checkPermissions()
  if (receive !== 'granted') receive = (await PushNotifications.requestPermissions()).receive
  if (receive !== 'granted') return nativeStatus()
  await saveNativeToken(await fetchNativeToken())
  return 'on'
}

async function disableNativePush(): Promise<PushStatus> {
  const token = storedNativeToken()
  if (token) await supabase.rpc('unregister_device_token', { p_token: token })
  storeNativeToken(null)
  await PushNotifications.unregister().catch(() => {})
  return nativeStatus()
}

// Active à chaque lancement : le token APNs peut changer, et il doit être
// rattaché au compte courant (reconnexion, autre compte sur le même iPhone).
async function syncNativePush(): Promise<void> {
  if (!storedNativeToken()) return // jamais activé (ou désactivé) sur cet appareil
  const { receive } = await PushNotifications.checkPermissions()
  if (receive !== 'granted') return
  await saveNativeToken(await fetchNativeToken())
}

export async function getPushStatus(): Promise<PushStatus> {
  if (nativePush) return nativeStatus()
  if (isNative) return 'unsupported'
  if (isIos() && !isStandalone()) return 'needs-install'
  if (!pushSupported()) return 'unsupported'
  if (Notification.permission === 'denied') return 'denied'
  const reg = await navigator.serviceWorker.ready
  const sub = await reg.pushManager.getSubscription()
  return sub && Notification.permission === 'granted' ? 'on' : 'off'
}

function urlBase64ToUint8Array(b64: string): Uint8Array {
  const padded = (b64 + '='.repeat((4 - (b64.length % 4)) % 4)).replace(/-/g, '+').replace(/_/g, '/')
  const raw = atob(padded)
  return Uint8Array.from(raw, (c) => c.charCodeAt(0))
}

async function saveSubscription(sub: PushSubscription): Promise<void> {
  const { data: { user } } = await supabase.auth.getUser()
  if (!user) throw new Error('Pas de session')
  const json = sub.toJSON()
  const { error } = await supabase.from('push_subscriptions').upsert(
    {
      user_id: user.id,
      endpoint: sub.endpoint,
      p256dh: json.keys?.p256dh,
      auth: json.keys?.auth,
      user_agent: navigator.userAgent.slice(0, 250),
    },
    { onConflict: 'endpoint' },
  )
  if (error) throw error
}

// À appeler depuis un geste de l'utilisateur (obligatoire sur iOS).
export async function enablePush(): Promise<PushStatus> {
  if (nativePush) return enableNativePush()
  if (!pushSupported()) return getPushStatus()
  const permission = await Notification.requestPermission()
  if (permission !== 'granted') return getPushStatus()
  const reg = await navigator.serviceWorker.ready
  const sub =
    (await reg.pushManager.getSubscription()) ??
    (await reg.pushManager.subscribe({
      userVisibleOnly: true,
      applicationServerKey: urlBase64ToUint8Array(VAPID_PUBLIC_KEY!) as BufferSource,
    }))
  await saveSubscription(sub)
  return 'on'
}

export async function disablePush(): Promise<PushStatus> {
  if (nativePush) return disableNativePush()
  const reg = await navigator.serviceWorker.ready
  const sub = await reg.pushManager.getSubscription()
  if (sub) {
    await supabase.from('push_subscriptions').delete().eq('endpoint', sub.endpoint)
    await sub.unsubscribe()
  }
  return getPushStatus()
}

// Une fois activé, rattache l'abonnement au compte courant (ex. après une
// reconnexion ou la création d'un compte depuis une session invitée).
export async function syncPushSubscription(): Promise<void> {
  try {
    if (nativePush) return await syncNativePush()
    if ((await getPushStatus()) !== 'on') return
    const reg = await navigator.serviceWorker.ready
    const sub = await reg.pushManager.getSubscription()
    if (sub) await saveSubscription(sub)
  } catch (e) {
    console.error('[push] sync:', e)
  }
}
