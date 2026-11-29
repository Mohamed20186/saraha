import { Router } from "express";
import { response } from "../../common/index.js";
import { authenticate } from "../../common/middleware/authentication.middleware.js";
import { validation } from "../../common/middleware/validation.middleware.js";
import {
  fileTypes,
  multerMiddleware,
  processFile,
} from "../../common/middleware/multer.middleware.js";
import { TokenType } from "../../common/enums/tokenType.enum.js";
import * as ms from "./message.services.js";
import {
  createMessageSchema,
  deleteMessageSchema,
  listMessagesSchema,
  MAX_ATTACHMENTS,
  updateMessageSchema,
} from "./message.validation.js";

const attachmentTypes = [...fileTypes.images, ...fileTypes.pdf];

// Validation runs after the upload, so a rejected request would otherwise
// leave its files on disk.
const validateCreateMessage = (req, res, next) => {
  validation(createMessageSchema)(req, res, async (error) => {
    if (!error) {
      return next();
    }

    await ms.discardUploads(req.files);
    next(error);
  });
};

export const messageController = Router();

// Public: anyone with the link can send an anonymous message. The body never
// carries senderId, so a message cannot be attributed to someone else.
messageController.post(
  "/:userId",
  multerMiddleware({
    storageFolder: "messages",
    types: attachmentTypes,
  }).array("attachments", MAX_ATTACHMENTS),
  processFile({ types: attachmentTypes, required: false }),
  validateCreateMessage,
  async (req, res, next) => {
    try {
      const message = await ms.createMessage({
        receiverId: req.validate.params.userId,
        content: req.validate.body.content,
        attachments: (req.files ?? []).map(
          (file) => `/uploads/messages/${file.filename}`,
        ),
      });

      response({
        res,
        statusCode: 201,
        data: message,
        message: req.t("message.create.success"),
      });
    } catch (error) {
      next(error);
    }
  },
);

messageController.get(
  "/",
  authenticate({ tokenType: TokenType.accessTokenType }),
  validation(listMessagesSchema),
  async (req, res, next) => {
    try {
      const { messages, pagination } = await ms.listMessages({
        userId: req.auth.sub,
        page: req.validate.query.page,
        limit: req.validate.query.limit,
        filter: req.validate.query.filter,
      });

      response({
        res,
        data: messages,
        meta: pagination,
        message: req.t("message.list.success"),
      });
    } catch (error) {
      next(error);
    }
  },
);

messageController.patch(
  "/:messageId",
  authenticate({ tokenType: TokenType.accessTokenType }),
  validation(updateMessageSchema),
  async (req, res, next) => {
    try {
      const message = await ms.updateMessage({
        userId: req.auth.sub,
        messageId: req.validate.params.messageId,
        data: req.validate.body,
      });

      response({
        res,
        data: message,
        message: req.t("message.update.success"),
      });
    } catch (error) {
      next(error);
    }
  },
);

messageController.delete(
  "/:messageId",
  authenticate({ tokenType: TokenType.accessTokenType }),
  validation(deleteMessageSchema),
  async (req, res, next) => {
    try {
      const message = await ms.deleteMessage({
        userId: req.auth.sub,
        messageId: req.validate.params.messageId,
      });

      response({
        res,
        data: message,
        message: req.t("message.delete.success"),
      });
    } catch (error) {
      next(error);
    }
  },
);
