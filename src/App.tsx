import { useEffect, useLayoutEffect, useRef, useState, type CSSProperties, type ReactNode } from 'react'
import { flushSync } from 'react-dom'
import { useAppState } from './useAppState'
import { useIsWeb } from './useIsWeb'
import { ACCENT, SHOW_POINTS } from './data'
import { firstRoundCountdownLabel, todayLabelFr } from './lib/countdown'
import { getDisplayName, getInitials } from './lib/displayName'
import { levelFromPoints, levelProgress } from './lib/leveling'
import Auth from './screens/Auth'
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
  const { state: s, actions: baseActions } = useAppState()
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
  // Pile des écrans précédents (miroir de l'historique) : sert de fond visible
  // pendant le glissement de retour, façon iOS.
  const stackRef = useRef<{ key: string; node: ReactNode }[]>([])
  const noAnim = useRef(false)
  const busy = useRef(false)
  const topRef = useRef<HTMLDivElement>(null)
  const underRef = useRef<HTMLDivElement>(null)
  const dimRef = useRef<HTMLDivElement>(null)
  const [underlay, setUnderlay] = useState<ReactNode | null>(null)
  const resetDrag = () => {
    busy.current = false
    noAnim.current = false
    const top = topRef.current
    if (top) {
      top.style.transform = ''; top.style.transition = ''; top.style.borderRadius = ''
      top.style.boxShadow = ''; top.style.overflow = ''; top.style.willChange = ''
    }
    setUnderlay(null)
  }
  useLayoutEffect(() => {
    const prev = committed.current
    const instant = noAnim.current
    if (goingBack.current) stackRef.current.pop()
    else if (prev && prev.key !== navKey) {
      stackRef.current.push(prev)
      if (stackRef.current.length > 12) stackRef.current.shift()
    }
    if (instant) resetDrag()
    if (goingBack.current && !instant && prev && prev.key !== navKey) {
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
  // Mémorise l'écran affiché à chaque rendu (y compris le premier rendu connecté,
  // qui ne change pas navKey) : sans ça, la pile reste vide après le lancement
  // et le premier retour ne suit pas le doigt.
  useLayoutEffect(() => { if (latest.current) committed.current = latest.current })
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

  // Animation de retour façon iOS : la page courante glisse vers la droite avec
  // une ombre sur son bord gauche, la page précédente revient depuis ~30 % à gauche.
  const apply = (dx: number) => {
    const w = window.innerWidth
    const p = Math.min(1, Math.max(0, dx / w))
    if (topRef.current) topRef.current.style.transform = `translate3d(${dx}px,0,0)`
    if (underRef.current) underRef.current.style.transform = `translate3d(${(p - 1) * 30}%,0,0)`
    if (dimRef.current) dimRef.current.style.opacity = String(0.1 * (1 - p))
  }
  const beginDrag = () => {
    const under = stackRef.current[stackRef.current.length - 1]
    flushSync(() => setUnderlay(under.node))
    const top = topRef.current
    if (top) {
      top.style.transition = 'none'; top.style.willChange = 'transform'; top.style.overflow = 'hidden'
      top.style.boxShadow = '-6px 0 18px rgba(20,22,43,.14), -1px 0 0 rgba(20,22,43,.06)'
    }
  }
  const settle = (commit: boolean) => {
    const w = window.innerWidth
    const ease = 'transform .32s cubic-bezier(.32,.72,0,1)'
    busy.current = true
    void topRef.current?.offsetWidth // valide l'état de départ avant d'animer
    if (topRef.current) topRef.current.style.transition = ease
    if (underRef.current) underRef.current.style.transition = ease
    if (dimRef.current) dimRef.current.style.transition = 'opacity .32s ease'
    apply(commit ? w : 0)
    window.setTimeout(() => {
      if (commit && history.state && 'tab' in history.state) {
        noAnim.current = true
        history.back()
        window.setTimeout(() => { if (busy.current) resetDrag() }, 800)
      } else resetDrag()
    }, 340)
  }
  // Retour déclenché par un bouton : même animation que le geste.
  const popBack = (): boolean => {
    if (busy.current || !stackRef.current.length || !history.state || !('tab' in history.state)) return false
    beginDrag(); apply(0); settle(true)
    return true
  }
  const actions = {
    ...baseActions,
    back: () => { if (!popBack()) baseActions.back() },
    backToProgrammes: () => {
      const top = stackRef.current[stackRef.current.length - 1]
      if (!(top && top.key.startsWith('programmes:') && popBack())) baseActions.backToProgrammes()
    },
  }

  // Swipe-back interactif : depuis le bord gauche, l'écran suit le doigt et
  // l'écran précédent apparaît dessous (comme Messenger / Instagram sur iOS).
  useEffect(() => {
    let sx = 0, sy = 0, lastX = 0, lastT = 0, vx = 0
    let mode: 'idle' | 'pending' | 'drag' = 'idle'
    const onStart = (e: TouchEvent) => {
      const t = e.touches[0]
      const top = stackRef.current[stackRef.current.length - 1]
      mode = e.touches.length === 1 && t.clientX < 36 && !!top && !busy.current ? 'pending' : 'idle'
      sx = lastX = t.clientX; sy = t.clientY; lastT = e.timeStamp; vx = 0
    }
    const onMove = (e: TouchEvent) => {
      if (mode === 'idle') return
      const t = e.touches[0]
      const dx = t.clientX - sx, dy = t.clientY - sy
      if (mode === 'pending') {
        if (Math.abs(dx) < 8 && Math.abs(dy) < 8) return
        if (dx > 0 && dx > Math.abs(dy) * 1.2) {
          beginDrag()
          mode = 'drag'
        } else { mode = 'idle'; return }
      }
      if (e.cancelable) e.preventDefault()
      const dt = e.timeStamp - lastT
      if (dt > 0) vx = (t.clientX - lastX) / dt
      lastX = t.clientX; lastT = e.timeStamp
      apply(Math.max(0, dx))
    }
    const onEnd = () => {
      if (mode !== 'drag') { mode = 'idle'; return }
      mode = 'idle'
      const w = window.innerWidth
      const dx = Math.max(0, lastX - sx)
      settle(dx > w * 0.38 || vx > 0.6)
    }
    window.addEventListener('touchstart', onStart, { passive: true })
    window.addEventListener('touchmove', onMove, { passive: false })
    window.addEventListener('touchend', onEnd, { passive: true })
    window.addEventListener('touchcancel', onEnd, { passive: true })
    return () => {
      window.removeEventListener('touchstart', onStart); window.removeEventListener('touchmove', onMove)
      window.removeEventListener('touchend', onEnd); window.removeEventListener('touchcancel', onEnd)
    }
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
  else if (s.tab === 'accueil') screen = <Accueil state={s} actions={actions} isWeb={isWeb} />
  else if (s.tab === 'isoloir') screen = <Isoloir state={s} actions={actions} isWeb={isWeb} />
  else if (s.tab === 'agenda') screen = <Agenda state={s} actions={actions} isWeb={isWeb} />
  else if (s.tab === 'quiz') screen = <QuizTab state={s} actions={actions} isWeb={isWeb} />
  else screen = <Profil state={s} actions={actions} isWeb={isWeb} />

  latest.current = { key: navKey, node: screen }
  const instant = noAnim.current
  const contentStyle: CSSProperties = { width: '100%', margin: '0 auto', padding: isWeb ? '20px 40px 56px' : '10px 16px 28px', maxWidth: isWeb ? 1100 : 'none', position: 'relative' }

  return (
    <div style={{ display: 'flex', height: 'calc(100dvh - env(safe-area-inset-top, 0px))', background: '#F6F4EE', color: '#14162B', fontFamily: "'Hanken Grotesk',system-ui,sans-serif", overflow: 'hidden' }}>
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
          <div style={{ position: 'relative', minHeight: '100%', display: 'flex', flexDirection: 'column' }}>
            {underlay !== null && (
              <div ref={underRef} aria-hidden="true" style={{ position: 'absolute', inset: 0, overflow: 'hidden', pointerEvents: 'none', background: '#F6F4EE', transform: 'translate3d(-30%,0,0)' }}>
                <div style={contentStyle}>{underlay}</div>
                <div ref={dimRef} style={{ position: 'absolute', inset: 0, background: '#14162B', opacity: 0.1 }} />
              </div>
            )}
            <div ref={topRef} style={{ position: 'relative', flex: '1 0 auto', background: '#F6F4EE' }}>
              <div style={contentStyle}>
                {leaving && (
                  <div key={'leave-' + leaving.key} aria-hidden="true" className="screen-out-back" style={{ position: 'absolute', top: 0, left: 0, right: 0, pointerEvents: 'none', padding: 'inherit', boxSizing: 'border-box' }}>{leaving.node}</div>
                )}
                <div key={navKey} className={instant ? '' : backIn ? 'screen-in-back' : s.route ? 'screen-in-route' : 'screen-in'}>{screen}</div>
              </div>
            </div>
          </div>
        </div>

        {!isWeb && <BottomNav activeTab={s.tab} hasRoute={!!s.route} go={actions.go} />}
      </div>

      {s.tab === 'accueil' && !s.route && <NotificationsPrompt />}
      {s.consentOpen && <ConsentDialog actions={actions} />}
    </div>
  )
}
