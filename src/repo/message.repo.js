import { messageModel } from "../database/models/message.model.js";
import createRepository from "./basic.repo.js";

const messageRepo = createRepository(messageModel);

export default messageRepo;
