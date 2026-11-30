import React from 'react'
import { Link } from 'react-router-dom'
import { motion } from 'framer-motion'
import { EyeOff, ShieldCheck, Link2, ArrowRight, Sparkles } from 'lucide-react'
import { useApp } from '../store.jsx'
import { Avatar } from '../components/ui.jsx'

const heroMsgs = [
  { text: 'أنا أكبر مشجع ليك! 🔥', x: '6%', y: '12%', delay: 0, rot: -4 },
  { text: 'Your design is amazing ✨', x: '70%', y: '20%', delay: .8, rot: 3 },
  { text: 'قولتلك قبل كده إنك شاطر؟', x: '14%', y: '62%', delay: 1.4, rot: 2 },
  { text: 'Best teacher ever 🙌', x: '64%', y: '68%', delay: 2, rot: -3 },
]

const stagger = (i, base = .08) => ({
  initial: { opacity: 0, y: 26 },
  animate: { opacity: 1, y: 0 },
  transition: { delay: base + i * .12, duration: .55, ease: [0.22, 1, 0.36, 1] },
})

export default function Landing() {
  const { t, user, lang } = useApp()
  const feats = [[EyeOff, 'f1'], [ShieldCheck, 'f2'], [Link2, 'f3']]
  return (
    <div>
      <section className="relative overflow-hidden rounded-3xl px-6 py-20 text-center shadow-2xl shadow-brand-600/20 sm:py-24">
        {/* Gradient backdrop */}
        <div className="absolute inset-0 bg-gradient-to-br from-brand-600 via-fuchsia-600 to-pink-500" />
        <div className="animate-gradient absolute inset-0 bg-gradient-to-tr from-pink-500 via-brand-600 to-fuchsia-600 [background-size:200%_200%] opacity-0 [animation:gradientShift_8s_ease_infinite] mix-blend-screen" />
        {/* Blobs */}
        <div className="float-slow absolute -top-24 -start-24 h-72 w-72 rounded-full bg-white/10 blur-2xl" />
        <div className="float-slow absolute -bottom-24 -end-24 h-72 w-72 rounded-full bg-white/10 blur-2xl [animation-delay:-3s]" />
        <div className="animate-blob absolute left-1/4 top-10 h-40 w-40 rounded-full bg-white/10 blur-xl" />

        {/* Floating anonymous messages */}
        {heroMsgs.map((m, i) => (
          <motion.div
            key={i}
            initial={{ opacity: 0, scale: .6, y: 30 }}
            animate={{ opacity: 1, scale: 1, y: 0 }}
            transition={{ delay: .6 + m.delay, type: 'spring', stiffness: 220, damping: 16 }}
            className="pointer-events-none absolute hidden items-center gap-2 rounded-2xl border border-white/25 bg-white/15 px-3.5 py-2 text-xs font-medium text-white shadow-lg backdrop-blur-md md:flex"
            style={{ insetInlineStart: m.x, top: m.y, rotate: `${m.rot}deg` }}
          >
            <span className="grid h-6 w-6 place-items-center rounded-full bg-white/25"><Sparkles size={12} /></span>
            <span dir={lang === 'ar' ? 'rtl' : 'ltr'}>{m.text}</span>
          </motion.div>
        ))}

        <motion.div {...stagger(0, .05)} className="relative mx-auto mb-5 w-fit">
          <span className="inline-flex items-center gap-2 rounded-full border border-white/30 bg-white/15 px-4 py-1.5 text-xs font-semibold backdrop-blur">
            <Sparkles size={13} /> {t('f1')} · {t('f2')} · {t('f3')}
          </span>
        </motion.div>

        <motion.h1 {...stagger(1, .12)} className="relative mx-auto max-w-2xl text-4xl font-extrabold leading-tight sm:text-6xl">
          {t('tagline')}
        </motion.h1>
        <motion.p {...stagger(2, .24)} className="relative mx-auto mt-5 max-w-xl text-lg text-white/85">{t('sub')}</motion.p>

        <motion.div {...stagger(3, .36)} className="relative mt-9 flex flex-wrap justify-center gap-3">
          <motion.span whileHover={{ scale: 1.05, y: -2 }} whileTap={{ scale: .96 }} className="w-fit">
            <Link to={user ? '/dashboard' : '/signup'} className="btn !rounded-2xl bg-white px-6 !py-3 text-base text-brand-700 shadow-xl hover:bg-brand-50">
              {t('start')}<ArrowRight size={17} className="rtl:rotate-180" />
            </Link>
          </motion.span>
          {!user && (
            <motion.span whileHover={{ scale: 1.05, y: -2 }} whileTap={{ scale: .96 }} className="w-fit">
              <Link to="/login" className="btn !rounded-2xl border border-white/40 px-6 !py-3 text-base text-white backdrop-blur hover:bg-white/10">{t('login')}</Link>
            </motion.span>
          )}
        </motion.div>

        {/* Mock profile preview */}
        <motion.div
          initial={{ opacity: 0, y: 40 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ delay: .55, duration: .6, ease: [0.22, 1, 0.36, 1] }}
          className="relative mx-auto mt-14 max-w-md"
        >
          <div className="glass rounded-3xl p-6 text-start shadow-2xl">
            <div className="flex items-center gap-3">
              <Avatar user={{ firstName: 'M' }} size={52} />
              <div>
                <p className="font-bold text-white">Mohamed 👑</p>
                <p className="text-xs text-white/70" dir="ltr">{location.origin}/u/…</p>
              </div>
            </div>
            <div className="mt-4 space-y-2">
              {[
                lang === 'ar' ? 'حبيبي على الشغل اللي بتعمله 🔥' : 'Love what you build! 🔥',
                lang === 'ar' ? 'شرحك ممتاز، كمّل 💪' : 'Great explanation, keep going 💪',
              ].map((msg, i) => (
                <motion.div
                  key={i}
                  initial={{ opacity: 0, x: 30 }}
                  animate={{ opacity: 1, x: 0 }}
                  transition={{ delay: 1 + i * .35, type: 'spring', stiffness: 200, damping: 18 }}
                  className="w-fit max-w-[85%] rounded-2xl rounded-ss-md bg-white/20 px-4 py-2 text-sm text-white backdrop-blur"
                >
                  {msg}
                </motion.div>
              ))}
            </div>
          </div>
          <div className="float-slow absolute -bottom-6 -end-6 -z-10 h-32 w-32 rounded-3xl bg-gradient-to-br from-pink-400/50 to-brand-400/50 blur-2xl" />
        </motion.div>
      </section>

      <section className="mt-12 grid gap-4 sm:grid-cols-3">
        {feats.map(([Icon, k], i) => (
          <motion.div
            key={k}
            initial={{ opacity: 0, y: 24 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true, margin: '-60px' }}
            transition={{ delay: i * .12, duration: .45, ease: [0.22, 1, 0.36, 1] }}
            whileHover={{ y: -8, transition: { type: 'spring', stiffness: 350, damping: 18 } }}
            className="card-glow card hover:shadow-xl hover:shadow-brand-600/10"
          >
            <motion.span
              whileHover={{ rotate: [0, -10, 10, 0], scale: 1.15 }}
              transition={{ duration: .5 }}
              className="grid h-11 w-11 place-items-center rounded-xl bg-gradient-to-br from-brand-500/15 to-fuchsia-500/15 text-brand-600 dark:text-brand-300"
            ><Icon size={22} /></motion.span>
            <h3 className="mt-4 font-bold">{t(k)}</h3>
            <p className="mt-1 text-sm text-slate-500">{t(k + 'd')}</p>
          </motion.div>
        ))}
      </section>
    </div>
  )
}
