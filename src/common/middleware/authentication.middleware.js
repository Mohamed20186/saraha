
import { verifyToken } from "../security/index.js";
import { AUTH_ENUM } from "../enums/auth.enum.js";
import { userRepo } from "../../repo/user.repo.js";
import { isTokenRevoked } from "../security/token-revocation.js";

export const authenticate = ({ tokenType, allowedSchemes = [AUTH_ENUM.BEARER] }) => {
  return async (req, res, next) => {
    try {
      const authorization = req.headers.authorization;

      if (!authorization) {
        return res.status(401).json({
          success: false,
          message: "Authorization header is required",
        });
      }

      // Extract scheme and credentials
      const [scheme, ...credentialsParts] = authorization
        .trim()
        .split(/\s+/);

      const credentials = credentialsParts.join(" ");

      if (!credentials) {
        return res.status(401).json({
          success: false,
          message: "Authorization credentials are required",
        });
      }

      if (!allowedSchemes.includes(scheme.toLowerCase())) {
        return res.status(401).json({
          success: false,
          message: "Unsupported authorization scheme",
        });
      }

      let user;

      switch (scheme.toLowerCase()) {
        case AUTH_ENUM.BEARER: {
          const decoded = verifyToken({
            token: credentials,
            tokenType,
          });

          if (!decoded?.sub || !decoded?.jti || !decoded?.exp) {
            return res.status(401).json({
              success: false,
              message: "Invalid token payload",
            });
          }

          const revoked = await isTokenRevoked({
            jti: decoded.jti,
          });

          if (revoked) {
            return res.status(401).json({
              success: false,
              message: "Token has been revoked",
            });
          }

          user = await userRepo.findById({
            id: decoded.sub,
            projection: { password: 0 },
          });

          if (!user) {
            return res.status(401).json({
              success: false,
              message: "User not found",
            });
          }

          if (
            Number(user.tokenVersion ?? 0) !==
            Number(decoded.tokenVersion ?? 0)
          ) {
            return res.status(401).json({
              success: false,
              message: "Session expired. Please login again.",
            });
          }

          req.auth = decoded;
          req.token = credentials;

          break;
        }

        default:
          return res.status(401).json({
            success: false,
            message: "Unsupported authorization scheme",
          });
      }

      if (!user.isVerified) {
        return res.status(403).json({
          success: false,
          message: "Email is not verified. Please verify your account.",
        });
      }

      req.user = user;

      return next();

    } catch (error) {
      console.error("AUTH ERROR:", error.name, error.message);

      return res.status(401).json({
        success: false,
        message: "Invalid or expired credentials",
      });
    }
  };
};
