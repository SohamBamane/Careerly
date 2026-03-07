/**
 * One-time migration script to add missing meta fields to existing roadmaps
 * Run this once: node migrate-roadmaps.js
 */

require('dotenv').config();
const mongoose = require('mongoose');
const Roadmap = require('./models/roadmap');

async function migrate() {
  try {
    console.log('🔄 Connecting to MongoDB...');
    await mongoose.connect(process.env.MONGO_URI);
    console.log('✅ Connected to MongoDB');

    console.log('🔄 Updating existing roadmaps...');
    const result = await Roadmap.updateMany(
      { 'meta.weeklyHours': { $exists: false } },
      {
        $set: {
          'meta.weeklyHours': 10,
          'meta.timelineMonths': 6,
          'meta.priorSkills': []
        }
      }
    );

    console.log(`✅ Updated ${result.modifiedCount} roadmaps`);
    console.log(`⏭️ ${result.matchedCount} roadmaps matched`);

    await mongoose.connection.close();
    console.log('✅ Migration complete!');
  } catch (error) {
    console.error('❌ Migration failed:', error);
    process.exit(1);
  }
}

migrate();
