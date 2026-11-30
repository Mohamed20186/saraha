import React, { useCallback, useEffect, useState } from 'react'
import { motion, AnimatePresence } from 'framer-motion'
import { Copy, Check, Star, Trash2, Inbox, Mail, Heart, FileText, Loader2 } from 'lucide-react'
import { api, fullName, imageUrl } from '../api.js'
import { useApp } from '../store.jsx'
import { timeAgo } from '../components/ui.jsx'

const FILTERS = [['all', 'all'], ['unread', 'unread'], ['starred', 'favs']]
const isImg = (p) => /\.(png|jpe?g|webp|gif)$/i.test(p)

function CountUp({ value }) {
  const [n, setN] = useState(0)
  useEffect(() => {
    if (value == null) return
    let raf; const start = performance.now(); const from = 0; const to = Number(value) || 0
    const dur = Math.min(900, 350 + to * 12)
    const tick = (now) => {
      const p = Math.min(1, (now - start) / dur)
      setN(Math.round(from + (to - from) * (1 - Math.pow(1 - p, 3))))
      if (p < 1) raf = requestAnimationFrame(tick)
    }
    raf = requestAnimationFrame(tick)
    return () => cancelAnimationFrame(raf)
  }, [value])
  return <>{n ?? '–'}</>
}

export default function Dashboard() {
  const { t, te, user, notify } = useApp()
  const [msgs, setMsgs] = useState(null)
  const [meta, setMeta] = useState({})
  const [counts, setCounts] = useState(null)
  const [tab, setTab] = useState('all')
  const [more, setMore] = useState(false)
  const [copied, setCopied] = useState(false)
  const link = `${location.origin}/u/${user.id}`

  const loadCounts = useCallback(() => Promise.all(['all', 'unread', 'starred'].map((f) => api.messages.count(f))).then(([a, u, s]) => setCounts({ all: a, unread: u, starred: s })).catch(() => {}), [])
  const load = useCallback(async (filter) => {
    setMsgs(null)
    try { const r = await api.messages.list({ filter }); setMsgs(r.items); setMeta(r.meta) } catch (e) { notify(te(e), 'err'); setMsgs([]) }
  }, [])
  useEffect(() => { load(tab) }, [tab])
  useEffect(() => { loadCounts() }, [])

  const loadMore = async () => {
    setMore(true)
    try { const r = await api.messages.list({ filter: tab, page: (meta.currentPage || 1) + 1 }); setMsgs((m) => [...m, ...r.items]); setMeta(r.meta) } catch (e) { notify(te(e), 'err') }
    setMore(false)
  }
  const patch = async (m, p) => {
    const prev = msgs; setMsgs(msgs.map((x) => (x.id === m.id ? { ...x, ...p } : x)))
    try { await api.messages.patch(m.id, p); loadCounts() } catch (e) { setMsgs(prev); notify(te(e), 'err') }
  }
  const del = async (m) => {
    try { await api.messages.remove(m.id); setMsgs((x) => x.filter((y) => y.id !== m.id)); loadCounts() } catch (e) { notify(te(e), 'err') }
  }
  const copy = () => { navigator.clipboard?.writeText(link); setCopied(true); notify(t('copied')); setTimeout(() => setCopied(false), 1800) }
  const shown = (msgs || []).filter((m) => tab === 'all' || (tab === 'unread' ? !m.isRead : m.isStarred))
  const stats = [[Inbox, t('total'), counts?.all], [Mail, t('newMsgs'), counts?.unread], [Heart, t('favCount'), counts?.starred]]
  return (
    <div className="space-y-6">
      <motion.h1 initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} className="text-2xl font-extrabold">{fullName(user)} 👋</motion.h1>
      <motion.div
        initial={{ opacity: 0, y: 16 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: .08, duration: .45, ease: [0.22, 1, 0.36, 1] }}
        className="card card-glow relative overflow-hidden bg-gradient-to-br from-brand-600 via-fuchsia-600 to-pink-500 !border-0 text-white"
      >
        <div className="animate-blob absolute -end-10 -top-16 h-48 w-48 rounded-full bg-white/15 blur-2xl" />
        <div className="float-slow absolute -bottom-16 start-1/3 h-40 w-40 rounded-full bg-white/10 blur-2xl [animation-delay:-4s]" />
        <p className="relative text-sm text-white/80">{t('yourLink')}</p>
        <div className="relative mt-2 flex flex-col gap-3 sm:flex-row">
          <div dir="ltr" className="flex-1 truncate rounded-xl bg-white/15 px-4 py-2.5 text-sm backdrop-blur-sm">{link}</div>
          <motion.button
            whileTap={{ scale: .94 }}
            onClick={copy}
            className="btn relative overflow-hidden bg-white text-brand-700 shadow-lg hover:bg-brand-50"
          >
            <AnimatePresence mode="wait" initial={false}>
              <motion.span key={String(copied)} initial={{ y: 8, opacity: 0 }} animate={{ y: 0, opacity: 1 }} exit={{ y: -8, opacity: 0 }} transition={{ duration: .15 }} className="inline-flex items-center gap-2">
                {copied ? <Check size={16} /> : <Copy size={16} />}{copied ? t('copied') : t('copy')}
              </motion.span>
            </AnimatePresence>
          </motion.button>
        </div>
      </motion.div>
      <div className="grid grid-cols-3 gap-3">
        {stats.map(([Icon, label, n], i) => (
          <motion.div
            key={label}
            initial={{ opacity: 0, y: 18 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: .15 + i * .08, duration: .4 }}
            whileHover={{ y: -4 }}
            className="card-glow card !p-4 text-center"
          >
            <Icon className="mx-auto text-brand-500" size={20} />
            <div className="mt-1 text-2xl font-extrabold tabular-nums"><CountUp value={n} /></div>
            <div className="text-xs text-slate-500">{label}</div>
          </motion.div>
        ))}
      </div>
      <div className="flex gap-2">
        {FILTERS.map(([k, l]) => (
          <button key={k} onClick={() => setTab(k)} className={`btn relative !py-1.5 ${tab === k ? 'text-white' : 'btn-outline'}`}>
            {tab === k && <motion.span layoutId="tab" className="absolute inset-0 rounded-xl bg-brand-600" transition={{ type: 'spring', stiffness: 400, damping: 30 }} />}
            <span className="relative">{t(l === 'unread' ? 'unread' : l)}</span>
          </button>
        ))}
      </div>
      {!msgs ? <div className="space-y-3">{[0, 1, 2].map((i) => <div key={i} className="skeleton h-24" />)}</div> : shown.length === 0 ? (
        <motion.div
          initial={{ opacity: 0, scale: .96 }} animate={{ opacity: 1, scale: 1 }}
          className="card card-glow py-16 text-center text-slate-500"
        >
          <motion.div
            animate={{ y: [0, -8, 0], rotate: [0, -4, 4, 0] }}
            transition={{ repeat: Infinity, duration: 4, ease: 'easeInOut' }}
            className="mx-auto mb-3 inline-flex text-brand-400"
          ><Inbox size={42} /></motion.div>
          {t('empty')}
        </motion.div>
      ) : (
        <>
        <ul className="space-y-3">
          <AnimatePresence initial={false}>
          {shown.map((m) => (
            <motion.li layout key={m.id} initial={{ opacity: 0, y: 16, scale: .98 }} animate={{ opacity: 1, y: 0, scale: 1 }} exit={{ opacity: 0, x: 60, scale: .95 }} whileHover={{ y: -2 }} transition={{ type: 'spring', stiffness: 380, damping: 32 }} onClick={() => !m.isRead && patch(m, { isRead: true })} className={`card cursor-pointer !p-4 ${!m.isRead ? 'border-brand-400 ring-2 ring-brand-500/10' : ''}`}>
              {m.content && <p className="whitespace-pre-wrap break-words leading-relaxed">{m.content}</p>}
              {m.attachments?.length > 0 && (
                <div className="mt-3 flex flex-wrap gap-2" onClick={(e) => e.stopPropagation()}>
                  {m.attachments.map((a) => isImg(a)
                    ? <a key={a} href={imageUrl(a)} target="_blank" rel="noreferrer"><img src={imageUrl(a)} alt="" className="h-24 w-24 rounded-xl object-cover transition hover:scale-105" /></a>
                    : <a key={a} href={imageUrl(a)} target="_blank" rel="noreferrer" className="btn-outline !py-2" title={t('openFile')}><FileText size={16} />PDF</a>)}
                </div>
              )}
              <div className="mt-3 flex items-center justify-between text-xs text-slate-400">
                <span className="flex items-center gap-2">{!m.isRead && <span className="rounded-full bg-brand-600 px-2 py-0.5 text-white">{t('unread')}</span>}{timeAgo(new Date(m.createdAt).getTime(), t)}</span>
                <span className="flex gap-1">
                  <button className="btn-ghost !p-2" title={t('star')} onClick={(e) => { e.stopPropagation(); patch(m, { isStarred: !m.isStarred }) }}><motion.span key={String(m.isStarred)} initial={{ scale: .5, rotate: -30 }} animate={{ scale: 1, rotate: 0 }} transition={{ type: 'spring', stiffness: 500, damping: 14 }} className="inline-flex"><Star size={16} className={m.isStarred ? 'fill-amber-400 text-amber-400' : ''} /></motion.span></button>
                  <button className="btn-ghost !p-2 hover:!text-rose-500" title={t('del')} onClick={(e) => { e.stopPropagation(); del(m) }}><Trash2 size={16} /></button>
                </span>
              </div>
            </motion.li>
          ))}
          </AnimatePresence>
        </ul>
        {meta.hasNextPage && <motion.button whileTap={{ scale: .96 }} className="btn-outline mx-auto flex" disabled={more} onClick={loadMore}>{more && <Loader2 className="animate-spin" size={15} />}{t('loadMore')}</motion.button>}
        </>
      )}
    </div>
  )
}
