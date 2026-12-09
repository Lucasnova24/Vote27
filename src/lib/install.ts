import { isNative } from './native'

export function isStandalone() {
  if (typeof window === 'undefined') return false
  if (isNative) return true
  return window.matchMedia?.('(display-mode: standalone)').matches || (navigator as Navigator & { standalone?: boolean }).standalone === true
}
