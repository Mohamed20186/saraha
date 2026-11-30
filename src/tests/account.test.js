import test, { beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs/promises';
import path from 'node:path';
import { randomUUID } from 'node:crypto';

// Run with: npm test (no MongoDB or Redis needed, repositories are stubbed).
Object.assign(process.env, {
  NODE_ENV: 'test', TOKEN_ALGORITHM: 'HS256', ACCESS_EXPIRES_IN: '600',
  REFRESH_EXPIRES_IN: '3600', JWT_ACCESS_ADMIN_SECRET: 'test-admin-access',
  JWT_REFRESH_ADMIN_SECRET: 'test-admin-refresh', JWT_ACCESS_USER_SECRET: 'test-user-access',
  JWT_REFRESH_USER_SECRET: 'test-user-refresh',
  ENC_KEY: Buffer.alloc(32, 7).toString('base64'), ALGORITHM: 'aes-256-gcm',
});
const { createToken } = await import('../common/security/jwt.js');
const { ROLE } = await import('../common/enums/role.enum.js');
const { hashEnum } = await import('../common/index.js');
const security = await import('../common/security/index.js');
const { userRepo } = await import('../repo/user.repo.js');
const { default: messageRepo } = await import('../repo/message.repo.js');
const { User } = await import('../database/models/user.model.js');
const { client } = await import('../database/connections/redis.connection.js');
const { default: app } = await import('../app.js');

const userId = '507f1f77bcf86cd799439011';
const OLD = 'OldPass#123';
const NEW = 'NewPass#456';
const passwordHash = await security.hashPassword({ plainText: OLD, lib: hashEnum.argon });
const uploads = path.resolve(process.cwd(), 'uploads');
let user; let deleted; let messagesDeleted; let saved;

const writeUpload = async (folder, name) => {
  await fs.mkdir(path.join(uploads, folder), { recursive: true });
  await fs.writeFile(path.join(uploads, folder, name), 'x');
  return `/uploads/${folder}/${name}`;
};
const exists = (publicPath) => fs.access(path.resolve(process.cwd(), `.${publicPath}`)).then(() => true, () => false);

beforeEach(() => {
  deleted = false; messagesDeleted = false; saved = 0;
  user = {
    id: userId, _id: userId, role: ROLE.USER, tokenVersion: 0, isVerified: true, password: passwordHash,
    save: async () => { saved += 1; },
  };
  userRepo.findById = async () => user;
  userRepo.deleteById = async () => { deleted = true; return user; };
  User.updateOne = async (filter, update) => {
    assert.equal(filter.password, user.password);
    user.tokenVersion += update.$inc.tokenVersion;
    user.password = update.$set.password;
    return { modifiedCount: 1 };
  };
  client.exists = async () => 0;
  client.set = async () => 'OK';
});

const access = (tokenVersion = 0) => createToken({
  role: ROLE.USER, payload: { tokenVersion }, accessOptions: { subject: userId }, refreshOptions: { subject: userId },
}).accessToken;

async function call(method, route, token, body) {
  const server = app.listen(0, '127.0.0.1');
  await new Promise(resolve => server.once('listening', resolve));
  try {
    const res = await fetch(`http://127.0.0.1:${server.address().port}${route}`, {
      method, headers: { authorization: `Bearer ${token}`, 'content-type': 'application/json', 'accept-language': 'en' },
      body: JSON.stringify(body),
    });
    return { status: res.status, body: await res.json() };
  } finally { await new Promise(resolve => server.close(resolve)); }
}

test('change password: success returns fresh tokens, old tokens stop working, login password changes', async () => {
  const token = access();
  const res = await call('POST', '/auth/change-password', token, { oldPassword: OLD, password: NEW, confirmPassword: NEW });
  assert.equal(res.status, 200);
  assert.equal(res.body.message, 'Password changed successfully');
  assert.ok(res.body.data.accessToken && res.body.data.refreshToken);
  assert.equal(user.tokenVersion, 1);
  assert.equal(await security.comparePassword({ plainText: NEW, hashedPassword: user.password, lib: hashEnum.argon }), true);
  assert.equal((await call('POST', '/auth/change-password', token, { oldPassword: NEW, password: 'Another#789', confirmPassword: 'Another#789' })).status, 401);
  const next = await call('POST', '/auth/change-password', res.body.data.accessToken, { oldPassword: NEW, password: 'Another#789', confirmPassword: 'Another#789' });
  assert.equal(next.status, 200);
});

test('change password: wrong current password is 400 (not 401) and nothing changes', async () => {
  const res = await call('POST', '/auth/change-password', access(), { oldPassword: 'Wrong#Pass1', password: NEW, confirmPassword: NEW });
  assert.equal(res.status, 400);
  assert.equal(res.body.message, 'Current password is incorrect');
  assert.equal(user.tokenVersion, 0);
});

test('change password: same password, weak password, mismatch, no token are rejected', async () => {
  assert.equal((await call('POST', '/auth/change-password', access(), { oldPassword: OLD, password: OLD, confirmPassword: OLD })).status, 400);
  assert.equal((await call('POST', '/auth/change-password', access(), { oldPassword: OLD, password: 'weak', confirmPassword: 'weak' })).status, 400);
  assert.equal((await call('POST', '/auth/change-password', access(), { oldPassword: OLD, password: NEW, confirmPassword: 'Different#1' })).status, 400);
  assert.equal((await call('POST', '/auth/change-password', 'bad.token', { oldPassword: OLD, password: NEW, confirmPassword: NEW })).status, 401);
  assert.equal(user.tokenVersion, 0);
});

test('delete account: wrong password keeps everything', async () => {
  const res = await call('DELETE', '/user', access(), { password: 'Wrong#Pass1' });
  assert.equal(res.status, 400);
  assert.equal(deleted, false);
});

test('delete account: removes user, received messages and all their files', async () => {
  const image = await writeUpload('users', `${randomUUID()}.jpg`);
  const att1 = await writeUpload('messages', `${randomUUID()}.png`);
  const att2 = await writeUpload('messages', `${randomUUID()}.pdf`);
  user.image = image;
  messageRepo.find = async ({ filter }) => { assert.equal(filter.receiverId, userId); return [{ attachments: [att1] }, { attachments: [att2] }, {}]; };
  messageRepo.deleteMany = async ({ filter }) => { assert.equal(filter.receiverId, userId); messagesDeleted = true; };
  const res = await call('DELETE', '/user', access(), { password: OLD });
  assert.equal(res.status, 200);
  assert.equal(res.body.message, 'Account deleted successfully');
  assert.equal(deleted, true); assert.equal(messagesDeleted, true);
  for (const p of [image, att1, att2]) assert.equal(await exists(p), false);
});

test('delete account: requires login and a password', async () => {
  assert.equal((await call('DELETE', '/user', 'bad.token', { password: OLD })).status, 401);
  assert.equal((await call('DELETE', '/user', access(), {})).status, 400);
  assert.equal(deleted, false);
});

test('updateImage removes the old file, keeps the new one, ignores paths outside /uploads', async () => {
  const { updateImage } = await import('../module/user/user.services.js');
  const oldFile = await writeUpload('users', `${randomUUID()}.jpg`);
  const newFile = await writeUpload('users', `${randomUUID()}.jpg`);
  user.image = oldFile;
  await updateImage(userId, newFile);
  assert.equal(user.image, newFile); assert.equal(saved, 1);
  assert.equal(await exists(oldFile), false); assert.equal(await exists(newFile), true);
  user.image = '/uploads/../package.json';
  await updateImage(userId, newFile);
  assert.equal(await fs.access(path.resolve(process.cwd(), 'package.json')).then(() => true, () => false), true);
  user.image = undefined;
  await updateImage(userId, newFile);
  await fs.unlink(path.resolve(process.cwd(), `.${newFile}`));
});
