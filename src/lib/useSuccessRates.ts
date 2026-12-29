import { useEffect, useState } from 'react'
import { supabase } from './supabaseClient'

export interface SuccessRate { attempts: number; correct: number }

// Taux de réussite global par question (public.get_question_success_rates).
// `refreshKey` permet de recharger après une réponse (le taux inclut alors la nôtre).
export function useSuccessRates(questionIds: string[], refreshKey: unknown = null) {
  const [rates, setRates] = useState<Record<string, SuccessRate>>({})
  const idsKey = questionIds.join(',')

  useEffect(() => {
    if (!idsKey) return
    let active = true
    supabase.rpc('get_question_success_rates', { p_question_ids: idsKey.split(',') }).then(({ data, error }) => {
      if (!active) return
      if (error) { console.error('[supabase] get_question_success_rates:', error.message); return }
      const next: Record<string, SuccessRate> = {}
      for (const r of (data as { question_id: string; attempts: number; correct: number }[] | null) ?? []) {
        next[r.question_id] = { attempts: Number(r.attempts), correct: Number(r.correct) }
      }
      setRates(next)
    })
    return () => { active = false }
  }, [idsKey, refreshKey])

  return rates
}

export function rateLabel(r: SuccessRate | undefined): string | null {
  if (!r || r.attempts === 0) return null
  return Math.round((r.correct / r.attempts) * 100) + ' % de réussite · ' + r.attempts + (r.attempts > 1 ? ' réponses' : ' réponse')
}
