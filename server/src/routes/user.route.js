import express from 'express';
import authMiddleware from '../middleware/auth.middleware.js';
import { adminMiddleware } from '../middleware/admin.middleware.js';
import { approveUser, deleteUser, getAllUsers,updateProfile,changePassword} from '../controllers/user.controllers.js';

const router = express.Router();

router.patch('/approve/:id',authMiddleware, adminMiddleware, approveUser)
router.get("/users",authMiddleware,adminMiddleware, getAllUsers)
router.delete("/user/:id", authMiddleware, adminMiddleware, deleteUser)
router.patch('/me', authMiddleware, updateProfile);
router.patch('/me/password', authMiddleware, changePassword);

export default router