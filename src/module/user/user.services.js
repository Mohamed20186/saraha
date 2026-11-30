import { User } from "../../database/models/user.model.js";
import { userRepo } from "../../repo/user.repo.js";
import { exceptions } from "../../common/exceptions/index.js";
import { encryptData } from "../../common/security/encryption.js";
import { hashEnum, security } from "../../common/index.js";
import {
  deleteMessagesOfUser,
  removeUploadedFiles,
} from "../message/message.services.js";

// Get user by ID
export const getUserById = async (userId) => {
  const user = await userRepo.findById({id:userId,projection : {password:0}});

  if (!user) {
    throw exceptions.notFound("User not found");
  }

  return user;
};

export const profile = async (userId) => {
  return await getUserById(userId);
};

// Public profile by ID: never expose email or phone.
export const getPublicProfile = async (userId) => {
  const user = await userRepo.findById({
    id: userId,
    projection: { password: 0, email: 0, phone: 0 },
  });

  if (!user) {
    throw exceptions.notFound("User not found");
  }

  return user;
};



export const updateUser = async (userId, data) => {
  const user = await getUserById(userId);

  const allowedFields = ["firstName", "lastName", "image"];

  for (const key of allowedFields) {
    if (data[key] !== undefined) {
      user[key] = data[key];
    }
  }

  if (data.phone !== undefined) {
    user.phone = encryptData({ plainText: data.phone });
  }

  await user.save();

  return user;
};


// Replace the profile image and delete the old file from the disk.
export const updateImage = async (userId, image) => {
  const user = await getUserById(userId);
  const oldImage = user.image;

  user.image = image;
  await user.save();

  if (oldImage && oldImage !== image) {
    await removeUploadedFiles([oldImage]);
  }

  return user;
};

// Permanent: removes the account, the messages it received, and its files.
// The password is required so a stolen session cannot delete the account.
export const deleteAccount = async ({ userId, password }) => {
  const user = await userRepo.findById({ id: userId });

  if (!user) {
    throw exceptions.notFound("User not found");
  }

  const passwordMatches = await security.comparePassword({
    plainText: password,
    hashedPassword: user.password,
    lib: hashEnum.argon,
  });

  if (!passwordMatches) {
    throw exceptions.badRequest("Current password is incorrect");
  }

  await userRepo.deleteById({ id: userId });
  await deleteMessagesOfUser(userId);

  if (user.image) {
    await removeUploadedFiles([user.image]);
  }

  return true;
};
