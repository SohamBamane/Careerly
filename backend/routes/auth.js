// routes/auth.js
const express = require('express');
const router = express.Router();
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const Joi = require('joi');

const User = require('../models/user');
const Roadmap = require('../models/roadmap');
const { authenticate } = require('../middleware/auth');

const registerSchema = Joi.object({
    name: Joi.string().required(),
    email: Joi.string().email().required(),
    password: Joi.string().min(6).required()
});

const loginSchema = Joi.object({
    email: Joi.string().email().required(),
    password: Joi.string().required()
});

// Register
router.post('/register', async (req, res) => {
    try {
        const { error, value } = registerSchema.validate(req.body);
        if (error) return res.status(400).json({ error: error.message });

        const existing = await User.findOne({ email: value.email });
        if (existing) return res.status(400).json({ error: 'Email already registered' });

        const hash = await bcrypt.hash(value.password, 10);
        const user = new User({ name: value.name, email: value.email, passwordHash: hash });
        await user.save();

        const token = jwt.sign({ id: user._id }, process.env.JWT_SECRET || 'secret', { expiresIn: '30d' });
        res.json({ token, user: { id: user._id, name: user.name, email: user.email } });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// Login
router.post('/login', async (req, res) => {
    try {
        const { error, value } = loginSchema.validate(req.body);
        if (error) return res.status(400).json({ error: error.message });

        const user = await User.findOne({ email: value.email });
        if (!user) {
            return res.status(400).json({ error: 'Invalid credentials' });
        }

        const ok = await bcrypt.compare(value.password, user.passwordHash);

        if (!ok) {
            return res.status(400).json({ error: 'Invalid credentials' });
        }

        const token = jwt.sign({ id: user._id }, process.env.JWT_SECRET || 'secret', { expiresIn: '30d' });
        res.json({ token, user: { id: user._id, name: user.name, email: user.email } });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// Delete Account
router.delete('/account', authenticate, async (req, res) => {
    try {
        const userId = req.userId;

        // Delete all roadmaps associated with this user
        await Roadmap.deleteMany({ user: userId });

        // Delete the user
        const user = await User.findByIdAndDelete(userId);

        if (!user) {
            return res.status(404).json({ error: 'User not found' });
        }

        res.json({
            message: 'Account deleted successfully',
            email: user.email
        });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// Get Profile
router.get('/me', authenticate, async (req, res) => {
    try {
        const user = await User.findById(req.userId);
        if (!user) return res.status(404).json({ error: 'User not found' });

        res.json({
            id: user._id,
            name: user.name,
            email: user.email,
            profilePhoto: user.profilePhoto,
            createdAt: user.createdAt,
            updatedAt: user.updatedAt
        });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// Update Profile
router.patch('/profile', authenticate, async (req, res) => {
    try {
        const { name } = req.body;
        
        if (!name) {
            return res.status(400).json({ error: 'Name is required' });
        }

        const user = await User.findByIdAndUpdate(
            req.userId,
            { name },
            { new: true }
        );

        if (!user) return res.status(404).json({ error: 'User not found' });

        res.json({
            message: 'Profile updated successfully',
            user: {
                id: user._id,
                name: user.name,
                email: user.email,
                createdAt: user.createdAt,
                updatedAt: user.updatedAt
            }
        });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// Change Password
router.patch('/change-password', authenticate, async (req, res) => {
    try {
        const { oldPassword, newPassword } = req.body;

        if (!oldPassword || !newPassword) {
            return res.status(400).json({ error: 'Both passwords are required' });
        }

        if (newPassword.length < 6) {
            return res.status(400).json({ error: 'New password must be at least 6 characters' });
        }

        const user = await User.findById(req.userId);
        if (!user) return res.status(404).json({ error: 'User not found' });

        // Verify old password
        const ok = await bcrypt.compare(oldPassword, user.passwordHash);
        if (!ok) return res.status(400).json({ error: 'Current password is incorrect' });

        // Hash and save new password
        const newHash = await bcrypt.hash(newPassword, 10);
        user.passwordHash = newHash;
        await user.save();

        res.json({ message: 'Password changed successfully' });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

// Upload Profile Photo
router.patch('/profile-photo', authenticate, async (req, res) => {
    try {
        if (!req.files || !req.files.profilePhoto) {
            return res.status(400).json({ error: 'No photo provided' });
        }

        const user = await User.findById(req.userId);
        if (!user) return res.status(404).json({ error: 'User not found' });

        const photoFile = req.files.profilePhoto;
        
        // Convert the photo to Base64 for storage
        const base64Photo = photoFile.data.toString('base64');
        const mimeType = photoFile.mimetype || 'image/jpeg';
        const dataUri = `data:${mimeType};base64,${base64Photo}`;
        
        user.profilePhoto = dataUri;
        user.updatedAt = new Date();
        await user.save();

        res.json({
            message: 'Profile photo updated successfully',
            user: {
                id: user._id,
                name: user.name,
                email: user.email,
                profilePhoto: user.profilePhoto,
                createdAt: user.createdAt,
                updatedAt: user.updatedAt
            }
        });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Server error' });
    }
});

module.exports = router;
