// Auth, user and message endpoints call the real Saraha backend.
//
// Backend base URL: VITE_API_URL (default "/api", which the Vite dev server proxies to
// http://localhost:3000, see vite.config.js).
export const API_URL = (import.meta.env.VITE_API_URL ?? '/api').replace(/\/$/, '')
const TOKENS = 'saraha_tokens'

export class ApiError extends Error {
  constructor(message, status = 0, errors = []) { super(message); this.status = status; this.errors = errors }
}

export const tokens = {
  get: () => { try { return JSON.parse(localStorage.getItem(TOKENS)) } catch { return null } },
  set: (t) => localStorage.setItem(TOKENS, JSON.stringify(t)),
  clear: () => localStorage.removeItem(TOKENS),
}
const lang = () => localStorage.getItem('lang') || 'ar'

async function raw(path, { method = 'GET', body, token, form, full } = {}) {
  const headers = { 'Accept-Language': lang() }
  if (token) headers.Authorization = `Bearer ${token}`
  if (body) headers['Content-Type'] = 'application/json'
  let res
  try {
    res = await fetch(API_URL + path, { method, headers, body: form ?? (body ? JSON.stringify(body) : undefined) })
  } catch { throw new ApiError('Network error', 0) }
  const json = await res.json().catch(() => null)
  if (!res.ok) throw new ApiError(json?.message || res.statusText, res.status, json?.errors || [])
  return full ? json : (json?.data ?? null)
}

let refreshing = null
async function rotate() {
  const t = tokens.get()
  if (!t?.refreshToken) throw new ApiError('Refresh token has already been used or expired', 401)
  refreshing ??= raw('/auth/rotate-token', { method: 'POST', token: t.refreshToken })
    .then((n) => { tokens.set(n); return n })
    .catch((e) => { tokens.clear(); window.dispatchEvent(new Event('saraha:logout')); throw e })
    .finally(() => { refreshing = null })
  return refreshing
}

// Authenticated request: on 401, rotate the refresh token once and retry.
async function authed(path, opts = {}) {
  const t = tokens.get()
  if (!t?.accessToken) throw new ApiError('Authorization header is required', 401)
  try { return await raw(path, { ...opts, token: t.accessToken }) }
  catch (e) {
    if (e.status !== 401) throw e
    const n = await rotate()
    return raw(path, { ...opts, token: n.accessToken })
  }
}

export const imageUrl = (p) => (p ? (/^https?:/.test(p) ? p : API_URL + p) : null)
export const fullName = (u) => (u ? `${u.firstName ?? ''} ${u.lastName ?? ''}`.trim() : '')
const norm = (u) => (u ? { ...u, id: u.id || u._id } : null)

export const api = {
  // ---- auth (real) ----
  signup: (b) => raw('/auth/signup', { method: 'POST', body: b }),
  confirmEmail: ({ email, otp }) => raw('/auth/confirm-email', { method: 'POST', body: { email, otp } }),
  resendOtp: ({ email }) => raw('/auth/resend-otp', { method: 'POST', body: { email } }),
  async login({ email, password }) {
    tokens.set(await raw('/auth/login', { method: 'POST', body: { email, password } }))
    return api.me()
  },
  // everywhere=false -> logoutType 0 (this device only); true -> logoutType 1 (all devices).
  async logout(everywhere = false) {
    try { const t = tokens.get(); if (t?.refreshToken) await raw('/auth/logout', { method: 'POST', token: t.refreshToken, body: { logoutType: everywhere ? 1 : 0 } }) }
    catch { /* ignore: local session is cleared anyway */ }
    tokens.clear()
  },
  // Other devices are logged out; the backend returns fresh tokens for this one.
  async changePassword({ oldPassword, password, confirmPassword }) {
    const n = await authed('/auth/change-password', { method: 'POST', body: { oldPassword, password, confirmPassword } })
    if (n?.accessToken) tokens.set(n)
  },
  // Permanent. Deletes the account and its received messages.
  async deleteAccount(password) {
    await authed('/user', { method: 'DELETE', body: { password } })
    tokens.clear()
  },
  // Google sign-in: the backend must verify the Google id_token (see BACKEND_GOOGLE.md).
  async googleLogin(idToken) {
    tokens.set(await raw('/auth/social-login', { method: 'POST', body: { idToken } }))
    return api.me()
  },
  forgotPassword: ({ email }) => raw('/auth/forgot-password', { method: 'POST', body: { email } }),
  resetPassword: (b) => raw('/auth/reset-password', { method: 'POST', body: b }),

  // ---- user (real) ----
  async me() {
    if (!tokens.get()) return null
    try { return norm(await authed('/user/profile')) }
    catch (e) { if (e.status === 401) { tokens.clear(); return null } throw e }
  },
  async updateProfile(patch) { await authed('/user/profile', { method: 'PATCH', body: patch }); return api.me() },
  async uploadImage(file) { const f = new FormData(); f.append('image', file); await authed('/user/image', { method: 'POST', form: f }); return api.me() },
  async getUser(id) {
    try { return norm(await raw(`/user/user-profile/${encodeURIComponent(id)}`)) }
    catch (e) { if (e.status === 404 || e.status === 400) return null; throw e }
  },

  // ---- messages (real backend: /message) ----
  messages: {
    // filter: all | unread | starred. Returns { items, meta }.
    async list({ page = 1, limit = 10, filter = 'all' } = {}) {
      const q = new URLSearchParams({ page, limit, filter })
      const r = await authed(`/message?${q}`, { full: true })
      return { items: r?.data ?? [], meta: r?.meta ?? {} }
    },
    async count(filter) { return (await api.messages.list({ page: 1, limit: 1, filter })).meta.totalItems ?? 0 },
    // Public. Sends JSON when there are no files, multipart (field "attachments") otherwise.
    send(userId, { content, files = [] }) {
      if (!files.length) return raw(`/message/${encodeURIComponent(userId)}`, { method: 'POST', body: { content } })
      const f = new FormData()
      if (content) f.append('content', content)
      files.forEach((x) => f.append('attachments', x))
      return raw(`/message/${encodeURIComponent(userId)}`, { method: 'POST', form: f })
    },
    patch: (id, body) => authed(`/message/${id}`, { method: 'PATCH', body }),
    remove: (id) => authed(`/message/${id}`, { method: 'DELETE' }),
  },
}

