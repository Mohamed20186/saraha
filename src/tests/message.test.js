import test, { beforeEach } from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs/promises";
import path from "node:path";
import { randomUUID } from "node:crypto";

// Run with: node --experimental-test-module-mocks --test src/tests/message.test.js
// The repositories are stubbed on the imported objects, so no MongoDB is needed.

Object.assign(process.env, {
  NODE_ENV: "test",
  TOKEN_ALGORITHM: "HS256",
  ACCESS_EXPIRES_IN: "600",
  REFRESH_EXPIRES_IN: "3600",
  JWT_ACCESS_ADMIN_SECRET: "test-admin-access",
  JWT_REFRESH_ADMIN_SECRET: "test-admin-refresh",
  JWT_ACCESS_USER_SECRET: "test-user-access",
  JWT_REFRESH_USER_SECRET: "test-user-refresh",
  ENC_KEY: Buffer.alloc(32, 7).toString("base64"),
  ALGORITHM: "aes-256-gcm",
});

const { createMessage, listMessages, updateMessage, deleteMessage, discardUploads } =
  await import("../module/message/message.services.js");
const { default: messageRepo } = await import("../repo/message.repo.js");
const { userRepo } = await import("../repo/user.repo.js");

const receiverId = "507f1f77bcf86cd799439011";
const messageId = "507f1f77bcf86cd799439022";
const calls = {};

const resetCalls = () => {
  for (const key of Object.keys(calls)) delete calls[key];
};

beforeEach(() => {
  resetCalls();
  userRepo.findById = async (args) => {
    calls.findById = args;
    return { _id: receiverId };
  };
  messageRepo.create = async (args) => {
    calls.create = args;
    return { _id: messageId, createdAt: new Date("2026-11-29T21:00:00.000Z") };
  };
  messageRepo.paginate = async (args) => {
    calls.paginate = args;
    return {
      data: [
        {
          _id: messageId,
          content: "hi",
          attachments: [],
          isRead: false,
          isStarred: true,
          createdAt: new Date("2026-11-29T21:00:00.000Z"),
        },
      ],
      pagination: { totalItems: 1, totalPages: 1, currentPage: 1, limit: 10 },
    };
  };
  messageRepo.updateOne = async (args) => {
    calls.updateOne = args;
    return {
      _id: messageId,
      content: "hi",
      attachments: [],
      isRead: true,
      isStarred: false,
      createdAt: new Date("2026-11-29T21:00:00.000Z"),
    };
  };
  messageRepo.findOne = async (args) => {
    calls.findOne = args;
    return { _id: messageId, attachments: [] };
  };
  messageRepo.deleteOne = async (args) => {
    calls.deleteOne = args;
    return { deletedCount: 1 };
  };
});

test("createMessage rejects an unknown receiver without writing", async () => {
  userRepo.findById = async () => null;

  await assert.rejects(
    () => createMessage({ receiverId, content: "hello" }),
    (error) => error.statusCode === 404,
  );

  assert.equal(calls.create, undefined);
});

test("createMessage stores text, or an attachment with no content field", async () => {
  const created = await createMessage({ receiverId, content: "hello" });

  assert.deepEqual(calls.findById.projection, { _id: 1 });
  assert.equal(calls.create.data.content, "hello");
  assert.equal(calls.create.data.receiverId, receiverId);
  assert.equal(created.id, messageId);

  await createMessage({
    receiverId,
    attachments: ["/uploads/messages/file.png"],
  });

  assert.equal("content" in calls.create.data, false);
  assert.deepEqual(calls.create.data.attachments, [
    "/uploads/messages/file.png",
  ]);
});

test("createMessage never lets the sender set senderId", async () => {
  await createMessage({ receiverId, content: "hello", senderId: "attacker" });

  assert.equal("senderId" in calls.create.data, false);
});

test("listMessages filters by receiver and hides senderId", async () => {
  const { messages, pagination } = await listMessages({
    userId: receiverId,
    page: 2,
    limit: 5,
    filter: "starred",
  });

  assert.deepEqual(calls.paginate.filter, { receiverId, isStarred: true });
  assert.deepEqual(calls.paginate.projection, { receiverId: 0, senderId: 0 });
  assert.deepEqual(calls.paginate.options.sort, { createdAt: -1 });
  assert.equal(calls.paginate.options.lean, true);
  assert.equal(calls.paginate.options.page, 2);
  assert.equal(calls.paginate.options.limit, 5);

  assert.equal(messages.length, 1);
  assert.equal(messages[0].id, messageId);
  assert.equal(messages[0].isStarred, true);
  assert.equal(messages[0].senderId, undefined);
  assert.equal(pagination.totalItems, 1);
});

test("listMessages maps the unread filter to isRead false", async () => {
  await listMessages({ userId: receiverId, filter: "unread" });

  assert.deepEqual(calls.paginate.filter, { receiverId, isRead: false });
});

test("updateMessage keeps the owner in the filter and returns the new state", async () => {
  const message = await updateMessage({
    userId: receiverId,
    messageId,
    data: { isRead: true },
  });

  assert.deepEqual(calls.updateOne.filter, {
    _id: messageId,
    receiverId,
  });
  assert.deepEqual(calls.updateOne.data, { isRead: true });
  assert.equal(message.isRead, true);
  assert.equal(message.isStarred, false);
});

test("updateMessage refuses a message owned by someone else", async () => {
  messageRepo.updateOne = async () => null;

  await assert.rejects(
    () => updateMessage({ userId: receiverId, messageId, data: { isRead: true } }),
    (error) => error.statusCode === 404,
  );
});

test("deleteMessage removes the message and its uploaded files only", async () => {
  const folder = path.resolve(process.cwd(), "uploads/messages");
  await fs.mkdir(folder, { recursive: true });

  const filename = `${randomUUID()}.png`;
  const filePath = path.join(folder, filename);
  const outsidePath = path.resolve(process.cwd(), "uploads-outside.txt");

  await fs.writeFile(filePath, "image");
  await fs.writeFile(outsidePath, "keep me");

  messageRepo.findOne = async (args) => {
    calls.findOne = args;
    return {
      _id: messageId,
      attachments: [
        `/uploads/messages/${filename}`,
        "/uploads/../uploads-outside.txt",
      ],
    };
  };

  await deleteMessage({ userId: receiverId, messageId });

  assert.deepEqual(calls.findOne.filter, { _id: messageId, receiverId });
  assert.deepEqual(calls.deleteOne.filter, { _id: messageId, receiverId });

  await assert.rejects(() => fs.stat(filePath), { code: "ENOENT" });
  await fs.stat(outsidePath);

  await fs.unlink(outsidePath).catch(() => {});
});

test("deleteMessage refuses a message owned by someone else", async () => {
  messageRepo.findOne = async () => null;

  await assert.rejects(
    () => deleteMessage({ userId: receiverId, messageId }),
    (error) => error.statusCode === 404,
  );

  assert.equal(calls.deleteOne, undefined);
});

test("discardUploads removes files rejected by validation", async () => {
  const folder = path.resolve(process.cwd(), "uploads/messages");
  await fs.mkdir(folder, { recursive: true });

  const filePath = path.join(folder, `${randomUUID()}.png`);
  await fs.writeFile(filePath, "image");

  await discardUploads([{ path: filePath }, undefined]);

  await assert.rejects(() => fs.stat(filePath), { code: "ENOENT" });
});
