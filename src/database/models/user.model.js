
import mongoose from "mongoose";
import { gender, ROLE } from "../../common/enums/index.js";

const userSchema = new mongoose.Schema(
  {
    firstName: {
      type: String,
      required: [true, "First name is required"],
      minlength: [3, "First name must be at least 3 characters"],
      maxlength: [50, "First name cannot exceed 50 characters"],
      trim: true,
    },

    lastName: {
      type: String,
      required: [true, "Last name is required"],
      minlength: [3, "Last name must be at least 3 characters"],
      maxlength: [50, "Last name cannot exceed 50 characters"],
      trim: true,
    },

    email: {
      type: String,
      required: [true, "Email is required"],
      unique: true,
      lowercase: true,
      trim: true,
      match: [/^[^\s@]+@[^\s@]+\.[^\s@]+$/, "Invalid email address"],
    },
    role: {
      type: Number,
      required: true,
      enum: Object.values(ROLE),
      default: ROLE.USER
    },

    gender: {
      type: Number,
      required: true,
      enum: Object.values(gender),
      default: gender.Male
    },
    phone: {
      type: String,
    },
    password: {
      type: String,
      required: true
    },
    image: {
      type: String,
    },
    tokenVersion: {
      type: Number,
      default: 0,
    },
    isVerified: {
      type: Boolean,
      default: false,
    },
  },
  {
    timestamps: true,
    strict: true,
    strictQuery: true,

    toJSON: {
      virtuals: true,
      transform: (doc, ret) => {
        delete ret.password;
        return ret;
      },
    },

    toObject: {
      virtuals: true,
    },
  }
);

userSchema.virtual("userName").set(function (value) {
  const parts = String(value).trim().split(/\s+/);
  this.firstName = parts[0];
  this.lastName = parts.slice(1).join(" ");
}).get(function () {
  return `${this.firstName} ${this.lastName}`.trim();
})



export const User = mongoose.model("User", userSchema);
