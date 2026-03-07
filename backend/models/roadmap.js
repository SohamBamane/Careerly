const mongoose = require('mongoose');

const resourceSchema = new mongoose.Schema({
    title: { type: String, required: true },
    url: { type: String, required: true },
    type: { type: String, enum: ['YouTube', 'Udemy', 'Coursera', 'Blog', 'Documentation', 'Other'], default: 'Other' },
    videoId: String, // For YouTube videos (11 character video ID)
    channel: String, // For YouTube channel name
    duration: String, // For video duration (e.g., "12:34" or "1:23:45")
    level: { type: String, enum: ['Beginner', 'Intermediate', 'Advanced'], default: 'Intermediate' }, // Difficulty level
    description: String,
    favorite: { type: Boolean, default: false },
    used: { type: Boolean, default: false },
    createdAt: { type: Date, default: Date.now }
}, { _id: true });

const skillSchema = new mongoose.Schema({
    name: { type: String, required: true },
    description: String,
    estimated_hours: { type: Number, default: 8 },
    project: String,
    completed: { type: Boolean, default: false },
    resources: [resourceSchema]
}, { _id: true }); // <-- ensure subdoc _id exists

const stageSchema = new mongoose.Schema({
    title: { type: String, required: true },
    estimated_weeks: { type: Number, default: 4 },
    skills: [skillSchema]
}, { _id: true }); // <-- stage _id too (optional but helpful)

const roadmapSchema = new mongoose.Schema({
    user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', index: true, required: true },
    careerGoal: { type: String, required: true },
    stages: [stageSchema],
    schedule: {},
    meta: {
        createdAt: Date,
        updatedAt: Date,
        weeklyHours: { type: Number, default: 10 },
        timelineMonths: { type: Number, default: 6 },
        priorSkills: [String],
        experienceLevel: { type: String, enum: ['Beginner', 'Intermediate', 'Advanced'], default: 'Beginner' }
    }
}, { timestamps: false });

module.exports = mongoose.model('Roadmap', roadmapSchema);
