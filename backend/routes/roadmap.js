// routes/roadmap.js - ENHANCED VERSION
const express = require('express');
const router = express.Router();
const jwt = require('jsonwebtoken');
const Joi = require('joi');
const mongoose = require('mongoose');

const Roadmap = require('../models/roadmap');
const { extractJSONFromText } = require('../utils/parser');
const { mergeRoadmaps } = require('../utils/merge');
const { scheduleSkillsIntoWeeks } = require('../utils/scheduler');
const { generateRoadmapSingle, generateRoadmapAggregate, generateResourceSuggestions, generateSkillQuiz } = require('../services/openrouter');
const { generateYouTubeRecommendations } = require('../services/youtube');
const { authenticate } = require('../middleware/auth');

// Function to generate Great Learning course recommendation - FULLY DYNAMIC
// Works for ANY skill by using Great Learning's subject pages or search
function findGreatLearningCourse(skillName) {
  console.log(`🎓 Generating Great Learning link for skill: "${skillName}"`);
  
  // Clean up the skill name for URL
  const cleanedSkillName = skillName
    .replace(/\./g, '')   // Remove dots (e.g., "React.js" -> "Reactjs")
    .replace(/\s+/g, '-') // Replace spaces with hyphens
    .toLowerCase()
    .trim();
  
  // Map of common skills to their Great Learning subject page slugs
  // Format: https://www.mygreatlearning.com/{slug}/free-courses
  const subjectMapping = {
    'javascript': 'javascript',
    'react': 'react',
    'reactjs': 'react',
    'python': 'python',
    'java': 'java',
    'c++': 'c',
    'c': 'c',
    'html': 'html',
    'html5': 'html',
    'css': 'css',
    'css3': 'css',
    'sql': 'sql',
    'mysql': 'sql',
    'mongodb': 'sql',
    'php': 'php',
    'django': 'django',
    'nodejs': 'node-js',
    'node': 'node-js',
    'angular': 'angular',
    'vuejs': 'vue-js',
    'vue': 'vue-js',
    'typescript': 'typescript',
    'kotlin': 'kotlin',
    'swift': 'swift',
    'flutter': 'flutter',
    'android': 'android',
    'ios': 'ios',
    'aws': 'aws',
    'azure': 'azure',
    'docker': 'docker',
    'kubernetes': 'kubernetes',
    'devops': 'devops',
    'git': 'git',
    'github': 'git',
    'linux': 'linux',
    'machinelearning': 'machine-learning',
    'machine-learning': 'machine-learning',
    'deeplearning': 'deep-learning',
    'deep-learning': 'deep-learning',
    'ai': 'ai',
    'artificialintelligence': 'ai',
    'datascience': 'data-science',
    'data-science': 'data-science',
    'dataanalytics': 'data-analytics',
    'data-analytics': 'data-analytics',
    'excel': 'microsoft-excel',
    'powerbi': 'power-bi',
    'power-bi': 'power-bi',
    'tableau': 'tableau',
    'cybersecurity': 'cybersecurity',
    'security': 'cybersecurity',
    'digitalmarketing': 'digital-marketing',
    'marketing': 'digital-marketing',
    'seo': 'seo',
    'chatgpt': 'chatgpt',
    'generativeai': 'generative-ai',
    'genai': 'generative-ai',
    'cloudcomputing': 'cloud-computing',
    'cloud': 'cloud-computing',
    'webdevelopment': 'web-development',
    'web-development': 'web-development',
    'fullstack': 'full-stack-web-development',
    'frontend': 'front-end-development',
    'backend': 'back-end-development',
    'api': 'api',
    'restapi': 'api',
    'coding': 'coding',
    'programming': 'programming'
  };
  
  // Check if we have a direct subject page for this skill
  let url;
  let courseTitle;
  
  if (subjectMapping[cleanedSkillName]) {
    const slug = subjectMapping[cleanedSkillName];
    url = `https://www.mygreatlearning.com/${slug}/free-courses`;
    courseTitle = `Free ${skillName} Courses`;
    console.log(`✅ Found subject page: ${url}`);
  } else {
    // Fallback to search URL for skills without dedicated pages
    const searchTerm = encodeURIComponent(skillName);
    url = `https://www.mygreatlearning.com/academy/search?query=${searchTerm}`;
    courseTitle = `Search ${skillName} Courses`;
    console.log(`🔍 Skill not available on Great Learning: ${skillName}`);
    return null; // Return null when not available on Great Learning
  }
  
  return {
    title: courseTitle,
    url: url,
    duration: 'Self-paced',
    certificate: true,
    provider: 'Great Learning Academy',
    description: `Browse free certification courses for ${skillName}`,
    available: true
  };
}

// Function to get alternative documentation/resources for skills not on Great Learning
function getAlternativeResources(skillName) {
  console.log(`📚 Getting alternative resources for: "${skillName}"`);
  
  const skillLower = skillName.toLowerCase().replace(/\./g, '').replace(/\s+/g, '');
  
  // Official documentation and learning resources for various technologies
  const resourceMapping = {
    // Frontend Frameworks
    'reactjs': [
      { title: 'React Official Documentation', url: 'https://react.dev/', type: 'Documentation', provider: 'React Team' },
      { title: 'React Tutorial - W3Schools', url: 'https://www.w3schools.com/react/', type: 'Tutorial', provider: 'W3Schools' }
    ],
    'react': [
      { title: 'React Official Documentation', url: 'https://react.dev/', type: 'Documentation', provider: 'React Team' },
      { title: 'React Tutorial - W3Schools', url: 'https://www.w3schools.com/react/', type: 'Tutorial', provider: 'W3Schools' }
    ],
    'vuejs': [
      { title: 'Vue.js Official Documentation', url: 'https://vuejs.org/guide/introduction.html', type: 'Documentation', provider: 'Vue.js' },
      { title: 'Vue.js Tutorial - W3Schools', url: 'https://www.w3schools.com/vue/', type: 'Tutorial', provider: 'W3Schools' }
    ],
    'angular': [
      { title: 'Angular Official Documentation', url: 'https://angular.io/docs', type: 'Documentation', provider: 'Google' }
    ],
    'nextjs': [
      { title: 'Next.js Official Documentation', url: 'https://nextjs.org/docs', type: 'Documentation', provider: 'Vercel' },
      { title: 'Next.js Learn Course', url: 'https://nextjs.org/learn', type: 'Free Course', provider: 'Vercel' }
    ],
    
    // Backend & Server
    'nodejs': [
      { title: 'Node.js Official Documentation', url: 'https://nodejs.org/en/docs/', type: 'Documentation', provider: 'Node.js' },
      { title: 'Node.js Tutorial - W3Schools', url: 'https://www.w3schools.com/nodejs/', type: 'Tutorial', provider: 'W3Schools' }
    ],
    'expressjs': [
      { title: 'Express.js Official Guide', url: 'https://expressjs.com/en/guide/routing.html', type: 'Documentation', provider: 'Express.js' }
    ],
    'django': [
      { title: 'Django Official Documentation', url: 'https://docs.djangoproject.com/', type: 'Documentation', provider: 'Django' },
      { title: 'Django Tutorial - W3Schools', url: 'https://www.w3schools.com/django/', type: 'Tutorial', provider: 'W3Schools' }
    ],
    'flask': [
      { title: 'Flask Official Documentation', url: 'https://flask.palletsprojects.com/', type: 'Documentation', provider: 'Pallets' }
    ],
    'springboot': [
      { title: 'Spring Boot Official Documentation', url: 'https://spring.io/projects/spring-boot', type: 'Documentation', provider: 'VMware' },
      { title: 'Spring Guides', url: 'https://spring.io/guides', type: 'Tutorial', provider: 'Spring' }
    ],
    
    // Databases
    'mongodb': [
      { title: 'MongoDB Official Documentation', url: 'https://www.mongodb.com/docs/', type: 'Documentation', provider: 'MongoDB' },
      { title: 'MongoDB University (Free)', url: 'https://learn.mongodb.com/', type: 'Free Course', provider: 'MongoDB' }
    ],
    'postgresql': [
      { title: 'PostgreSQL Official Documentation', url: 'https://www.postgresql.org/docs/', type: 'Documentation', provider: 'PostgreSQL' }
    ],
    'redis': [
      { title: 'Redis Official Documentation', url: 'https://redis.io/docs/', type: 'Documentation', provider: 'Redis' },
      { title: 'Redis University (Free)', url: 'https://university.redis.com/', type: 'Free Course', provider: 'Redis' }
    ],
    
    // DevOps & Cloud
    'docker': [
      { title: 'Docker Official Documentation', url: 'https://docs.docker.com/', type: 'Documentation', provider: 'Docker' },
      { title: 'Docker Get Started', url: 'https://docs.docker.com/get-started/', type: 'Tutorial', provider: 'Docker' }
    ],
    'kubernetes': [
      { title: 'Kubernetes Official Documentation', url: 'https://kubernetes.io/docs/home/', type: 'Documentation', provider: 'CNCF' },
      { title: 'Kubernetes Tutorials', url: 'https://kubernetes.io/docs/tutorials/', type: 'Tutorial', provider: 'CNCF' }
    ],
    'aws': [
      { title: 'AWS Documentation', url: 'https://docs.aws.amazon.com/', type: 'Documentation', provider: 'Amazon' },
      { title: 'AWS Free Training', url: 'https://aws.amazon.com/training/free/', type: 'Free Course', provider: 'Amazon' }
    ],
    'azure': [
      { title: 'Azure Documentation', url: 'https://docs.microsoft.com/azure/', type: 'Documentation', provider: 'Microsoft' },
      { title: 'Microsoft Learn - Azure', url: 'https://learn.microsoft.com/en-us/training/azure/', type: 'Free Course', provider: 'Microsoft' }
    ],
    'gcp': [
      { title: 'Google Cloud Documentation', url: 'https://cloud.google.com/docs', type: 'Documentation', provider: 'Google' },
      { title: 'Google Cloud Skills Boost', url: 'https://www.cloudskillsboost.google/', type: 'Free Course', provider: 'Google' }
    ],
    'terraform': [
      { title: 'Terraform Documentation', url: 'https://developer.hashicorp.com/terraform/docs', type: 'Documentation', provider: 'HashiCorp' }
    ],
    'jenkins': [
      { title: 'Jenkins Documentation', url: 'https://www.jenkins.io/doc/', type: 'Documentation', provider: 'Jenkins' }
    ],
    
    // Programming Languages
    'typescript': [
      { title: 'TypeScript Official Documentation', url: 'https://www.typescriptlang.org/docs/', type: 'Documentation', provider: 'Microsoft' }
    ],
    'rust': [
      { title: 'The Rust Programming Language Book', url: 'https://doc.rust-lang.org/book/', type: 'Documentation', provider: 'Rust' },
      { title: 'Rust by Example', url: 'https://doc.rust-lang.org/rust-by-example/', type: 'Tutorial', provider: 'Rust' }
    ],
    'go': [
      { title: 'Go Official Documentation', url: 'https://go.dev/doc/', type: 'Documentation', provider: 'Google' },
      { title: 'A Tour of Go', url: 'https://go.dev/tour/', type: 'Tutorial', provider: 'Google' }
    ],
    'golang': [
      { title: 'Go Official Documentation', url: 'https://go.dev/doc/', type: 'Documentation', provider: 'Google' },
      { title: 'A Tour of Go', url: 'https://go.dev/tour/', type: 'Tutorial', provider: 'Google' }
    ],
    
    // Mobile Development
    'flutter': [
      { title: 'Flutter Official Documentation', url: 'https://docs.flutter.dev/', type: 'Documentation', provider: 'Google' },
      { title: 'Flutter Codelabs', url: 'https://docs.flutter.dev/codelabs', type: 'Tutorial', provider: 'Google' }
    ],
    'reactnative': [
      { title: 'React Native Documentation', url: 'https://reactnative.dev/docs/getting-started', type: 'Documentation', provider: 'Meta' }
    ],
    'swift': [
      { title: 'Swift Official Documentation', url: 'https://www.swift.org/documentation/', type: 'Documentation', provider: 'Apple' }
    ],
    'kotlin': [
      { title: 'Kotlin Official Documentation', url: 'https://kotlinlang.org/docs/home.html', type: 'Documentation', provider: 'JetBrains' }
    ],
    
    // Version Control
    'git': [
      { title: 'Git Official Documentation', url: 'https://git-scm.com/doc', type: 'Documentation', provider: 'Git' },
      { title: 'Pro Git Book (Free)', url: 'https://git-scm.com/book/en/v2', type: 'Book', provider: 'Git' }
    ],
    'github': [
      { title: 'GitHub Documentation', url: 'https://docs.github.com/', type: 'Documentation', provider: 'GitHub' },
      { title: 'GitHub Skills (Free)', url: 'https://skills.github.com/', type: 'Free Course', provider: 'GitHub' }
    ],
    
    // AI/ML
    'tensorflow': [
      { title: 'TensorFlow Official Documentation', url: 'https://www.tensorflow.org/learn', type: 'Documentation', provider: 'Google' },
      { title: 'TensorFlow Tutorials', url: 'https://www.tensorflow.org/tutorials', type: 'Tutorial', provider: 'Google' }
    ],
    'pytorch': [
      { title: 'PyTorch Official Documentation', url: 'https://pytorch.org/docs/', type: 'Documentation', provider: 'Meta' },
      { title: 'PyTorch Tutorials', url: 'https://pytorch.org/tutorials/', type: 'Tutorial', provider: 'Meta' }
    ],
    'pandas': [
      { title: 'Pandas Official Documentation', url: 'https://pandas.pydata.org/docs/', type: 'Documentation', provider: 'Pandas' }
    ],
    'numpy': [
      { title: 'NumPy Official Documentation', url: 'https://numpy.org/doc/', type: 'Documentation', provider: 'NumPy' }
    ],
    
    // API & Integration
    'restapi': [
      { title: 'REST API Tutorial', url: 'https://restfulapi.net/', type: 'Tutorial', provider: 'RESTful API' }
    ],
    'graphql': [
      { title: 'GraphQL Official Documentation', url: 'https://graphql.org/learn/', type: 'Documentation', provider: 'GraphQL' },
      { title: 'How to GraphQL', url: 'https://www.howtographql.com/', type: 'Tutorial', provider: 'Prisma' }
    ],
    'apiintegration': [
      { title: 'REST API Tutorial', url: 'https://restfulapi.net/', type: 'Tutorial', provider: 'RESTful API' },
      { title: 'Postman Learning Center', url: 'https://learning.postman.com/', type: 'Tutorial', provider: 'Postman' }
    ],
    
    // Web Fundamentals
    'html5': [
      { title: 'HTML Tutorial - W3Schools', url: 'https://www.w3schools.com/html/', type: 'Tutorial', provider: 'W3Schools' },
      { title: 'MDN HTML Guide', url: 'https://developer.mozilla.org/en-US/docs/Web/HTML', type: 'Documentation', provider: 'Mozilla' }
    ],
    'css3': [
      { title: 'CSS Tutorial - W3Schools', url: 'https://www.w3schools.com/css/', type: 'Tutorial', provider: 'W3Schools' },
      { title: 'MDN CSS Guide', url: 'https://developer.mozilla.org/en-US/docs/Web/CSS', type: 'Documentation', provider: 'Mozilla' }
    ],
    'javascript': [
      { title: 'JavaScript Tutorial - W3Schools', url: 'https://www.w3schools.com/js/', type: 'Tutorial', provider: 'W3Schools' },
      { title: 'MDN JavaScript Guide', url: 'https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide', type: 'Documentation', provider: 'Mozilla' }
    ],
    
    // CSS Frameworks
    'tailwindcss': [
      { title: 'Tailwind CSS Documentation', url: 'https://tailwindcss.com/docs', type: 'Documentation', provider: 'Tailwind Labs' }
    ],
    'bootstrap': [
      { title: 'Bootstrap Documentation', url: 'https://getbootstrap.com/docs/', type: 'Documentation', provider: 'Bootstrap' },
      { title: 'Bootstrap Tutorial - W3Schools', url: 'https://www.w3schools.com/bootstrap/', type: 'Tutorial', provider: 'W3Schools' }
    ]
  };
  
  // Check for exact match first
  if (resourceMapping[skillLower]) {
    console.log(`✅ Found alternative resources for: ${skillName}`);
    return resourceMapping[skillLower];
  }
  
  // Check for partial matches
  for (const [key, resources] of Object.entries(resourceMapping)) {
    if (skillLower.includes(key) || key.includes(skillLower)) {
      console.log(`✅ Found partial match resources for: ${skillName} -> ${key}`);
      return resources;
    }
  }
  
  // Default fallback - general learning resources
  console.log(`📖 Using default resources for: ${skillName}`);
  return [
    { title: `${skillName} - Google Search`, url: `https://www.google.com/search?q=${encodeURIComponent(skillName + ' tutorial')}`, type: 'Search', provider: 'Google' },
    { title: 'freeCodeCamp', url: 'https://www.freecodecamp.org/', type: 'Free Course', provider: 'freeCodeCamp' },
    { title: 'Coursera Free Courses', url: 'https://www.coursera.org/courses?query=' + encodeURIComponent(skillName), type: 'Free Course', provider: 'Coursera' }
  ];
}

// ---------- SANITY PING ----------
router.get('/ping', (req, res) => res.json({ ok: true, route: '/api/roadmaps/ping' }));

// ---------- LIST MINE ----------
router.get('/mine', authenticate, async (req, res) => {
  try {
    const docs = await Roadmap.find({ user: req.userId })
      .sort({ 'meta.createdAt': -1 });

    return res.json({
      roadmaps: docs,
      count: docs.length
    });
  } catch (error) {
    return res.status(500).json({ error: error.message });
  }
});

// ---------- GENERATE ----------
const schema = Joi.object({
  careerGoal: Joi.string().required(),
  priorSkills: Joi.array().items(Joi.string()).default([]),
  weeklyHours: Joi.number().min(1).max(168).default(10),
  timelineMonths: Joi.number().min(1).max(60).default(6),
  experienceLevel: Joi.string().valid('Beginner', 'Intermediate', 'Advanced').default('Beginner')
});

router.post('/generate', authenticate, async (req, res) => {
  try {
    const { value, error } = schema.validate(req.body);
    if (error) return res.status(400).json({ error: error.message });

    const useAgg = String(process.env.USE_AGGREGATE).toLowerCase() === 'true';
    let roadmapObj;

    if (useAgg) {
      const results = await generateRoadmapAggregate(value);
      if (!results.length) {
        console.warn('Aggregate generation produced no successful model responses. Falling back to single-model generation.');
        try {
          const rawFallback = await generateRoadmapSingle(value);
          // If fallback succeeds, use it as the single result
          if (rawFallback) {
            const parsed = extractJSONFromText(rawFallback);
            roadmapObj = parsed;
          } else {
            return res.status(502).json({ error: 'All AI calls failed. Please try again.' });
          }
        } catch (fbErr) {
          console.error('Fallback single-model generation failed:', fbErr?.message || fbErr);
          return res.status(502).json({ error: 'All AI calls failed. Please try again.' });
        }
      } else {
        const parsed = [];
        for (const r of results) {
          try {
            parsed.push(extractJSONFromText(r.text));
          } catch (e) {
            console.warn(`Failed to parse response from ${r.model}:`, e.message);
          }
        }

        if (!parsed.length) {
          return res.status(500).json({ error: 'Failed to parse AI outputs. Please try again.' });
        }

        roadmapObj = mergeRoadmaps(parsed, value.careerGoal);
      }

    } else {
      const raw = await generateRoadmapSingle(value);
      roadmapObj = extractJSONFromText(raw);
    }

    // Ensure stages and skills arrays exist
    roadmapObj.stages = Array.isArray(roadmapObj.stages) ? roadmapObj.stages : [];
    for (const st of roadmapObj.stages) {
      st.skills = Array.isArray(st.skills) ? st.skills : [];
    }

    // Generate schedule
    const allSkills = roadmapObj.stages.flatMap(s =>
      s.skills.map(sk => ({ name: sk.name, estimated_hours: sk.estimated_hours || 8 }))
    );
    const schedule = scheduleSkillsIntoWeeks(allSkills, value.weeklyHours);

    // Save to database
    const doc = new Roadmap({
      user: req.userId,
      careerGoal: roadmapObj.careerGoal || value.careerGoal,
      stages: roadmapObj.stages,
      schedule,
      meta: {
        createdAt: new Date(),
        updatedAt: new Date(),
        weeklyHours: value.weeklyHours,
        timelineMonths: value.timelineMonths,
        priorSkills: value.priorSkills,
        experienceLevel: value.experienceLevel
      }
    });
    await doc.save();

    return res.status(201).json({
      message: 'Roadmap generated successfully',
      roadmap: doc.toObject()
    });
  } catch (e) {
    // Log structured error details for diagnostics, but avoid leaking internals to the client
    const status = e?.status || e?.response?.status || null;
    const data = e?.data || e?.response?.data || null;
    console.error('Generate error:', { message: e.message, status, data });

    // If the underlying AI provider returned a 'payment required' (402), surface a clear message
    if (status === 402) {
      return res.status(402).json({
        error: 'AI provider: insufficient credits',
        message: 'Your OpenRouter account does not have enough credits or the requested token usage is too high. Please top up at https://openrouter.ai/settings/credits or reduce OPENROUTER_MAX_TOKENS.'
      });
    }

    // If the underlying AI provider returned a server error or our call exhausted retries,
    // surface a 502 to the client with a friendly message.
    if (status && status >= 500) {
      return res.status(502).json({ error: 'AI service temporarily unavailable. Please try again later.' });
    }

    // For other client errors from the provider, return a 502 with a short, actionable hint.
    if (status && status >= 400 && status < 500) {
      return res.status(502).json({ error: 'AI provider rejected the request. Check provider account or request parameters.' });
    }

    return res.status(500).json({
      error: 'Failed to generate roadmap',
      message: e.message
    });
  }
});

// ---------- GET ONE ----------
router.get('/:roadmapId', authenticate, async (req, res) => {
  try {
    const { roadmapId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(roadmapId)) {
      return res.status(400).json({ error: 'Invalid roadmap ID format' });
    }

    const doc = await Roadmap.findOne({ _id: roadmapId, user: req.userId });

    if (!doc) {
      return res.status(404).json({ error: 'Roadmap not found or access denied' });
    }

    return res.json({ roadmap: doc });
  } catch (error) {
    return res.status(500).json({ error: error.message });
  }
});

// ---------- DELETE ROADMAP ----------
router.delete('/:roadmapId', authenticate, async (req, res) => {
  try {
    const { roadmapId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(roadmapId)) {
      return res.status(400).json({ error: 'Invalid roadmap ID format' });
    }

    const doc = await Roadmap.findOneAndDelete({ _id: roadmapId, user: req.userId });

    if (!doc) {
      return res.status(404).json({ error: 'Roadmap not found or access denied' });
    }

    return res.json({
      message: 'Roadmap deleted successfully',
      roadmapId
    });
  } catch (error) {
    return res.status(500).json({ error: error.message });
  }
});

// ---------- UPDATE SKILL COMPLETION ----------
router.patch('/:roadmapId/skills/:skillId', authenticate, async (req, res) => {
  try {
    const { roadmapId, skillId } = req.params;
    const { completed } = req.body;

    if (!mongoose.Types.ObjectId.isValid(roadmapId)) {
      return res.status(400).json({ error: 'Invalid roadmap ID format' });
    }

    if (!mongoose.Types.ObjectId.isValid(skillId)) {
      return res.status(400).json({ error: 'Invalid skill ID format' });
    }

    const roadmap = await Roadmap.findOne({ _id: roadmapId, user: req.userId });

    if (!roadmap) {
      return res.status(404).json({ error: 'Roadmap not found or access denied' });
    }

    // Find and update the skill
    let skillFound = false;
    for (const stage of roadmap.stages) {
      const skill = stage.skills.id(skillId);
      if (skill) {
        skill.completed = !!completed;
        roadmap.meta.updatedAt = new Date();
        await roadmap.save();

        return res.json({
          message: 'Skill progress updated successfully',
          roadmapId,
          skillId,
          completed: skill.completed
        });
      }
    }

    return res.status(404).json({ error: 'Skill not found in this roadmap' });
  } catch (error) {
    console.error('Update skill error:', error);
    return res.status(500).json({ error: error.message });
  }
});

// ---------- GENERATE SKILL QUIZ ----------
router.get('/:roadmapId/skills/:skillId/quiz', authenticate, async (req, res) => {
  try {
    const { roadmapId, skillId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(roadmapId)) {
      return res.status(400).json({ error: 'Invalid roadmap ID format' });
    }
    if (!mongoose.Types.ObjectId.isValid(skillId)) {
      return res.status(400).json({ error: 'Invalid skill ID format' });
    }

    const roadmap = await Roadmap.findOne({ _id: roadmapId, user: req.userId });
    if (!roadmap) {
      return res.status(404).json({ error: 'Roadmap not found or access denied' });
    }

    let skill = null;
    for (const stage of roadmap.stages) {
      skill = stage.skills.id(skillId);
      if (skill) break;
    }

    if (!skill) {
      return res.status(404).json({ error: 'Skill not found in this roadmap' });
    }

    const questions = await generateSkillQuiz(skill.name, skill.description);
    return res.json({ questions });
  } catch (error) {
    console.error('Quiz generation error:', error);
    return res.status(500).json({ error: error.message });
  }
});

// ---------- GET ROADMAP PROGRESS ----------
router.get('/:roadmapId/progress', authenticate, async (req, res) => {
  try {
    const { roadmapId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(roadmapId)) {
      return res.status(400).json({ error: 'Invalid roadmap ID format' });
    }

    const roadmap = await Roadmap.findOne({ _id: roadmapId, user: req.userId });

    if (!roadmap) {
      return res.status(404).json({ error: 'Roadmap not found or access denied' });
    }

    let totalSkills = 0;
    let completedSkills = 0;
    let totalHours = 0;
    let completedHours = 0;

    const stageProgress = roadmap.stages.map(stage => {
      const stageTotal = stage.skills.length;
      const stageCompleted = stage.skills.filter(s => s.completed).length;
      const stageHours = stage.skills.reduce((sum, s) => sum + (s.estimated_hours || 0), 0);
      const stageCompletedHours = stage.skills
        .filter(s => s.completed)
        .reduce((sum, s) => sum + (s.estimated_hours || 0), 0);

      totalSkills += stageTotal;
      completedSkills += stageCompleted;
      totalHours += stageHours;
      completedHours += stageCompletedHours;

      return {
        stageId: stage._id,
        stageTitle: stage.title,
        totalSkills: stageTotal,
        completedSkills: stageCompleted,
        completionRate: stageTotal > 0 ? ((stageCompleted / stageTotal) * 100).toFixed(1) : 0,
        totalHours: stageHours,
        completedHours: stageCompletedHours
      };
    });

    return res.json({
      roadmapId,
      careerGoal: roadmap.careerGoal,
      overall: {
        totalSkills,
        completedSkills,
        skillCompletionRate: totalSkills > 0 ? ((completedSkills / totalSkills) * 100).toFixed(1) : 0,
        totalHours,
        completedHours,
        hoursCompletionRate: totalHours > 0 ? ((completedHours / totalHours) * 100).toFixed(1) : 0
      },
      byStage: stageProgress
    });
  } catch (error) {
    return res.status(500).json({ error: error.message });
  }
});

// ---------- ADD RESOURCE TO SKILL ----------
router.post('/:roadmapId/skills/:skillId/resources', authenticate, async (req, res) => {
  try {
    const { roadmapId, skillId } = req.params;
    const { title, url, type, description } = req.body;

    if (!mongoose.Types.ObjectId.isValid(roadmapId) || !mongoose.Types.ObjectId.isValid(skillId)) {
      return res.status(400).json({ error: 'Invalid ID format' });
    }

    if (!title || !url) {
      return res.status(400).json({ error: 'Title and URL are required' });
    }

    const roadmap = await Roadmap.findOne({ _id: roadmapId, user: req.userId });
    if (!roadmap) {
      return res.status(404).json({ error: 'Roadmap not found' });
    }

    let found = false;
    for (let stage of roadmap.stages) {
      const skill = stage.skills.id(skillId);
      if (skill) {
        skill.resources.push({
          title,
          url,
          type: type || 'Other',
          description
        });
        found = true;
        break;
      }
    }

    if (!found) {
      return res.status(404).json({ error: 'Skill not found' });
    }

    await roadmap.save();
    res.json({ message: 'Resource added successfully', roadmap });
  } catch (error) {
    return res.status(500).json({ error: error.message });
  }
});

// ---------- UPDATE RESOURCE ----------
router.patch('/:roadmapId/skills/:skillId/resources/:resourceId', authenticate, async (req, res) => {
  try {
    const { roadmapId, skillId, resourceId } = req.params;
    const { title, url, type, description, favorite, used } = req.body;

    if (!mongoose.Types.ObjectId.isValid(roadmapId) || !mongoose.Types.ObjectId.isValid(skillId) || !mongoose.Types.ObjectId.isValid(resourceId)) {
      return res.status(400).json({ error: 'Invalid ID format' });
    }

    const roadmap = await Roadmap.findOne({ _id: roadmapId, user: req.userId });
    if (!roadmap) {
      return res.status(404).json({ error: 'Roadmap not found' });
    }

    let found = false;
    for (let stage of roadmap.stages) {
      const skill = stage.skills.id(skillId);
      if (skill) {
        const resource = skill.resources.id(resourceId);
        if (resource) {
          if (title) resource.title = title;
          if (url) resource.url = url;
          if (type) resource.type = type;
          if (description !== undefined) resource.description = description;
          if (favorite !== undefined) resource.favorite = favorite;
          if (used !== undefined) resource.used = used;
          found = true;
          break;
        }
      }
    }

    if (!found) {
      return res.status(404).json({ error: 'Resource not found' });
    }

    await roadmap.save();
    res.json({ message: 'Resource updated successfully', roadmap });
  } catch (error) {
    return res.status(500).json({ error: error.message });
  }
});

// ---------- GET RESOURCE SUGGESTIONS ----------
router.get('/:roadmapId/skills/:skillId/suggested-resources', authenticate, async (req, res) => {
  try {
    const { roadmapId, skillId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(roadmapId) || !mongoose.Types.ObjectId.isValid(skillId)) {
      return res.status(400).json({ error: 'Invalid ID format' });
    }

    const roadmap = await Roadmap.findOne({ _id: roadmapId, user: req.userId });
    if (!roadmap) {
      return res.status(404).json({ error: 'Roadmap not found' });
    }

    let skill = null;
    for (let stage of roadmap.stages) {
      const s = stage.skills.id(skillId);
      if (s) {
        skill = s;
        break;
      }
    }

    if (!skill) {
      return res.status(404).json({ error: 'Skill not found' });
    }

    // Generate YouTube video recommendations (now returns only 1 most popular video)
    const youtubeVideos = await generateYouTubeRecommendations(skill.name, skill.description);
    
    // Find matching Great Learning certification course (returns null if not available)
    const greatLearningCourse = findGreatLearningCourse(skill.name);
    
    // Get alternative documentation/resources (always available as fallback)
    const alternativeResources = getAlternativeResources(skill.name);

    res.json({
      skill: {
        id: skill._id,
        name: skill.name,
        description: skill.description
      },
      videos: youtubeVideos,
      greatLearningCourse: greatLearningCourse,  // null if not available on Great Learning
      alternativeResources: alternativeResources  // Documentation and other learning resources
    });
  } catch (error) {
    return res.status(500).json({ error: error.message });
  }
});

// ---------- ADD YOUTUBE VIDEO TO SKILL ----------
router.post('/:roadmapId/skills/:skillId/add-resource', authenticate, async (req, res) => {
  try {
    const { roadmapId, skillId } = req.params;
    const { title, videoId, channel, description, duration, level } = req.body;

    if (!mongoose.Types.ObjectId.isValid(roadmapId) || !mongoose.Types.ObjectId.isValid(skillId)) {
      return res.status(400).json({ error: 'Invalid ID format' });
    }

    if (!title || !videoId) {
      return res.status(400).json({ error: 'Title and videoId are required' });
    }

    const roadmap = await Roadmap.findOne({ _id: roadmapId, user: req.userId });
    if (!roadmap) {
      return res.status(404).json({ error: 'Roadmap not found' });
    }

    let found = false;
    for (let stage of roadmap.stages) {
      const skill = stage.skills.id(skillId);
      if (skill) {
        skill.resources.push({
          title,
          url: `https://www.youtube.com/watch?v=${videoId}`,
          videoId,
          channel: channel || 'YouTube',
          type: 'YouTube',
          description,
          duration,
          level
        });
        found = true;
        break;
      }
    }

    if (!found) {
      return res.status(404).json({ error: 'Skill not found' });
    }

    await roadmap.save();
    res.json({ message: 'YouTube video saved successfully' });
  } catch (error) {
    return res.status(500).json({ error: error.message });
  }
});

// ---------- DELETE RESOURCE ----------
router.delete('/:roadmapId/skills/:skillId/resources/:resourceId', authenticate, async (req, res) => {
  try {
    const { roadmapId, skillId, resourceId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(roadmapId) || !mongoose.Types.ObjectId.isValid(skillId) || !mongoose.Types.ObjectId.isValid(resourceId)) {
      return res.status(400).json({ error: 'Invalid ID format' });
    }

    const roadmap = await Roadmap.findOne({ _id: roadmapId, user: req.userId });
    if (!roadmap) {
      return res.status(404).json({ error: 'Roadmap not found' });
    }

    let found = false;
    for (let stage of roadmap.stages) {
      const skill = stage.skills.id(skillId);
      if (skill) {
        skill.resources.id(resourceId).deleteOne();
        found = true;
        break;
      }
    }

    if (!found) {
      return res.status(404).json({ error: 'Resource not found' });
    }

    await roadmap.save();
    res.json({ message: 'Resource deleted successfully' });
  } catch (error) {
    return res.status(500).json({ error: error.message });
  }
});

module.exports = router;
