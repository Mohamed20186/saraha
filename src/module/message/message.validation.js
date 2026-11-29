import mongoose from "mongoose";
import { z } from "zod";
import gf from "../../common/utils/generalFildes.js";

export const MAX_ATTACHMENTS = 3;
export const MAX_CONTENT_LENGTH = 5000;
export const MESSAGE_FILTERS = ["all", "unread", "starred"];

const objectId = (t) =>
  z
    .string({
      error: (issue) =>
        issue.input === undefined
          ? t("validation.required")
          : t("validation.string"),
    })
    .refine((value) => mongoose.isObjectIdOrHexString(value), {
      error: t("validation.invalidObjectId"),
    });

export const createMessageSchema = (t) => {
  const fields = gf(t);

  return z
    .object({
      params: z.strictObject({
        userId: objectId(t),
      }),

      body: z.strictObject({
        content: z
          .string({
            error: (issue) =>
              issue.input === undefined
                ? t("validation.required")
                : t("validation.string"),
          })
          .trim()
          .min(1, { error: t("validation.messageContentMin") })
          .max(MAX_CONTENT_LENGTH, {
            error: t("validation.messageContentMax", {
              max: MAX_CONTENT_LENGTH,
            }),
          })
          .optional(),
      }),

      files: z
        .array(fields.file(t))
        .max(MAX_ATTACHMENTS, {
          error: t("validation.attachmentsMax", { max: MAX_ATTACHMENTS }),
        })
        .optional(),
    })
    .superRefine((data, ctx) => {
      // A missing content field is only allowed when a file was uploaded.
      // An empty or whitespace-only content field fails its own length check.
      const contentProvided = data.body.content !== undefined;
      const hasAttachments = (data.files?.length ?? 0) > 0;

      if (!contentProvided && !hasAttachments) {
        ctx.addIssue({
          code: "custom",
          message: t("validation.messageEmpty"),
          path: ["body", "content"],
        });
      }
    });
};

export const listMessagesSchema = (t) =>
  z.object({
    query: z.strictObject({
      page: z.coerce
        .number({ error: t("validation.invalidPage") })
        .int({ error: t("validation.invalidPage") })
        .min(1, { error: t("validation.invalidPage") })
        .optional(),

      limit: z.coerce
        .number({ error: t("validation.invalidLimit") })
        .int({ error: t("validation.invalidLimit") })
        .min(1, { error: t("validation.invalidLimit") })
        .max(100, { error: t("validation.invalidLimit") })
        .optional(),

      filter: z
        .enum(MESSAGE_FILTERS, { error: t("validation.invalidMessageFilter") })
        .optional(),
    }),
  });

export const updateMessageSchema = (t) =>
  z.object({
    params: z.strictObject({
      messageId: objectId(t),
    }),

    body: z
      .strictObject({
        isRead: z
          .boolean({ error: t("validation.invalidBoolean") })
          .optional(),

        isStarred: z
          .boolean({ error: t("validation.invalidBoolean") })
          .optional(),
      })
      .refine((data) => Object.keys(data).length > 0, {
        error: t("validation.emptyUpdate"),
      }),
  });

export const deleteMessageSchema = (t) =>
  z.object({
    params: z.strictObject({
      messageId: objectId(t),
    }),
  });
