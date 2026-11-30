import React, { useEffect, useState } from 'react'
import { useParams, Link } from 'react-router-dom'
import { motion } from 'framer-motion'
import { Send, CheckCircle2, Paperclip, X } from 'lucide-react'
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
  if (u === undefined) return <div className="mx-auto max-w-lg"><div className="skeleton h-80" /></div>
  if (u === null) return <p className="py-20 text-center text-slate-500">{t('userNone')}</p>
  return (
    <div className="mx-auto max-w-lg animate-pop">
      <div className="card !p-8 text-center">
        <div className="mx-auto w-fit"><Avatar user={u} size={80} /></div>
        <h1 className="mt-4 text-xl font-extrabold">{fullName(u)}</h1>
        <p className="mt-2 text-slate-500">{t('askMe')}</p>
        {state === 'done' ? (
          <motion.div initial={{ opacity: 0, scale: .9 }} animate={{ opacity: 1, scale: 1 }} transition={{ type: 'spring', stiffness: 300, damping: 18 }} className="mt-6 rounded-2xl bg-emerald-50 p-6 text-emerald-700 dark:bg-emerald-950/40 dark:text-emerald-300">
            <motion.span initial={{ scale: 0, rotate: -90 }} animate={{ scale: 1, rotate: 0 }} transition={{ delay: .15, type: 'spring', stiffness: 400, damping: 12 }} className="inline-block"><CheckCircle2 className="mx-auto mb-2" /></motion.span>{t('sentOk')}
            <button className="btn-outline mt-4" onClick={() => setState('idle')}>{t('sendAnon')}</button>
          </motion.div>
        ) : (
          <form onSubmit={send} className="mt-6 space-y-3 text-start">
            <ErrorBox>{err}</ErrorBox>
            <textarea className="input min-h-32 resize-none" maxLength={5000} value={text} onChange={(e) => setText(e.target.value)} placeholder={t('writeMsg')} />
            {files.length > 0 && <div className="flex flex-wrap gap-2">{files.map((f, i) => (
              <span key={i} className="inline-flex max-w-[11rem] items-center gap-1 rounded-lg bg-slate-100 py-1 ps-2 pe-1 text-xs dark:bg-slate-800"><span className="truncate" dir="ltr">{f.name}</span><button type="button" className="rounded p-0.5 hover:text-rose-500" onClick={() => setFiles(files.filter((_, j) => j !== i))}><X size={12} /></button></span>))}</div>}
            <input ref={fileRef} type="file" hidden multiple accept="image/*,application/pdf" onChange={pick} />
            <div className="flex items-center justify-between">
              <span className="flex items-center gap-2"><button type="button" className="btn-ghost !px-2 !py-1.5 text-xs" disabled={files.length >= 3} onClick={() => fileRef.current.click()} title={t('attachHint')}><Paperclip size={15} />{t('attach')}</button></span>
              <span className="text-xs text-slate-400">{text.length}/5000 {t('chars')}</span>
              <button className="btn-primary" disabled={state === 'busy' || (!text.trim() && !files.length)}><Send size={16} className="rtl:-scale-x-100" />{t('send')}</button>
            </div>
          </form>
        )}
      </div>
      <p className="mt-4 text-center text-sm"><Link to="/signup" className="text-brand-600">{t('signup')} →</Link></p>
    </div>
  )
}
