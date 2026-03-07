// routes/user.js - User profile management
const express = require('express');
const router = express.Router();
const Joi = require('joi');
const User = require('../models/user');
const { authenticate } = require('../middleware/auth');

// Get user profile
router.get('/profile', authenticate, async (req, res) => {
  try {
    const user = await User.findById(req.userId).select('-passwordHash');
    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }
    res.json({ user });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Update user profile
const profileSchema = Joi.object({
  name: Joi.string().min(2).max(50),
  careerGoal: Joi.string().max(200),
  priorSkills: Joi.array().items(Joi.string()),
  weeklyHours: Joi.number().min(1).max(168),
  timelineMonths: Joi.number().min(1).max(60)
});

router.patch('/profile', authenticate, async (req, res) => {
  try {
    const { error, value } = profileSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.message });
    }

    const user = await User.findById(req.userId);
    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    // Update fields
    if (value.name) user.name = value.name;
    if (value.careerGoal !== undefined) user.profile.careerGoal = value.careerGoal;
    if (value.priorSkills !== undefined) user.profile.priorSkills = value.priorSkills;
    if (value.weeklyHours !== undefined) user.profile.weeklyHours = value.weeklyHours;
    if (value.timelineMonths !== undefined) user.profile.timelineMonths = value.timelineMonths;

    await user.save();

    res.json({ 
      message: 'Profile updated successfully',
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        profile: user.profile
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Get user statistics
router.get('/stats', authenticate, async (req, res) => {
  try {
    const Roadmap = require('../models/roadmap');
    
    const roadmaps = await Roadmap.find({ user: req.userId });
    
    let totalSkills = 0;
    let completedSkills = 0;
    let totalHours = 0;
    let completedHours = 0;

    roadmaps.forEach(roadmap => {
      roadmap.stages.forEach(stage => {
        stage.skills.forEach(skill => {
          totalSkills++;
          totalHours += skill.estimated_hours || 0;
          if (skill.completed) {
            completedSkills++;
            completedHours += skill.estimated_hours || 0;
          }
        });
      });
    });

    res.json({
      stats: {
        totalRoadmaps: roadmaps.length,
        totalSkills,
        completedSkills,
        skillsCompletionRate: totalSkills > 0 ? ((completedSkills / totalSkills) * 100).toFixed(1) : 0,
        totalEstimatedHours: totalHours,
        completedHours,
        hoursCompletionRate: totalHours > 0 ? ((completedHours / totalHours) * 100).toFixed(1) : 0
      }
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

module.exports = router;
