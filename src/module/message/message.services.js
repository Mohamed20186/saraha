import fs from "node:fs/promises";
import path from "node:path";
import { exceptions } from "../../common/exceptions/index.js";
import messageRepo from "../../repo/message.repo.js";
import { userRepo } from "../../repo/user.repo.js";

const UPLOADS_ROOT = path.resolve(process.cwd(), "uploads");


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


export const discardUploads = async (files = []) => {
  await removeFiles((files ?? []).map((file) => file?.path));
};

// Delete files by their public path (for example /uploads/users/x.jpg).
// Paths outside /uploads are ignored.
export const removeUploadedFiles = async (publicPaths = []) => {
  await removeFiles((publicPaths ?? []).map(resolveUploadPath));
};

// Used when an account is deleted: remove every message the user received,
// together with the attachment files.
export const deleteMessagesOfUser = async (userId) => {
  const messages = await messageRepo.find({
    filter: { receiverId: userId },
    projection: { attachments: 1 },
    options: { lean: true },
  });

  await messageRepo.deleteMany({ filter: { receiverId: userId } });

  await removeUploadedFiles(messages.flatMap((message) => message.attachments ?? []));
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
