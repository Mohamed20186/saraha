import React, { useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Camera, LogOut, Trash2 } from 'lucide-react'
import { api } from '../api.js'
import { useApp } from '../store.jsx'
import { Field, Submit, Avatar, ErrorBox } from '../components/ui.jsx'

export default function Settings() {
  const { t, te, user, setUser, notify, lang, setLang, dark, setDark } = useApp()
  const [firstName, setFirst] = useState(user.firstName); const [lastName, setLast] = useState(user.lastName)
  const [busy, setBusy] = useState(false); const [err, setErr] = useState(''); const fileRef = useRef()
  const save = async (e) => {
    e.preventDefault(); setBusy(true); setErr('')
    try { setUser(await api.updateProfile({ firstName: firstName.trim(), lastName: lastName.trim() })); notify(t('saved')) }
    catch (x) { setErr(te(x)) } finally { setBusy(false) }
  }
  const upload = async (e) => {
    const file = e.target.files?.[0]; if (!file) return
    setErr(''); try { setUser(await api.uploadImage(file)); notify(t('saved')) } catch (x) { setErr(te(x)) }
    e.target.value = ''
  }
  const nav = useNavigate()
  const [pw, setPw] = useState({ oldPassword: '', password: '', confirmPassword: '' }); const [pwBusy, setPwBusy] = useState(false); const [pwErr, setPwErr] = useState('')
  const changePw = async (e) => {
    e.preventDefault(); setPwBusy(true); setPwErr('')
    try { await api.changePassword(pw); setPw({ oldPassword: '', password: '', confirmPassword: '' }); notify(t('passChanged')) }
    catch (x) { setPwErr(te(x)) } finally { setPwBusy(false) }
  }
  const [delOpen, setDelOpen] = useState(false); const [delPw, setDelPw] = useState(''); const [delBusy, setDelBusy] = useState(false); const [delErr, setDelErr] = useState('')
  const del = async (e) => {
    e.preventDefault(); setDelBusy(true); setDelErr('')
    try { await api.deleteAccount(delPw); setUser(null); nav('/') }
    catch (x) { setDelErr(te(x)); setDelBusy(false) }
  }
  const logoutAll = async () => { await api.logout(true); setUser(null); nav('/') }
  const seg = (on, label, fn) => <button type="button" onClick={fn} className={`btn !py-1.5 ${on ? 'bg-brand-600 text-white' : 'btn-outline'}`}>{label}</button>
  return (
    <div className="mx-auto max-w-xl space-y-6">
      <form onSubmit={save} className="card space-y-4">
        <h1 className="text-xl font-extrabold">{t('profile')}</h1>
        <ErrorBox>{err}</ErrorBox>
        <div className="flex items-center gap-4">
          <button type="button" onClick={() => fileRef.current.click()} className="group relative rounded-full">
            <Avatar user={user} size={72} />
            <span className="absolute inset-0 grid place-items-center rounded-full bg-black/45 text-white opacity-0 transition group-hover:opacity-100"><Camera size={20} /></span>
          </button>
          <button type="button" className="btn-outline" onClick={() => fileRef.current.click()}>{t('changePhoto')}</button>
          <input ref={fileRef} type="file" accept="image/png,image/jpeg,image/webp" hidden onChange={upload} />
        </div>
        <div className="grid grid-cols-2 gap-3">
          <Field label={t('firstName')} value={firstName} onChange={(e) => setFirst(e.target.value)} required minLength={3} maxLength={50} />
          <Field label={t('lastName')} value={lastName} onChange={(e) => setLast(e.target.value)} required minLength={3} maxLength={50} />
        </div>
        <Field label={t('email')} value={user.email} disabled dir="ltr" />
        <Submit loading={busy}>{t('save')}</Submit>
      </form>
      <form onSubmit={changePw} className="card space-y-4">
        <h2 className="text-lg font-extrabold">{t('changePass')}</h2>
        <ErrorBox>{pwErr}</ErrorBox>
        <Field label={t('oldPass')} type="password" value={pw.oldPassword} onChange={(e) => setPw({ ...pw, oldPassword: e.target.value })} required dir="ltr" autoComplete="current-password" />
        <Field label={t('newPass')} type="password" value={pw.password} onChange={(e) => setPw({ ...pw, password: e.target.value })} required minLength={8} dir="ltr" autoComplete="new-password" />
        <Field label={t('confirmPassword')} type="password" value={pw.confirmPassword} onChange={(e) => setPw({ ...pw, confirmPassword: e.target.value })} required minLength={8} dir="ltr" autoComplete="new-password" />
        <Submit loading={pwBusy}>{t('changePass')}</Submit>
        <button type="button" className="btn-outline w-full" onClick={logoutAll}><LogOut size={16} />{t('logoutAll')}</button>
      </form>
      <div className="card space-y-4">
        <div className="flex items-center justify-between"><span className="font-medium">Language / اللغة</span><span className="flex gap-2">{seg(lang === 'ar', 'العربية', () => setLang('ar'))}{seg(lang === 'en', 'English', () => setLang('en'))}</span></div>
        <div className="flex items-center justify-between"><span className="font-medium">Theme / المظهر</span><span className="flex gap-2">{seg(!dark, 'Light ☀️', () => setDark(false))}{seg(dark, 'Dark 🌙', () => setDark(true))}</span></div>
      </div>
      <div className="card space-y-3 !border-red-300 dark:!border-red-900">
        <h2 className="text-lg font-extrabold text-red-600">{t('danger')}</h2>
        <p className="text-sm text-slate-500 dark:text-slate-400">{t('delWarn')}</p>
        {!delOpen ? <button type="button" className="btn-outline !border-red-300 !text-red-600" onClick={() => setDelOpen(true)}><Trash2 size={16} />{t('delAccount')}</button> : (
          <form onSubmit={del} className="space-y-3">
            <ErrorBox>{delErr}</ErrorBox>
            <Field label={t('delConfirm')} type="password" value={delPw} onChange={(e) => setDelPw(e.target.value)} required dir="ltr" autoComplete="current-password" />
            <div className="flex gap-2">
              <button type="submit" disabled={delBusy} className="btn bg-red-600 text-white hover:bg-red-700 disabled:opacity-60"><Trash2 size={16} />{t('delNow')}</button>
              <button type="button" className="btn-outline" onClick={() => { setDelOpen(false); setDelPw(''); setDelErr('') }}>{t('cancel')}</button>
            </div>
          </form>
        )}
      </div>
    </div>
  )
}
