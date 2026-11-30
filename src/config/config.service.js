import dotenv from "dotenv";
import { resolve } from "path";

const envFilePath = resolve(process.cwd(), `.env.${process.env.NODE_ENV}`)

dotenv.config({
    path: envFilePath
})


const limitFromEnv = (name, fallback) => {
    const n = Number(process.env[name]);
    return Number.isInteger(n) && n > 0 ? n : fallback;
};

export default {
    port: Number(process.env.PORT || 3000),
    db_url: process.env.DB_URL,
    bcryptSaltRounds: Number(process.env.BCRYPT_SALT_ROUNDS || 10),
    ENC_KEY: process.env.ENC_KEY,
    ALGORITHM: process.env.ALGORITHM,
    JWT_ACCESS_ADMIN_SECRET: process.env.JWT_ACCESS_ADMIN_SECRET,
    JWT_REFRESH_ADMIN_SECRET: process.env.JWT_REFRESH_ADMIN_SECRET,
    JWT_ACCESS_USER_SECRET: process.env.JWT_ACCESS_USER_SECRET,
    JWT_REFRESH_USER_SECRET: process.env.JWT_REFRESH_USER_SECRET,
    TOKEN_ALGORITHM: process.env.TOKEN_ALGORITHM,
    ACCESS_EXPIRES_IN: Number(process.env.ACCESS_EXPIRES_IN),
    REFRESH_EXPIRES_IN: Number(process.env.REFRESH_EXPIRES_IN),
    REDIS_URI : process.env.REDIS_URI,
    EMAIL_PASS : process.env.EMAIL_PASS,
    EMAIL_USER : process.env.EMAIL_USER,
    RATE_LIMIT_GENERAL: limitFromEnv("RATE_LIMIT_GENERAL", 100),
    RATE_LIMIT_AUTH: limitFromEnv("RATE_LIMIT_AUTH", 10),
    RATE_LIMIT_MESSAGE: limitFromEnv("RATE_LIMIT_MESSAGE", 10),
    RATE_LIMIT_DELETE_ACCOUNT: limitFromEnv("RATE_LIMIT_DELETE_ACCOUNT", 10),
    ORIGIN : (process.env.ORIGIN || "").split(",").map((o) => o.trim()).filter(Boolean)

}

