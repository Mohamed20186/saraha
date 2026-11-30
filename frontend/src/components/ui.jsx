import React, { useState } from 'react'
import { useApp } from '../store.jsx'
import { imageUrl } from '../api.js'
import { Loader2, Eye, EyeOff } from 'lucide-react'
import { motion, AnimatePresence } from 'framer-motion'

export function Field({ label, error, type, ...props }) {
  const [show, setShow] = useState(false)
  const { t } = useApp()
  const isPass = type === 'password'
  return (
    <label className="block">
      <span className="mb-1.5 block text-sm font-medium text-slate-600 dark:text-slate-300">{label}</span>
      <span className="relative block">
        <input className={`input ${isPass ? 'pe-11' : ''} ${error ? '!border-rose-500' : ''}`} type={isPass && show ? 'text' : type} {...props} />
        {isPass && (
          <button type="button" tabIndex={-1} onClick={() => setShow(!show)} aria-label={show ? t('hidePass') : t('showPass')} title={show ? t('hidePass') : t('showPass')}
            className="absolute end-1.5 top-1/2 grid h-8 w-8 -translate-y-1/2 place-items-center rounded-lg text-slate-400 transition hover:bg-slate-100 hover:text-brand-600 active:scale-90 dark:hover:bg-slate-800">
            <AnimatePresence mode="wait" initial={false}>
              <motion.span key={String(show)} initial={{ opacity: 0, scale: .6 }} animate={{ opacity: 1, scale: 1 }} exit={{ opacity: 0, scale: .6 }} transition={{ duration: .12 }} className="inline-flex">
                {show ? <EyeOff size={17} /> : <Eye size={17} />}
              </motion.span>
            </AnimatePresence>
          </button>
        )}
      </span>
      {error && <span className="mt-1 block text-xs text-rose-500">{error}</span>}
    </label>
  )
}
export function Submit({ loading, children, ...p }) {
  return <button className="btn-primary w-full" disabled={loading} {...p}>{loading && <Loader2 className="animate-spin" size={16} />}{children}</button>
}
export function AuthCard({ title, subtitle, children, footer }) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 22, scale: .98 }}
      animate={{ opacity: 1, y: 0, scale: 1 }}
      transition={{ duration: .45, ease: [0.22, 1, 0.36, 1] }}
      className="mx-auto mt-6 max-w-md"
    >
      <div className="card-glow card relative !p-8">
        {/* gradient top accent */}
        <div className="absolute inset-x-8 top-0 h-1 rounded-b-full bg-gradient-to-r from-brand-500 via-fuchsia-500 to-pink-500" />
        <motion.div
          initial={{ scale: 0, rotate: -30 }}
          animate={{ scale: 1, rotate: 0 }}
          transition={{ type: 'spring', stiffness: 300, damping: 15, delay: .1 }}
          className="mb-5 grid h-12 w-12 place-items-center rounded-2xl bg-gradient-to-br from-brand-600 to-fuchsia-600 text-lg font-extrabold text-white shadow-lg shadow-brand-600/30"
        >ص</motion.div>
        <h1 className="text-2xl font-extrabold">{title}</h1>
        {subtitle && <p className="mt-1 text-sm text-slate-500">{subtitle}</p>}
        <div className="mt-6 space-y-4">{children}</div>
      </div>
      {footer && (
        <motion.p initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: .3 }} className="mt-4 text-center text-sm text-slate-500">{footer}</motion.p>
      )}
    </motion.div>
  )
}
export function ErrorBox({ children }) {
  return <AnimatePresence>{children ? <motion.div key={String(children)} initial={{ opacity: 0, height: 0, x: 0 }} animate={{ opacity: 1, height: 'auto', x: [0, -6, 6, -4, 4, 0] }} exit={{ opacity: 0, height: 0 }} transition={{ duration: .35 }} className="overflow-hidden rounded-xl bg-rose-50 px-3 py-2 text-sm text-rose-600 dark:bg-rose-950/40">{children}</motion.div> : null}</AnimatePresence>
}
export function timeAgo(ts, t) {
  const m = Math.floor((Date.now() - ts) / 60000)
  if (m < 1) return t('now')
  if (m < 60) return m + ' ' + t('min')
  const h = Math.floor(m / 60)
  return h < 24 ? h + ' ' + t('hr') : Math.floor(h / 24) + ' ' + t('day')
}

export function Avatar({ user, size = 80 }) {
  const src = imageUrl(user?.image)
  const initial = (user?.firstName || '?')[0]
  const wrap = { width: size, height: size }
  return (
    <motion.span
      whileHover={{ scale: 1.06 }}
      transition={{ type: 'spring', stiffness: 300, damping: 15 }}
      className="inline-block rounded-full ring-2 ring-brand-500/20"
      style={wrap}
    >
      {src
        ? <img src={src} alt="" style={wrap} className="rounded-full object-cover" />
        : <div style={{ ...wrap, fontSize: size / 2.4 }} className="grid place-items-center rounded-full bg-gradient-to-br from-brand-600 to-fuchsia-600 font-extrabold text-white">{initial}</div>}
    </motion.span>
  )
}
