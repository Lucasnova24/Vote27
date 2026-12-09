import { useEffect, useLayoutEffect, useRef, useState, type ReactNode } from 'react'
import { useAppState } from './useAppState'
import { useIsWeb } from './useIsWeb'
import { ACCENT, SHOW_POINTS } from './data'
import { firstRoundCountdownLabel, todayLabelFr } from './lib/countdown'
import { getDisplayName, getInitials } from './lib/displayName'
import { levelFromPoints, levelProgress } from './lib/leveling'
import Auth from './screens/Auth'
import InstallGuide from './screens/InstallGuide'
import { installPending, clearInstallPending } from './lib/install'
import Accueil from './screens/Accueil'
import Isoloir from './screens/Isoloir'
import Agenda from './screens/Agenda'
import QuizTab from './screens/QuizTab'
import Profil from './screens/Profil'
import VoteScreen from './screens/VoteScreen'
import QuizRun from './screens/QuizRun'
import QuizHistory from './screens/QuizHistory'
import Boussole from './screens/Boussole'
import FirstRound from './screens/FirstRound'
import Debat from './screens/Debat'
import AgendaEvent from './screens/AgendaEvent'
import Programmes from './screens/Programmes'
import Candidat from './screens/Candidat'
import Admin from './screens/Admin'
import CompleteProfile from './screens/CompleteProfile'
import Sidebar from './components/Sidebar'
import BottomNav from './components/BottomNav'
import Brand from './components/Brand'
import LoadingScreen from './components/LoadingScreen'
import NotificationsPrompt from './components/NotificationsPrompt'
import ConsentDialog from './components/ConsentDialog'

export default function App() {
  const { state: s, actions } = useAppState()
  const [showInstall, setShowInstall] = useState(installPending)
  const isWeb = useIsWeb()
  const scrollRef = useRef<HTMLDivElement>(null)

  useEffect(() => {
    scrollRef.current?.scrollTo({ top: 0 })
  }, [s.tab, s.route])

  // Mirror in-app navigation into the browser history so the back button /
  // swipe-back moves between screens instead of leaving the app.
  const navKey = s.route ? `${s.route}:${s.debateSlug ?? ''}:${s.agendaSlug ?? ''}:${s.candidateName ?? ''}` : s.tab
  const lastNav = useRef<string | null>(null)
  // Retour arrière : l'écran quitté reste affiché par-dessus et s'estompe
  // pendant que l'écran précédent apparaît en fondu (au lieu d'un affichage sec).
  const goingBack = useRef(false)
  const latest = useRef<{ key: string; node: ReactNode } | null>(null)
  const committed = useRef<{ key: string; node: ReactNode } | null>(null)
  const [leaving, setLeaving] = useState<{ key: string; node: ReactNode } | null>(null)
  const [backIn, setBackIn] = useState(false)
  const leaveTimer = useRef<number | undefined>(undefined)
  useLayoutEffect(() => {
    const prev = committed.current
    committed.current = latest.current
    if (goingBack.current && prev && prev.key !== navKey) {
      setLeaving(prev)
      setBackIn(true)
      window.clearTimeout(leaveTimer.current)
      leaveTimer.current = window.setTimeout(() => { setLeaving(null); setBackIn(false) }, 480)
    } else {
      setLeaving(null)
      setBackIn(false)
    }
    goingBack.current = false
  }, [navKey])
  useEffect(() => () => window.clearTimeout(leaveTimer.current), [])
  useEffect(() => {
    if (!s.authed) return
    const entry = { tab: s.tab, route: s.route, debateSlug: s.debateSlug, agendaSlug: s.agendaSlug, candidateName: s.candidateName }
    if (lastNav.current === null) history.replaceState(entry, '')
    else if (lastNav.current !== navKey) history.pushState(entry, '')
    lastNav.current = navKey
  }, [s.authed, navKey])
  useEffect(() => {
    const onPop = (e: PopStateEvent) => {
      const h = e.state
      if (!h || !('tab' in h)) return
      goingBack.current = true
      lastNav.current = h.route ? `${h.route}:${h.debateSlug ?? ''}:${h.agendaSlug ?? ''}:${h.candidateName ?? ''}` : h.tab
      actions.restore(h)
    }
    window.addEventListener('popstate', onPop)
    return () => window.removeEventListener('popstate', onPop)
  })

  // Swipe-back geste : glisser depuis le bord gauche revient à l'écran précédent
  // (WKWebView sur iOS n'active pas ce geste de lui-même).
  useEffect(() => {
    let sx = 0, sy = 0, tracking = false
    const onStart = (e: TouchEvent) => {
      const t = e.touches[0]
      tracking = e.touches.length === 1 && t.clientX < 32
      sx = t.clientX; sy = t.clientY
    }
    const onEnd = (e: TouchEvent) => {
      if (!tracking) return
      tracking = false
      const t = e.changedTouches[0]
      const dx = t.clientX - sx, dy = Math.abs(t.clientY - sy)
      if (dx > 70 && dy < dx * 0.6 && history.state && 'tab' in history.state && lastNav.current !== null) history.back()
    }
    window.addEventListener('touchstart', onStart, { passive: true })
    window.addEventListener('touchend', onEnd, { passive: true })
    return () => { window.removeEventListener('touchstart', onStart); window.removeEventListener('touchend', onEnd) }
  }, [])

  if (s.loading) return <LoadingScreen />

  const displayName = getDisplayName(s)
  const initials = getInitials(displayName)
  const level = levelFromPoints(s.points)
  const { pct: levelPct, xpIntoLevel, xpTarget } = levelProgress(s.points)
  const levelLabel = xpIntoLevel + ' / ' + xpTarget + ' XP'
  const ptsLabel = s.points.toLocaleString('fr-FR')

  if (!s.authed) {
    return <Auth state={s} actions={actions} isWeb={isWeb} />
  }

  if (showInstall) return <InstallGuide isWeb={isWeb} onDone={() => { clearInstallPending(); setShowInstall(false) }} />

  let screen
  if (s.route === 'vote') screen = <VoteScreen state={s} actions={actions} isWeb={isWeb} />
  else if (s.route === 'quiz') screen = <QuizRun state={s} actions={actions} isWeb={isWeb} />
  else if (s.route === 'quizhistory') screen = <QuizHistory state={s} actions={actions} isWeb={isWeb} />
  else if (s.route === 'boussole') screen = <Boussole state={s} actions={actions} isWeb={isWeb} />
  else if (s.route === 'firstround') screen = <FirstRound state={s} actions={actions} isWeb={isWeb} />
  else if (s.route === 'debat') screen = <Debat state={s} actions={actions} isWeb={isWeb} />
  else if (s.route === 'agendaEvent') screen = <AgendaEvent state={s} actions={actions} isWeb={isWeb} />
  else if (s.route === 'candidat') screen = <Candidat state={s} actions={actions} isWeb={isWeb} />
  else if (s.route === 'programmes') screen = <Programmes state={s} actions={actions} isWeb={isWeb} />
  else if (s.route === 'admin' && s.isAdmin) screen = <Admin actions={actions} isWeb={isWeb} />
  else if (s.route === 'completeprofile') screen = <CompleteProfile state={s} actions={actions} isWeb={isWeb} />
  else if (s.tab === 'accueil') screen = <Accueil state={s} actions={actions} isWeb={isWeb} onShowInstall={() => setShowInstall(true)} />
  else if (s.tab === 'isoloir') screen = <Isoloir state={s} actions={actions} isWeb={isWeb} />
  else if (s.tab === 'agenda') screen = <Agenda state={s} actions={actions} isWeb={isWeb} />
  else if (s.tab === 'quiz') screen = <QuizTab state={s} actions={actions} isWeb={isWeb} />
  else screen = <Profil state={s} actions={actions} isWeb={isWeb} />

  latest.current = { key: navKey, node: screen }

  return (
    <div style={{ display: 'flex', height: 'calc(100dvh - env(safe-area-inset-top, 0px))', background: '#F6F4EE', color: '#14162B', fontFamily: "'Hanken Grotesk Variable','Hanken Grotesk',system-ui,sans-serif", overflow: 'hidden' }}>
      {isWeb && (
        <Sidebar
          activeTab={s.tab} hasRoute={!!s.route} go={actions.go}
          accent={ACCENT} name={displayName} initials={initials}
          level={level} levelPct={levelPct} levelLabel={levelLabel}
        />
      )}

      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>

        <div style={{ flex: 'none', display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12, padding: isWeb ? '20px 40px 4px' : '12px 16px 6px' }}>
          {!isWeb && (
            <Brand size={38} onClick={actions.go('accueil')} />
          )}
          {isWeb && (
            <div className="row" style={{ gap: 10 }}>
              <span className="eyebrow">{todayLabelFr()}</span>
              <span className="tag" style={{ background: '#FFDFD8', color: '#8A1F0E' }}>{firstRoundCountdownLabel()}</span>
            </div>
          )}
          <div className="row" style={{ gap: 8 }}>
            {SHOW_POINTS && (
              <button type="button" onClick={actions.go('isoloir')} className="row lift" aria-label="Mes points" style={{ gap: 7, minHeight: 44, padding: '0 14px', background: '#fff', border: '1px solid #E7E2D6', borderRadius: 999 }}>
                <span style={{ color: '#E08A1E', fontSize: 14 }} aria-hidden="true">◆</span>
                <span className="dsp num" style={{ fontSize: 17, fontWeight: 700 }}>{ptsLabel}</span>
              </button>
            )}
            <button type="button" onClick={actions.go('profil')} aria-label="Mon profil" style={{ width: 44, height: 44, borderRadius: '50%', background: '#171B3C', color: '#fff', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 13, fontWeight: 800, letterSpacing: '.03em' }}>
              {initials}
            </button>
          </div>
        </div>

        <div ref={scrollRef} style={{ flex: 1, minHeight: 0, overflowY: 'auto', overflowX: 'hidden', scrollbarWidth: 'none' }}>
          <div style={{ width: '100%', margin: '0 auto', padding: isWeb ? '20px 40px 56px' : '10px 16px 28px', maxWidth: isWeb ? 1100 : 'none', position: 'relative' }}>
            {leaving && (
              <div key={'leave-' + leaving.key} aria-hidden="true" className="screen-out-back" style={{ position: 'absolute', top: 0, left: 0, right: 0, pointerEvents: 'none', padding: 'inherit', boxSizing: 'border-box' }}>{leaving.node}</div>
            )}
            <div key={navKey} className={backIn ? 'screen-in-back' : s.route ? 'screen-in-route' : 'screen-in'}>{screen}</div>
          </div>
        </div>

        {!isWeb && <BottomNav activeTab={s.tab} hasRoute={!!s.route} go={actions.go} />}
      </div>

      {s.tab === 'accueil' && !s.route && <NotificationsPrompt />}
      {s.consentOpen && <ConsentDialog actions={actions} />}
    </div>
  )
}
