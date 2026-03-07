const mongoose = require('mongoose');

const ProfileSchema = new mongoose.Schema({
  careerGoal: { type: String },
  priorSkills: { type: [String], default: [] },
  weeklyHours: { type: Number, default: 10 },
  timelineMonths: { type: Number, default: 6 }
});

const UserSchema = new mongoose.Schema({
  name: { type: String, required: true },
  email: { type: String, required: true, unique: true },
  passwordHash: { type: String, required: true },
  profile: { type: ProfileSchema, default: {} },
  profilePhoto: { type: String, default: null } // Base64 encoded image or URL
}, { timestamps: true });

module.exports = mongoose.model('User', UserSchema);