import React, { useEffect, useState } from 'react'
import { useParams, Link } from 'react-router-dom'
import { motion } from 'framer-motion'
import { Send, CheckCircle2, Paperclip, X, Sparkles } from 'lucide-react'
import { api, fullName } from '../api.js'
import { useApp } from '../store.jsx'
import { ErrorBox, Avatar } from '../components/ui.jsx'

export default function PublicProfile() {
  const { id } = useParams(); const { t, te } = useApp()
  const [u, setU] = useState(undefined); const [text, setText] = useState(''); const [state, setState] = useState('idle'); const [err, setErr] = useState(''); const [files, setFiles] = useState([]); const fileRef = React.useRef()
  useEffect(() => { api.getUser(id).then(setU).catch((x) => { setErr(te(x)); setU(null) }) }, [id])
  const send = async (e) => { e.preventDefault(); setState('busy'); setErr('')
    try { await api.messages.send(id, { content: text.trim() || undefined, files }); setText(''); setFiles([]); setState('done') } catch (x) { setErr(te(x)); setState('idle') } }
  const pick = (e) => { const ok = [...e.target.files].filter((f) => /^image\/|application\/pdf/.test(f.type)); if (ok.length < e.target.files.length) setErr(t('msgFileBad')); setFiles((x) => [...x, ...ok].slice(0, 3)); e.target.value = '' }
  if (u === undefined) return (
    <div className="mx-auto max-w-lg space-y-4">
      <div className="skeleton h-40 !rounded-3xl" />
      <div className="skeleton h-48 !rounded-3xl" />
    </div>
  )
  if (u === null) return <p className="py-20 text-center text-slate-500">{t('userNone')}</p>
  return (
    <div className="mx-auto max-w-lg">
      <motion.div
        initial={{ opacity: 0, y: 24, scale: .97 }}
        animate={{ opacity: 1, y: 0, scale: 1 }}
        transition={{ duration: .5, ease: [0.22, 1, 0.36, 1] }}
        className="card-glow card !p-8 text-center"
      >
        {/* Avatar with glowing ring */}
        <motion.div
          initial={{ scale: 0, rotate: -20 }}
          animate={{ scale: 1, rotate: 0 }}
          transition={{ type: 'spring', stiffness: 260, damping: 16, delay: .1 }}
          className="relative mx-auto w-fit"
        >
          <div className="pulse-glow absolute -inset-2 rounded-full bg-gradient-to-br from-brand-500/40 to-fuchsia-500/40 blur-md" />
          <div className="relative rounded-full ring-4 ring-brand-500/20">
            <Avatar user={u} size={84} />
          </div>
          <motion.span
            animate={{ y: [0, -6, 0] }}
            transition={{ repeat: Infinity, duration: 2.4, ease: 'easeInOut', delay: .5 }}
            className="absolute -bottom-1 -end-1 grid h-8 w-8 place-items-center rounded-full bg-gradient-to-br from-brand-600 to-fuchsia-600 text-white shadow-lg"
          ><Sparkles size={14} /></motion.span>
        </motion.div>

        <motion.h1
          initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: .2 }}
          className="mt-4 text-2xl font-extrabold"
        >{fullName(u)}</motion.h1>
        <motion.p
          initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: .3 }}
          className="mt-2 text-slate-500"
        >{t('askMe')}</motion.p>

        {state === 'done' ? (
          <motion.div initial={{ opacity: 0, scale: .9 }} animate={{ opacity: 1, scale: 1 }} transition={{ type: 'spring', stiffness: 300, damping: 18 }} className="mt-6 rounded-2xl bg-emerald-50 p-6 text-emerald-700 dark:bg-emerald-950/40 dark:text-emerald-300">
            <motion.span initial={{ scale: 0, rotate: -90 }} animate={{ scale: 1, rotate: 0 }} transition={{ delay: .15, type: 'spring', stiffness: 400, damping: 12 }} className="inline-block"><CheckCircle2 className="mx-auto mb-2" size={30} /></motion.span>{t('sentOk')}
            <motion.button whileHover={{ scale: 1.04 }} whileTap={{ scale: .95 }} className="btn-outline mt-4" onClick={() => setState('idle')}>{t('sendAnon')}</motion.button>
          </motion.div>
        ) : (
          <motion.form
            onSubmit={send}
            initial={{ opacity: 0, y: 14 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: .35 }}
            className="mt-6 space-y-3 text-start"
          >
            <ErrorBox>{err}</ErrorBox>
            <div className="relative">
              <textarea className="input min-h-32 resize-none" maxLength={5000} value={text} onChange={(e) => setText(e.target.value)} placeholder={t('writeMsg')} />
              <motion.span
                animate={text.length ? { scale: 1 } : { scale: 0 }}
                className="pointer-events-none absolute end-4 top-4 text-brand-400"
              ><Sparkles size={14} /></motion.span>
            </div>
            {files.length > 0 && <div className="flex flex-wrap gap-2">{files.map((f, i) => (
              <motion.span
                key={i}
                initial={{ opacity: 0, scale: .8 }} animate={{ opacity: 1, scale: 1 }}
                exit={{ opacity: 0, scale: .8 }}
                className="inline-flex max-w-[11rem] items-center gap-1 rounded-lg bg-slate-100 py-1 ps-2 pe-1 text-xs dark:bg-slate-800"
              ><span className="truncate" dir="ltr">{f.name}</span><button type="button" className="rounded p-0.5 hover:text-rose-500" onClick={() => setFiles(files.filter((_, j) => j !== i))}><X size={12} /></button></motion.span>))}</div>}
            <input ref={fileRef} type="file" hidden multiple accept="image/*,application/pdf" onChange={pick} />
            <div className="flex items-center justify-between">
              <span className="flex items-center gap-2"><button type="button" className="btn-ghost !px-2 !py-1.5 text-xs" disabled={files.length >= 3} onClick={() => fileRef.current.click()} title={t('attachHint')}><Paperclip size={15} />{t('attach')}</button></span>
              <span className={`text-xs ${text.length > 4500 ? 'text-amber-500' : 'text-slate-400'}`}>{text.length}/5000 {t('chars')}</span>
              <motion.button whileHover={{ scale: 1.04 }} whileTap={{ scale: .94 }} className="btn-primary" disabled={state === 'busy' || (!text.trim() && !files.length)}>
                <Send size={16} className="rtl:-scale-x-100" />{t('send')}
              </motion.button>
            </div>
          </motion.form>
        )}
      </motion.div>
      <motion.p
        initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: .55 }}
        className="mt-4 text-center text-sm"
      ><Link to="/signup" className="font-medium text-brand-600 transition hover:underline">{t('signup')} →</Link></motion.p>
    </div>
  )
}
