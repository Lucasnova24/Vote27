import { useState } from 'react'
import type { AppActions } from '../useAppState'
import type { AppState } from '../types'
import { BADGES } from '../data'
import { getDisplayName } from '../lib/displayName'
import { levelFromPoints, levelProgress } from '../lib/leveling'
import { gapPage } from '../styles'
import Grid2 from '../components/Grid2'
import NotificationsCard from '../components/NotificationsCard'
import ShareCard from '../components/ShareCard'
import { BoussoleIcon, ChevronRight, LogoDiamond, PersonIcon } from '../components/Icons'

interface Props {
  state: AppState
  actions: AppActions
  isWeb: boolean
}

export default function Profil({ state: s, actions, isWeb }: Props) {
  const gap = gapPage(isWeb)
  const [confirmDelete, setConfirmDelete] = useState(false)
  const [deleting, setDeleting] = useState(false)
  const [deleteError, setDeleteError] = useState<string | null>(null)
  const onDelete = async () => {
    setDeleting(true)
    setDeleteError(null)
    const err = await actions.deleteAccount()
    if (err) { setDeleting(false); setDeleteError(err) }
  }
  const level = levelFromPoints(s.points)
  const { xpIntoLevel, xpTarget, pct } = levelProgress(s.points)
  const levelOffset = (201.06 * (1 - pct / 100)).toFixed(2)

  const accountLine =
    s.authProvider === 'apple' ? 'Connectée avec Apple'
    : s.authProvider === 'google' ? 'Connectée avec Google'
    : s.authProvider === 'anonymous' ? 'Session invitée'
    : s.authEmail || 'Compte e-mail'

  const badgeUnlocked: Record<string, boolean> = {
    'Première voix': s.voteChoice !== null,
    'Vote de débat': s.debPick !== null,
    'Sans faute': s.quizDoneToday && s.dailyQuiz.length > 0 && s.quizScore === s.dailyQuiz.length,
    'Affinités faites': s.bDone,
  }

  const stats = [
    { value: s.quizAttemptsTotal > 0 ? Math.round((s.quizCorrectTotal / s.quizAttemptsTotal) * 100) + ' %' : '—', label: 'justesse aux quiz' },
    { value: String(s.quizAttemptsTotal), label: 'réponses aux quiz' },
  ]

  const colA = (
    <>
      <section className="card" style={{ order: 1, background: '#171B3C', borderColor: '#171B3C', color: '#fff' }} aria-label="Niveau et statistiques">
        <div className="row" style={{ gap: 16 }}>
          <div style={{ position: 'relative', width: 76, height: 76, flex: 'none' }}>
            <svg width="76" height="76" viewBox="0 0 76 76" aria-hidden="true">
              <circle cx="38" cy="38" r="32" fill="none" stroke="rgba(255,255,255,.14)" strokeWidth={8} />
              <circle className="ring" cx="38" cy="38" r="32" fill="none" stroke="#F0A03C" strokeWidth={8} strokeLinecap="round" strokeDasharray="201.06" style={{ strokeDashoffset: levelOffset }} transform="rotate(-90 38 38)" />
            </svg>
            <span className="dsp num" style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 28, fontWeight: 800 }}>{level}</span>
          </div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div className="eyebrow" style={{ color: '#A7ADD3' }}>{'Niveau ' + level}</div>
            <div className="dsp" style={{ fontSize: 23, lineHeight: 1.1, fontWeight: 700, marginTop: 4 }}>{getDisplayName(s)}</div>
            <div className="num" style={{ fontSize: 13, color: '#B9BEDD', marginTop: 6 }}>{xpIntoLevel + ' / ' + xpTarget + ' XP'}</div>
          </div>
        </div>
        <div className="bar" style={{ marginTop: 16, background: 'rgba(255,255,255,.14)' }}><i style={{ width: pct + '%', background: '#F0A03C' }} /></div>
        <div style={{ fontSize: 13.5, color: '#B9BEDD', marginTop: 10 }}>{(xpTarget - xpIntoLevel) + ' XP avant le niveau ' + (level + 1)}</div>
        <div style={{ display: 'flex', gap: 10, marginTop: 16 }}>
          {stats.map((st) => (
            <div key={st.label} style={{ flex: 1, textAlign: 'center', padding: '12px 6px', borderRadius: 16, background: 'rgba(255,255,255,.1)' }}>
              <div className="dsp num" style={{ fontSize: 24, fontWeight: 800, lineHeight: 1 }}>{st.value}</div>
              <div style={{ fontSize: 12, fontWeight: 600, marginTop: 5, color: '#B9BEDD' }}>{st.label}</div>
            </div>
          ))}
        </div>
      </section>

      <button type="button" onClick={actions.openRoute('boussole')} className="press" style={{ order: 2, display: 'block', width: '100%', textAlign: 'left', background: '#5A36C8', color: '#fff', borderRadius: 22, padding: 20 }}>
        <span className="row" style={{ gap: 12, justifyContent: 'space-between', alignItems: 'flex-start' }}>
          <span className="dsp" style={{ display: 'block', fontSize: 25, lineHeight: 1.05, fontWeight: 700, maxWidth: 230 }}>
            {s.bDone ? 'Mes affinités sont faites' : 'Mes affinités ne sont pas faites'}
          </span>
          <span style={{ flex: 'none' }}><BoussoleIcon size={44} /></span>
        </span>
        <span style={{ display: 'block', fontSize: 14.5, lineHeight: 1.5, color: '#E4DBFF', marginTop: 10 }}>Compare tes positions à celles des candidats, thème par thème. Tes réponses restent privées.</span>
        <span className="btn" style={{ marginTop: 16, background: '#fff', color: '#3F238F' }}>{s.bDone ? 'Voir mon résultat' : 'Commencer'}<ChevronRight size={16} /></span>
      </button>

      <button type="button" onClick={actions.openRoute('completeprofile')} className="card lift row" style={{ order: 3, width: '100%', gap: 12, textAlign: 'left' }}>
        <span style={{ width: 44, height: 44, borderRadius: 14, flex: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', background: '#EFEBE2', color: '#454A66' }}><PersonIcon /></span>
        <span style={{ flex: 1, minWidth: 0 }}>
          <span style={{ display: 'block', fontSize: 15.5, fontWeight: 700 }}>Compléter mon profil</span>
          <span style={{ display: 'block', fontSize: 13, color: '#5C617B', marginTop: 2 }}>Ville, région, pays, téléphone, centres d'intérêt</span>
        </span>
        <ChevronRight size={18} color="#5C617B" />
      </button>

      <div style={{ order: 4 }}><NotificationsCard /></div>

      {s.isAdmin && (
        <button type="button" onClick={actions.openRoute('admin')} className="card lift row" style={{ order: 4, justifyContent: 'space-between', gap: 12, textAlign: 'left' }}>
          <span className="stk" style={{ gap: 2 }}>
            <span style={{ fontSize: 15, fontWeight: 700 }}>Administration</span>
            <span style={{ fontSize: 13, color: '#454A66' }}>Modifier candidats, agenda, vote du jour, quiz, affinités</span>
          </span>
          <ChevronRight />
        </button>
      )}

      <section style={{ order: 5 }} aria-label="Badges">
        <h2 className="dsp" style={{ margin: '6px 0 12px', fontSize: 22, fontWeight: 700 }}>Badges</h2>
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, minmax(0, 1fr))', gap: 10 }}>
          {BADGES.map((b) => {
            const unlocked = badgeUnlocked[b.name]
            return (
              <div key={b.name} style={{ background: '#fff', border: '1px solid #E7E2D6', borderRadius: 20, padding: '14px 8px', textAlign: 'center', opacity: unlocked ? 1 : 0.45 }}>
                <div style={{ width: 46, height: 46, margin: '0 auto', borderRadius: 15, display: 'flex', alignItems: 'center', justifyContent: 'center', background: unlocked ? b.color : '#8B90A8' }}>
                  <LogoDiamond size={20} />
                </div>
                <div style={{ fontSize: 13, fontWeight: 700, marginTop: 9, lineHeight: 1.2 }}>{b.name}</div>
              </div>
            )
          })}
        </div>
      </section>
    </>
  )

  const colB = (
    <>

      <div className="stk" style={{ order: 6, alignItems: 'center', gap: 2, textAlign: 'center' }}>
        <div style={{ fontSize: 13, color: '#5C617B', paddingBottom: 4 }}>{accountLine}</div>
        <button type="button" onClick={actions.logout} style={{ minHeight: 44, padding: '0 16px', fontSize: 14, fontWeight: 700, color: '#454A66' }}>Se déconnecter</button>
        {s.opinionsConsent && (
          <button type="button" onClick={() => { if (window.confirm('Retirer ton consentement efface tes votes, affinités et pronostics. Continuer ?')) actions.withdrawConsent() }} style={{ minHeight: 44, padding: '0 16px', fontSize: 14, fontWeight: 700, color: '#454A66' }}>Retirer mon consentement (efface mes réponses)</button>
        )}
        {!confirmDelete ? (
          <button type="button" onClick={() => setConfirmDelete(true)} style={{ minHeight: 44, padding: '0 16px', fontSize: 14, fontWeight: 700, color: '#B0301A' }}>Supprimer mon compte</button>
        ) : (
          <div role="alertdialog" aria-label="Confirmer la suppression du compte" className="card stk" style={{ gap: 10, padding: 14, maxWidth: 420, textAlign: 'left' }}>
            <div style={{ fontSize: 14.5, fontWeight: 700 }}>Supprimer définitivement ton compte ?</div>
            <div style={{ fontSize: 13, color: '#454A66', lineHeight: 1.5 }}>Ton compte et toutes tes données (votes, quiz, affinités, pronostics, points, classements, ligues) seront effacés. Cette action est irréversible.</div>
            {deleteError && <div role="alert" style={{ fontSize: 13, fontWeight: 600, color: '#8A1F0E', background: '#FFDFD8', borderRadius: 12, padding: '10px 12px' }}>{deleteError}</div>}
            <div className="row" style={{ gap: 8 }}>
              <button type="button" disabled={deleting} onClick={() => { setConfirmDelete(false); setDeleteError(null) }} className="btn" style={{ flex: 1, background: '#EFEBE2', color: '#14162B' }}>Annuler</button>
              <button type="button" disabled={deleting} onClick={onDelete} className="btn" style={{ flex: 1, background: '#B0301A', color: '#fff' }}>{deleting ? '…' : 'Supprimer'}</button>
            </div>
          </div>
        )}
        <div style={{ fontSize: 12.5, color: '#5C617B', lineHeight: 1.55, padding: '8px 12px 0', maxWidth: 420 }}>
          Mon Petit Vote 2027 est une application civique indépendante et non officielle. Les candidats affichés sont réels (déclarés ou pressentis) ; les votes, quiz et pronostics de l'app n'ont aucune valeur de sondage officiel.
        </div>
        <div style={{ fontSize: 12.5, color: '#5C617B', lineHeight: 1.8, padding: '4px 12px 0', maxWidth: 420 }}>
          <a href="/cgu.html" target="_blank" rel="noopener noreferrer">CGU</a>{' · '}
          <a href="/confidentialite.html" target="_blank" rel="noopener noreferrer">Confidentialité</a>{' · '}
          <a href="/mentions-legales.html" target="_blank" rel="noopener noreferrer">Mentions légales</a>{' · '}
          <a href="mailto:contact@vote27.fr">Contact</a>
        </div>
      </div>
    </>
  )

  return (
    <div className="rise stk" style={{ gap }}>
      <h1 className="sr-only">Profil</h1>
      <ShareCard />
      <Grid2 isWeb={isWeb} gap={gap} colA={colA} colB={colB} />
    </div>
  )
}
