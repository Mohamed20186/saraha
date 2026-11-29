import fs from "node:fs/promises";
import path from "node:path";
import { exceptions } from "../../common/exceptions/index.js";
import messageRepo from "../../repo/message.repo.js";
import { userRepo } from "../../repo/user.repo.js";

const UPLOADS_ROOT = path.resolve(process.cwd(), "uploads");

// Turns a stored attachment path such as /uploads/messages/<file>.png into an
// absolute path, but only inside uploads/. Anything else is ignored so a
// hand-edited database row can never make the API delete an arbitrary file.
const resolveUploadPath = (attachment) => {
  if (typeof attachment !== "string" || !attachment.startsWith("/uploads/")) {
    return null;
  }

  const absolutePath = path.resolve(process.cwd(), `.${attachment}`);

  if (!absolutePath.startsWith(`${UPLOADS_ROOT}${path.sep}`)) {
    return null;
  }

  return absolutePath;
};

const removeFiles = async (absolutePaths) => {
  await Promise.all(
    absolutePaths.filter(Boolean).map((filePath) => fs.unlink(filePath).catch(() => {}))
  );
};

// Called when validation rejects an upload, so rejected requests do not leave
// files behind on disk.
export const discardUploads = async (files = []) => {
  await removeFiles((files ?? []).map((file) => file?.path));
};

const toMessageView = (message) => ({
  id: String(message._id),
  content: message.content ?? "",
  attachments: message.attachments ?? [],
  isRead: Boolean(message.isRead),
  isStarred: Boolean(message.isStarred),
  createdAt: message.createdAt,
});

export const createMessage = async ({ receiverId, content, attachments = [] }) => {
  const receiver = await userRepo.findById({
    id: receiverId,
    projection: { _id: 1 },
  });

  if (!receiver) {
    throw exceptions.notFound("This profile does not exist");
  }

  const data = { receiverId, attachments };

  // The model requires content unless there is at least one attachment.
  if (content) {
    data.content = content;
  }

  const message = await messageRepo.create({ data });

  return {
    id: String(message._id),
    createdAt: message.createdAt,
  };
};

export const listMessages = async ({ userId, page, limit, filter = "all" }) => {
  const filters = { receiverId: userId };

  if (filter === "unread") {
    filters.isRead = false;
  }

  if (filter === "starred") {
    filters.isStarred = true;
  }

  const { data, pagination } = await messageRepo.paginate({
    filter: filters,
    // Anonymous messages never expose who sent them.
    projection: { receiverId: 0, senderId: 0 },
    options: {
      page,
      limit,
      sort: { createdAt: -1 },
      lean: true,
    },
  });

  return {
    messages: data.map(toMessageView),
    pagination,
  };
};

export const updateMessage = async ({ userId, messageId, data }) => {
  const message = await messageRepo.updateOne({
    // receiverId in the filter keeps the ownership check atomic: another
    // user's message can never be updated, even with a valid id.
    filter: { _id: messageId, receiverId: userId },
    data,
    options: { projection: { receiverId: 0, senderId: 0 } },
  });

  if (!message) {
    throw exceptions.notFound("Message not found");
  }

  return toMessageView(message);
};

export const deleteMessage = async ({ userId, messageId }) => {
  const message = await messageRepo.findOne({
    filter: { _id: messageId, receiverId: userId },
    projection: { attachments: 1 },
  });

  if (!message) {
    throw exceptions.notFound("Message not found");
  }

  await messageRepo.deleteOne({
    filter: { _id: messageId, receiverId: userId },
  });

  await removeFiles((message.attachments ?? []).map(resolveUploadPath));

  return { id: messageId };
};
