"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.deleteTask = exports.toggleTaskStatus = exports.updateTask = exports.getTaskById = exports.getTasks = exports.createTask = void 0;
const prisma_1 = __importDefault(require("../prisma"));
const createTask = async (req, res) => {
    try {
        const { title, description } = req.body;
        const userId = req.user?.userId;
        if (!title || !userId) {
            res.status(400).json({ message: 'Title is required' });
            return;
        }
        const task = await prisma_1.default.task.create({
            data: {
                title,
                description,
                userId,
            },
        });
        res.status(201).json(task);
    }
    catch (error) {
        res.status(500).json({ message: 'Internal server error', error });
    }
};
exports.createTask = createTask;
const getTasks = async (req, res) => {
    try {
        const userId = req.user?.userId;
        const { page = '1', limit = '10', isCompleted, search } = req.query;
        if (!userId) {
            res.status(401).json({ message: 'Unauthorized' });
            return;
        }
        const skip = (Number(page) - 1) * Number(limit);
        const take = Number(limit);
        const whereClause = { userId };
        if (isCompleted !== undefined) {
            whereClause.isCompleted = isCompleted === 'true';
        }
        if (search) {
            whereClause.title = {
                contains: search,
            };
        }
        const [tasks, total] = await Promise.all([
            prisma_1.default.task.findMany({
                where: whereClause,
                skip,
                take,
                orderBy: { createdAt: 'desc' },
            }),
            prisma_1.default.task.count({ where: whereClause }),
        ]);
        res.json({
            data: tasks,
            meta: {
                total,
                page: Number(page),
                limit: Number(limit),
                totalPages: Math.ceil(total / Number(limit)),
            },
        });
    }
    catch (error) {
        res.status(500).json({ message: 'Internal server error', error });
    }
};
exports.getTasks = getTasks;
const getTaskById = async (req, res) => {
    try {
        const id = req.params.id;
        const userId = req.user?.userId;
        if (!userId) {
            res.status(401).json({ message: 'Unauthorized' });
            return;
        }
        const task = await prisma_1.default.task.findFirst({
            where: { id, userId },
        });
        if (!task) {
            res.status(404).json({ message: 'Task not found' });
            return;
        }
        res.json(task);
    }
    catch (error) {
        res.status(500).json({ message: 'Internal server error', error });
    }
};
exports.getTaskById = getTaskById;
const updateTask = async (req, res) => {
    try {
        const id = req.params.id;
        const userId = req.user?.userId;
        const { title, description, isCompleted } = req.body;
        if (!userId) {
            res.status(401).json({ message: 'Unauthorized' });
            return;
        }
        const task = await prisma_1.default.task.findFirst({
            where: { id, userId },
        });
        if (!task) {
            res.status(404).json({ message: 'Task not found' });
            return;
        }
        const updatedTask = await prisma_1.default.task.update({
            where: { id },
            data: {
                title: title !== undefined ? title : task.title,
                description: description !== undefined ? description : task.description,
                isCompleted: isCompleted !== undefined ? isCompleted : task.isCompleted,
            },
        });
        res.json(updatedTask);
    }
    catch (error) {
        res.status(500).json({ message: 'Internal server error', error });
    }
};
exports.updateTask = updateTask;
const toggleTaskStatus = async (req, res) => {
    try {
        const id = req.params.id;
        const userId = req.user?.userId;
        if (!userId) {
            res.status(401).json({ message: 'Unauthorized' });
            return;
        }
        const task = await prisma_1.default.task.findFirst({
            where: { id, userId },
        });
        if (!task) {
            res.status(404).json({ message: 'Task not found' });
            return;
        }
        const updatedTask = await prisma_1.default.task.update({
            where: { id },
            data: {
                isCompleted: !task.isCompleted,
            },
        });
        res.json(updatedTask);
    }
    catch (error) {
        res.status(500).json({ message: 'Internal server error', error });
    }
};
exports.toggleTaskStatus = toggleTaskStatus;
const deleteTask = async (req, res) => {
    try {
        const id = req.params.id;
        const userId = req.user?.userId;
        if (!userId) {
            res.status(401).json({ message: 'Unauthorized' });
            return;
        }
        const task = await prisma_1.default.task.findFirst({
            where: { id, userId },
        });
        if (!task) {
            res.status(404).json({ message: 'Task not found' });
            return;
        }
        await prisma_1.default.task.delete({
            where: { id },
        });
        res.json({ message: 'Task deleted successfully' });
    }
    catch (error) {
        res.status(500).json({ message: 'Internal server error', error });
    }
};
exports.deleteTask = deleteTask;
