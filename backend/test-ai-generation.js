#!/usr/bin/env node

// Test script to debug AI generation failures
const { generateRoadmapSingle, generateRoadmapAggregate } = require('./services/openrouter');

const testProfile = {
  careerGoal: 'Full Stack Web Developer',
  priorSkills: ['HTML', 'CSS'],
  weeklyHours: 10,
  timelineMonths: 6
};

async function testSingleModel() {
  console.log('🧪 Testing single model generation...');
  try {
    const result = await generateRoadmapSingle(testProfile);
    console.log('✅ Single model generation succeeded');
    console.log('📄 Response length:', result.length);
    console.log('📄 First 200 chars:', result.substring(0, 200) + '...');
    
    // Try to parse JSON
    try {
      const { extractJSONFromText } = require('./utils/parser');
      const parsed = extractJSONFromText(result);
      console.log('✅ JSON parsing succeeded');
      console.log('📊 Stages found:', parsed.stages?.length || 0);
    } catch (parseErr) {
      console.log('❌ JSON parsing failed:', parseErr.message);
      console.log('🔍 Raw response:', result);
    }
  } catch (error) {
    console.error('❌ Single model generation failed:');
    console.error('   Status:', error.status);
    console.error('   Message:', error.message);
    console.error('   Data:', error.data);
  }
}

async function testAggregateModels() {
  console.log('\n🧪 Testing aggregate model generation...');
  try {
    const results = await generateRoadmapAggregate(testProfile);
    console.log('✅ Aggregate generation completed');
    console.log('📊 Successful models:', results.length);
    
    results.forEach((result, idx) => {
      console.log(`   Model ${idx + 1} (${result.model}): ${result.text.length} chars`);
    });

    if (results.length === 0) {
      console.log('❌ No models returned successful responses');
    }
  } catch (error) {
    console.error('❌ Aggregate generation failed:');
    console.error('   Status:', error.status);
    console.error('   Message:', error.message);
    console.error('   Data:', error.data);
  }
}

async function main() {
  console.log('🚀 Starting AI generation tests...\n');
  
  // Check API key
  if (!process.env.OPENROUTER_API_KEY) {
    console.error('❌ OPENROUTER_API_KEY not found in environment');
    return;
  }
  
  console.log('🔑 API Key found:', process.env.OPENROUTER_API_KEY.substring(0, 20) + '...');
  
  await testSingleModel();
  await testAggregateModels();
  
  console.log('\n🏁 Tests completed');
}

// Load environment variables
require('dotenv').config();

if (require.main === module) {
  main().catch(console.error);
}

module.exports = { testSingleModel, testAggregateModels };