// Row shapes matching supabase/schema.sql, applied manually via `as` at each
// query call site (the client itself is untyped — see supabaseClient.ts).

export interface ProfileRow {
  id: string
  email: string | null
  first_name: string | null
  last_name: string | null
  pseudo: string | null
  points: number
  notif_read: boolean
  quiz_correct_total: number
  quiz_attempts_total: number
  ville: string | null
  region: string | null
  pays: string | null
  code_postal: string | null
  telephone: string | null
  interets: string | null
  date_naissance: string | null
  sexe: string | null
  // consentement explicite aux réponses (supabase/consent.sql) ; absent tant que non migré
  opinions_consent_at?: string | null
  // supabase/admin_roles_schema.sql ; absent tant que non migré
  role?: 'user' | 'admin'
  created_at: string
}

export interface VoteRow {
  user_id: string
  choice: 'oui' | 'non'
  vote_date: string
  question_code: string | null
  created_at: string
}

// supabase/vote_bank_schema.sql + vote_calendar.sql (labels absents des questions planifiées)
export interface VoteQuestionRow {
  code: string
  question: string
  oui_label: string | null
  non_label: string | null
  arguments_pour?: string[]
  arguments_contre?: string[]
}

// quiz_attempts predates the real quiz bank below and is no longer written
// to by the app (kept only for any pre-existing historical rows).
export interface QuizAttemptRow {
  user_id: string
  score: number
  answers: number[]
  quiz_date: string
  created_at: string
}

// The real quiz bank (quiz_themes/quiz_questions/quiz_question_choices/
// quiz_daily_sets/quiz_answers + get_daily_quiz/submit_answer/reveal_answer/
// get_my_quiz_stats/get_quiz_leaderboard) was built directly against this
// Supabase project by another Claude Code session — there is no schema file
// for it in this repo. These types match its RPC contracts.
export interface DailyQuizChoice {
  id: string
  label: string
  position: number
}

// Matches public.get_daily_quiz(date)
export interface DailyQuizRow {
  quiz_date: string
  slot: number
  question_id: string
  theme_label: string
  prompt: string
  mode: 'qcm' | 'libre'
  choices: DailyQuizChoice[]
  my_choice_id: string | null
  my_is_correct: boolean | null
  my_answered_at: string | null
  answer: string | null
  explanation: string | null
}

// Matches public.get_my_quiz_stats()
export interface QuizStatsRow {
  answered: number
  correct: number
  points: number
  current_streak: number
  best_streak: number
  perfect_days: number
}

export interface BoussoleResponseRow {
  user_id: string
  answers: number[]
  created_at: string
}

// "Mes affinités" v2 — supabase/affinites_schema.sql
export interface AffiniteThemeRow {
  code: string
  label: string
  ordre: number
}

export interface AffiniteQuestionRow {
  id: string
  ordre: number
  theme_code: string
  enonce: string
  poids: number
  dans_quiz_20: boolean
  dans_quiz_100: boolean
}

export interface AffiniteResponseRow {
  user_id: string
  question_id: string
  reponse: number
  created_at: string
}

// Matches public.get_affinite_resultats(). `couverture` = % of the 100
// statements where the candidate's position is known; below 49 % (or fewer than
// 5 common questions) `info_insuffisante` is true and `score` is null.
export interface AffiniteScoreRow {
  candidate_id: string
  candidate_slug: string
  candidate_name: string
  party: string
  score: number | null
  nb_questions_communes: number
  couverture: number
  info_insuffisante: boolean
}

// Matches public.get_affinite_scores_par_theme(p_candidate_id)
export interface AffiniteThemeScoreRow {
  theme_code: string
  theme_label: string
  score: number | null
  nb_questions: number
}

export interface FirstRoundPickRow {
  user_id: string
  week_start: string
  candidate_index: number
  created_at: string
}

export interface DebatePredictionRow {
  user_id: string
  candidate_index: number | null
  event_slug: string | null
  candidate_slug: string | null
  created_at: string
}

export interface LeaderboardRow {
  pseudo: string
  points: number
}

export interface LeagueRow {
  id: string
  name: string
  code: string
  owner_id: string
  member_count: number
}

export interface LeagueMemberRow {
  pseudo: string
  points: number
}

export type EventCategory = 'interview' | 'debat' | 'meeting' | 'autre'
export type EventReliability = 'confirme' | 'a_confirmer' | 'conditionnel'
export type DatePrecision = 'exact' | 'jour' | 'mois' | 'approx'
export type AgendaStatus = 'date_a_fixer' | 'passe' | 'en_cours' | 'a_venir'

export interface AgendaCandidateRef {
  id: string
  slug: string
  name: string
  party: string
  role: 'participant' | 'invite' | 'organisateur'
}

// supabase/candidate_positions_schema.sql
export interface CandidatePositionRow {
  id: string
  candidate_id: string
  theme: string
  resume: string
  annee_programme: number
  source_url: string
  updated_at: string
}

// Matches the public.agenda view (supabase/schema.sql).
export interface AgendaRow {
  id: string
  slug: string
  category: EventCategory
  subtype: string | null
  title: string
  description: string | null
  event_date: string | null
  end_date: string | null
  start_time: string | null
  date_precision: DatePrecision
  display_date: string
  location: string | null
  city: string | null
  media: string | null
  reliability: EventReliability
  source_name: string | null
  source_url: string | null
  status: AgendaStatus
  candidates: AgendaCandidateRef[]
}
