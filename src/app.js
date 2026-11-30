
import express from "express";
import { errorHandler } from "./common/index.js";
import { authController } from "./module/auth/auth.controller.js";
import { userController } from "./module/user/user.controller.js";
import i18nMiddleware from "./config/i18n.config.js";
import { messageController } from "./module/index.js";
import cors from "cors";
import config from "./config/config.service.js";
import helmet from "helmet";
import rateLimit from "express-rate-limit";
const app = express();
const Origins = config.ORIGIN;
app.set("trust proxy", 1);
app.use(express.json());
app.use(helmet());
app.use(cors({
  origin: function (origin, cb) {
    // no Origin header (Postman, curl, same-origin): allow
    if (!origin || Origins.includes(origin)) return cb(null, true);
    cb(null, false);
  },
}));

// uploaded images: allow other origins (the frontend) to display them,
// and keep them out of the rate limit
app.use(
  "/uploads",
  (req, res, next) => {
    res.setHeader("Cross-Origin-Resource-Policy", "cross-origin");
    next();
  },
  express.static("uploads"),
);

const limiterOptions = {
  windowMs: 15 * 60 * 1000,
  standardHeaders: "draft-8",
  legacyHeaders: false,
};
const generalLimiter = rateLimit({ ...limiterOptions, limit: config.RATE_LIMIT_GENERAL });
const authLimiter = rateLimit({ ...limiterOptions, limit: config.RATE_LIMIT_AUTH });
const messageLimiter = rateLimit({ ...limiterOptions, limit: config.RATE_LIMIT_MESSAGE });
const deleteAccountLimiter = rateLimit({ ...limiterOptions, limit: config.RATE_LIMIT_DELETE_ACCOUNT });

app.use(generalLimiter);
app.use(i18nMiddleware);

app.use("/auth", authLimiter);
app.post("/message/:userId", messageLimiter);
app.delete("/user", deleteAccountLimiter);

app.use("/auth",authController)
app.use("/user",userController)
app.use("/message", messageController)
app.get("/", (req, res) => {
  res.status(200).json({
    success: true,
    message: "Welcome to Saraha API",
  });
});

app.use(errorHandler);

export default app;
