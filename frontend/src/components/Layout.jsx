import React, { useEffect, useState } from 'react'
import { Link, NavLink, useNavigate } from 'react-router-dom'
import { motion, AnimatePresence } from 'framer-motion'
import { Moon, Sun, Languages, LogOut, MessageCircleHeart, Inbox, Settings } from 'lucide-react'
import { useApp } from '../store.jsx'
import { api } from '../api.js'

export function Logo() {
  return (
    <Link to="/" className="group flex items-center gap-2.5">
      <motion.span
        whileHover={{ rotate: [0, -8, 8, 0], scale: 1.12 }}
        transition={{ duration: .45, ease: 'easeInOut' }}
        className="relative grid h-9 w-9 place-items-center rounded-xl bg-gradient-to-br from-brand-600 to-fuchsia-600 text-white shadow-lg shadow-brand-600/30"
      >
        <MessageCircleHeart size={19} />
        <span className="pulse-glow absolute -inset-1 -z-10 rounded-2xl bg-brand-500/30 blur-md" />
      </motion.span>
      <span className="text-lg font-extrabold">
        <span className="text-gradient animate-gradient">{`Saraha`}</span>
      </span>
    </Link>
  )
}

export default function Layout({ children }) {
  const { t, lang, setLang, dark, setDark, user, setUser } = useApp()
  const nav = useNavigate()
  const [scrolled, setScrolled] = useState(false)
  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 8)
    onScroll()
    window.addEventListener('scroll', onScroll, { passive: true })
    return () => window.removeEventListener('scroll', onScroll)
  }, [])
  const logout = async (everywhere = false) => { await api.logout(everywhere); setUser(null); nav('/') }
  const link = ({ isActive }) => `btn-ghost !px-3 ${isActive ? '!bg-brand-50 !text-brand-700 dark:!bg-slate-800 dark:!text-brand-200' : ''}`
  return (
    <div className="relative flex min-h-screen flex-col">
      {/* Animated ambient background */}
      <div aria-hidden className="pointer-events-none fixed inset-0 -z-10 overflow-hidden">
        <div className="float-slower absolute -top-40 start-[-10%] h-96 w-96 rounded-full bg-brand-500/15 blur-3xl dark:bg-brand-500/10" />
        <div className="float-slower absolute top-1/3 end-[-12%] h-[28rem] w-[28rem] rounded-full bg-fuchsia-500/10 blur-3xl [animation-delay:-5s]" />
        <div className="float-slower absolute bottom-[-20%] start-1/3 h-80 w-80 rounded-full bg-pink-500/10 blur-3xl [animation-delay:-9s]" />
      </div>

      <header className={`sticky top-0 z-40 transition-all duration-300 ${scrolled
        ? 'border-b border-slate-200/70 bg-white/75 shadow-sm backdrop-blur-xl dark:border-slate-800 dark:bg-slate-950/75'
        : 'border-b border-transparent bg-transparent'}`}>
        <div className="mx-auto flex h-16 max-w-5xl items-center justify-between px-4">
          <Logo />
          <nav className="flex items-center gap-1">
            {user && <>
              <NavLink to="/dashboard" className={link}><Inbox size={16} /><span className="hidden sm:inline">{t('dashboard')}</span></NavLink>
              <NavLink to="/settings" className={link}><Settings size={16} /><span className="hidden sm:inline">{t('settings')}</span></NavLink>
            </>}
            <button className="btn-ghost !px-3" onClick={() => setLang(lang === 'ar' ? 'en' : 'ar')} title="Language">
              <motion.span whileHover={{ rotate: 15 }} className="inline-flex"><Languages size={16} /></motion.span>
              <span className="hidden sm:inline">{t('lang')}</span>
            </button>
            <button className="btn-ghost !px-3" onClick={() => setDark(!dark)} title={t('dark')}>
              <AnimatePresence mode="wait" initial={false}>
                <motion.span key={String(dark)} initial={{ rotate: -120, opacity: 0, scale: .5 }} animate={{ rotate: 0, opacity: 1, scale: 1 }} exit={{ rotate: 120, opacity: 0, scale: .5 }} transition={{ type: 'spring', stiffness: 300, damping: 20 }} className="inline-flex">
                  {dark ? <Sun size={16} /> : <Moon size={16} />}
                </motion.span>
              </AnimatePresence>
            </button>
            {user
              ? <button className="btn-ghost !px-3" onClick={() => logout(false)}><LogOut size={16} /><span className="hidden sm:inline">{t('logout')}</span></button>
              : <>
                  <Link to="/login" className="btn-ghost">{t('login')}</Link>
                  <motion.span whileHover={{ scale: 1.04 }} whileTap={{ scale: .96 }} className="hidden sm:inline-flex">
                    <Link to="/signup" className="btn-primary">{t('signup')}</Link>
                  </motion.span>
                </>}
          </nav>
        </div>
      </header>

      <main className="mx-auto w-full max-w-5xl flex-1 px-4 py-8">{children}</main>

      <footer className="relative py-10 text-center text-xs text-slate-400">
        <p className="inline-flex items-center gap-2">
          {t('madeBy')}
          <motion.img
            src="/developer.jpg" alt="Mohamed Abd-Elrahim" width="28" height="28" loading="lazy"
            whileHover={{ scale: 1.3, rotate: 8 }}
            transition={{ type: 'spring', stiffness: 300, damping: 12 }}
            className="h-7 w-7 rounded-full object-cover ring-2 ring-brand-500/40"
          />
          <span className="font-semibold text-gradient" dir="ltr">Mohamed Abd-Elrahim</span> 🌚
        </p>
        <p className="mt-1.5">{t('mockNote')}</p>
      </footer>
    </div>
  )
}
