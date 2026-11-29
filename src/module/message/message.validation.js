import z, { file } from "zod";
import { generalFields } from "../../common/utils/generalFildes.js";

export const createMessageSchema = (lang) =>
  z.object({
    body:z.strictObject({
        receveirId: z
      .string()
      .length(24)
      .refine((userId) => mongoose.isObjectIdOrHexString(userId), {
        error: "Invalid ObjectId",
      }),
    senderId : z
      .string()
      .length(24)
      .optional()
      .refine((userId) => mongoose.isObjectIdOrHexString(userId), {
        error: "Invalid ObjectId",
      }),
    content : z.string().min(5).max(5000),
    }),
    
    files:z.strictObject({
         attachment : z.array(generalFields.file(lang)),
    })
    
    }



);
