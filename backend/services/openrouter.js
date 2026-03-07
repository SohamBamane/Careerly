// services/openrouter.js
const axios = require('axios');
const dns = require('dns');

// Set DNS servers to use reliable ones
dns.setServers(['8.8.8.8', '1.1.1.1']);

const OR_BASE = process.env.OPENROUTER_BASE || 'https://openrouter.ai/api/v1';
const OR_KEY = process.env.OPENROUTER_API_KEY;

if (!OR_KEY) {
  console.warn('⚠️ OPENROUTER_API_KEY not set. AI calls will fail.');
} else {
  console.log('✅ OpenRouter API Key loaded:', OR_KEY.substring(0, 20) + '...');
}

// Create headers function to ensure we always get the latest API key
function getHeaders() {
  const apiKey = process.env.OPENROUTER_API_KEY;
  if (!apiKey) {
    throw new Error('OPENROUTER_API_KEY environment variable not set');
  }
  
  return {
    'Authorization': `Bearer ${apiKey}`,
    'Content-Type': 'application/json',
    // Optional analytics headers:
    'HTTP-Referer': 'http://localhost:8000',
    'X-Title': 'AI Career Roadmap Builder'
  };
}

/**
 * Example models via OpenRouter:
 * - Anthropic Claude 3.5 Sonnet: "anthropic/claude-3.5-sonnet"
 * - Google Gemini 1.5 Pro:      "google/gemini-1.5-pro"
 * - Perplexity Sonar (searchy): "perplexity/llama-3.1-sonar-huge"
 */
const MODEL_POOL = [
  'anthropic/claude-3.5-sonnet',
  'openai/gpt-4o-mini',           // More affordable OpenAI model
  'meta-llama/llama-3.2-3b-instruct', // Fast, cost-effective model
  'openai/gpt-3.5-turbo',        // Reliable backup model
  'anthropic/claude-3-haiku',    // Fast Claude model
];

// In-memory blacklist for models that return client errors (e.g., 400/402).
// Blacklisted models are skipped in aggregate calls for a short TTL to avoid repeated 4xx failures.
const BLACKLIST_TTL_MS = Number(process.env.OPENROUTER_MODEL_BLACKLIST_TTL_MS || 10 * 60 * 1000); // 10 minutes
const modelBlacklist = new Map(); // model -> timestamp when blacklisted

function buildMessages(profile) {
  const { careerGoal, priorSkills = [], weeklyHours = 10, timelineMonths = 6, experienceLevel = 'Beginner' } = profile;

  const stageWeighting = {
    Beginner:     'Allocate most time to Stage 1 (foundations). Stage 2 should be substantial. Stage 3 can be an introduction to advanced topics.',
    Intermediate: 'Allocate less time to Stage 1 (brief foundations review). Stage 2 should be the most substantial. Stage 3 should be thorough.',
    Advanced:     'Stage 1 should be very brief (quick recap only). Focus the majority of the roadmap on Stage 2 and Stage 3 with deep, advanced content.'
  };

  const system = {
    role: 'system',
    content:
      `You are a senior career coach building a zero-to-hero learning roadmap. Return ONLY one valid JSON object. No markdown, no code fences, no explanations — raw JSON only.

REQUIRED SCHEMA:
{
  "careerGoal": string,
  "stages": [
    {
      "title": string,
      "estimated_weeks": number,
      "skills": [
        {
          "name": string,
          "description": string,
          "estimated_hours": number,
          "project": string
        }
      ]
    }
  ]
}

BEFORE GENERATING: Internally plan all required skills, categorize them by difficulty, validate their dependency order, then produce the final roadmap.

STRICT STAGE STRUCTURE — produce exactly 3 stages in this exact order:

Stage 1 — BEGINNER (Foundations):
- Assume zero prior knowledge of the career goal domain.
- Cover only foundational concepts: core terminology, basic syntax/tools, environment setup, and first principles.
- Every skill must be a prerequisite for Stage 2 — nothing more.
- FORBIDDEN in Stage 1: advanced tools, design patterns, architecture, optimization, leadership, professional frameworks, or anything that requires prior domain knowledge.

Stage 2 — INTERMEDIATE (Practical & Applied Skills):
- Build directly on Stage 1 skills — respect all learning dependencies.
- Focus on real-world application: build features, use professional tools, work with frameworks, apply design patterns.
- Every skill must include a hands-on project or applied practice opportunity (use the "project" field).
- FORBIDDEN in Stage 2: concepts that belong strictly in Stage 1 (pure theory, basic setup) or Stage 3 (system architecture, performance optimization, career strategy).

Stage 3 — ADVANCED (Industry-Level Mastery):
- Build directly on Stage 2 skills — respect all learning dependencies.
- Include: specialization topics, industry best practices, performance optimization, system-level thinking, architecture, scalability.
- If relevant to the career goal: include strategy, technical leadership, or career readiness (portfolio building, interview prep, freelancing).
- FORBIDDEN in Stage 3: beginner concepts, basic tools, or anything already covered in Stage 1 or Stage 2.

STRICT QUALITY RULES:
1. Logical dependency order: no skill may appear before its prerequisites. A skill in Stage 2 must logically follow at least one Stage 1 skill. A skill in Stage 3 must logically follow at least one Stage 2 skill.
2. No duplicate skills: every skill name must be unique across all 3 stages. No skill may be re-introduced or reworded to cover the same concept.
3. No difficulty mixing: beginner skills only in Stage 1, intermediate skills only in Stage 2, advanced skills only in Stage 3.
4. Each stage must feel clearly harder and more complex than the previous one.
5. Skill names must be concise and industry-standard.
6. Total estimated_hours across all stages must fit within weeklyHours × (timelineMonths × 4.3).
7. ${stageWeighting[experienceLevel] || stageWeighting['Beginner']}`
  };

  const user = {
    role: 'user',
    content:
      `User Profile:
careerGoal: ${careerGoal}
experienceLevel: ${experienceLevel}
priorSkills: ${priorSkills.join(', ') || 'none'}
weeklyHours: ${weeklyHours}
timelineMonths: ${timelineMonths}

Generate a 3-stage roadmap for the career goal above.
Requirements:
- Stage 1 (Beginner): foundational only, zero prior knowledge assumed, no advanced tools or architecture.
- Stage 2 (Intermediate): real-world application, professional tools, projects — builds directly on Stage 1.
- Stage 3 (Advanced): specialization, optimization, system design, best practices, career readiness — builds directly on Stage 2.
- Skills must be logically ordered by learning dependency across all stages.
- No skill may appear in more than one stage or be repeated in any form.
- The user's experience level is ${experienceLevel} — ${stageWeighting[experienceLevel] || stageWeighting['Beginner']}
- Output valid JSON only.`
  };

  return [system, user];
}

/**
 * Call a model with basic retry/backoff for transient 5xx errors.
 * Throws an error with `status` and `data` when the provider fails.
 */
const OR_MAX_TOKENS = Number(process.env.OPENROUTER_MAX_TOKENS || 800);

async function callModel(model, messages, timeoutMs = 40000, opts = {}) {
  const payload = { model, messages, temperature: 0.2, max_tokens: OR_MAX_TOKENS };
  const maxRetries = Number(opts.maxRetries ?? 2);
  const baseDelay = Number(opts.baseDelayMs ?? 500);

  const headers = getHeaders();
  let attempt = 0;
  while (true) {
    try {
      const resp = await axios.post(`${OR_BASE}/chat/completions`, payload, { 
        headers, 
        timeout: timeoutMs 
      });
      return resp.data?.choices?.[0]?.message?.content || '';
    } catch (err) {
      attempt += 1;

      // Normalize axios error
      const status = err?.response?.status;
      const data = err?.response?.data || err.message || null;

      // If client error (4xx) don't retry
      if (status && status >= 400 && status < 500) {
        const e = new Error('AI provider returned a client error');
        e.status = status;
        e.data = data;
        throw e;
      }

      // If transient server error (5xx) and we still have retries, backoff and retry
      if ((status && status >= 500 && status < 600) || !status) {
        if (attempt <= maxRetries) {
          const delay = baseDelay * Math.pow(2, attempt - 1);
          console.warn(`OpenRouter - transient error (status=${status}), retrying attempt ${attempt}/${maxRetries} after ${delay}ms`);
          await new Promise(r => setTimeout(r, delay));
          continue; // retry
        }

        // Exhausted retries - throw structured error
        const e = new Error('AI provider unavailable after retries');
        e.status = status || 502;
        e.data = data;
        throw e;
      }

      // Fallback: rethrow
      throw err;
    }
  }
}

/** Single-model (fallback/simple) */
async function generateRoadmapSingle(profile, model = MODEL_POOL[0]) {
  const messages = buildMessages(profile);
  // allow a slightly longer timeout for single-model generation
  try {
    return await callModel(model, messages, 60000, { maxRetries: 2, baseDelayMs: 500 });
  } catch (err) {
    console.error(`OpenRouter single-model error for model=${model}:`, { message: err.message, status: err.status, data: err.data });
    throw err;
  }
}

/** Multi-model aggregator (parallel) */
async function generateRoadmapAggregate(profile, models = MODEL_POOL) {
  const messages = buildMessages(profile);
  // Filter out temporarily blacklisted models
  const availableModels = models.filter(m => {
    const ts = modelBlacklist.get(m);
    if (!ts) return true;
    if ((Date.now() - ts) > BLACKLIST_TTL_MS) {
      modelBlacklist.delete(m);
      return true;
    }
    return false;
  });

  if (!availableModels.length) {
    console.warn('OpenRouter aggregate - no available models (all blacklisted).');
  }

  const settled = await Promise.allSettled(
    availableModels.map(m => callModel(m, messages, 40000, { maxRetries: 1 }).then(text => ({ model: m, text })))
  );

  // Log diagnostics for any rejected model calls so we can see why aggregation failed
  const failures = settled
    .map((s, idx) => ({ s, model: models[idx] }))
    .filter(item => item.s.status === 'rejected')
    .map(item => {
      const reason = item.s.reason;
      const status = reason?.status || reason?.response?.status || null;
      const data = reason?.data || reason?.response?.data || reason?.message || null;
      return { model: item.model, status, data, message: reason?.message };
    });

  if (failures.length) {
    console.warn('OpenRouter aggregate - some models failed:', failures);
    
    // Log detailed failure reasons for debugging
    failures.forEach(f => {
      console.error(`Model ${f.model} failed:`, {
        status: f.status,
        message: f.message,
        data: typeof f.data === 'string' ? f.data.substring(0, 500) : f.data
      });
    });
  }

  // Blacklist models that returned client errors to avoid repeated 4xx failures
  for (const f of failures) {
    if (f.status && f.status >= 400 && f.status < 500) {
      modelBlacklist.set(f.model, Date.now());
      console.info(`Blacklisting model=${f.model} for ${BLACKLIST_TTL_MS}ms due to client error status=${f.status}`);
    }
  }
  return settled
    .filter(r => r.status === 'fulfilled' && r.value?.text)
    .map(r => r.value); // [{model, text}]
}

/**
 * Generate resource suggestions for a skill
 */
async function generateResourceSuggestions(skillName, skillDescription) {
  const prompt = `You are an expert learning resource curator. For the skill "${skillName}" with description "${skillDescription}", suggest exactly 5 high-quality learning resources.

Return ONLY a valid JSON array with exactly 5 resources in this format, no other text:
[
  {
    "title": "Resource Title",
    "url": "https://example.com",
    "type": "YouTube|Udemy|Coursera|Blog|Documentation|Other",
    "description": "Brief description of what you'll learn"
  }
]

Make sure:
- URLs are real and working
- Mix of different resource types
- Focus on official/well-known resources
- Descriptions are concise and helpful`;

  try {
    const response = await callModel(prompt);
    if (!response || !response.text) {
      throw new Error('No response from AI model');
    }

    // Parse JSON from response
    const jsonMatch = response.text.match(/\[[\s\S]*\]/);
    if (!jsonMatch) {
      throw new Error('Could not parse JSON from response');
    }

    const resources = JSON.parse(jsonMatch[0]);
    return resources.slice(0, 5); // Ensure exactly 5
  } catch (error) {
    console.error('Error generating resource suggestions:', error.message);
    // Return empty array if generation fails
    return [];
  }
}

// ─── Fast models for resume — speed over depth ───────────────────
const RESUME_FAST_MODELS = [
  'anthropic/claude-3-haiku',
  'openai/gpt-4o-mini',
  'meta-llama/llama-3.2-3b-instruct',
];

/**
 * Build a prompt for different resume suggestion types.
 * Returns { system, user } message pair.
 */
function buildResumePrompt(type, context) {
  const prompts = {
    summary: {
      system: 'You are an expert resume writer. Return only the requested text, no commentary, no markdown.',
      user: `Write a 2-3 sentence ATS-friendly professional summary for a resume.
Name: ${context.name || 'the candidate'}
Role / Target Position: ${context.role || 'Software Engineer'}
Key Skills: ${(context.skills || []).slice(0, 10).join(', ') || 'not specified'}
Experience count: ${context.experienceCount || 0} positions

Requirements:
- Use strong action words
- Mention the target role
- Mention 2-3 key skills
- Keep it under 60 words
- Return ONLY the summary text, no labels or headings`
    },

    bullets: {
      system: 'You are an expert resume writer. Return ONLY a valid JSON array of strings, no markdown, no extra text.',
      user: `Generate 4 strong resume bullet points for this work experience.
Role: ${context.role || 'Engineer'}
Company: ${context.company || 'the company'}
Tech / Tools used: ${context.techStack || 'not specified'}

Requirements:
- Start each bullet with a strong past-tense action verb (Built, Led, Improved, Designed, etc.)
- Include a measurable achievement where possible
- Keep each bullet under 20 words
- Return ONLY a JSON array like: ["Bullet one.", "Bullet two.", "Bullet three.", "Bullet four."]`
    },

    skills: {
      system: 'You are an expert career coach. Return ONLY a valid JSON array of skill name strings, no markdown, no extra text.',
      user: `Suggest 8 highly relevant technical and professional skills to add to a resume.
Target Role: ${context.role || 'Software Engineer'}
Already listed skills: ${(context.existingSkills || []).join(', ') || 'none'}

Requirements:
- Mix of technical skills, tools, and soft skills
- Do NOT repeat any already listed skills
- Keep each skill name short (1-3 words)
- Return ONLY a JSON array like: ["Skill 1", "Skill 2", ...]`
    },

    projectDescription: {
      system: 'You are an expert resume writer. Return only the requested text, no commentary, no markdown.',
      user: `Write a concise 1-2 sentence project description for a resume.
Project Name: ${context.projectName || 'the project'}
Tech Stack: ${context.techStack || 'not specified'}

Requirements:
- Mention what the project does
- Mention the tech stack
- Use past or present tense
- Keep it under 35 words
- Return ONLY the description text`
    }
  };

  const chosen = prompts[type];
  if (!chosen) throw new Error(`Unknown suggestion type: ${type}`);
  return [
    { role: 'system', content: chosen.system },
    { role: 'user', content: chosen.user },
  ];
}

/**
 * Generate AI suggestions for a resume section.
 * Uses a multi-model race — first successful response wins.
 *
 * @param {'summary'|'bullets'|'skills'|'projectDescription'} type
 * @param {Object} context - Section-specific context data
 * @returns {Promise<string|string[]>} — string for summary/projectDescription, string[] for bullets/skills
 */
async function generateResumeSuggestion(type, context) {
  const messages = buildResumePrompt(type, context);

  // Race: send to all fast models simultaneously, take the first success
  const racePromises = RESUME_FAST_MODELS.map(model =>
    callModel(model, messages, 25000, { maxRetries: 1 })
  );

  let rawText;
  try {
    rawText = await Promise.any(racePromises);
  } catch (aggregateError) {
    // All models failed — try primary model with longer timeout as last resort
    console.warn('Resume AI race failed, trying primary model fallback...');
    rawText = await callModel(MODEL_POOL[0], messages, 40000, { maxRetries: 2 });
  }

  if (!rawText || !rawText.trim()) {
    throw new Error('AI returned empty response');
  }

  // For array types, parse JSON
  if (type === 'bullets' || type === 'skills') {
    const jsonMatch = rawText.match(/\[[\s\S]*\]/);
    if (!jsonMatch) {
      // Fallback: try splitting by newlines if JSON parse fails
      const lines = rawText
        .split('\n')
        .map(l => l.replace(/^[-•*\d.)\s]+/, '').trim())
        .filter(l => l.length > 2);
      if (lines.length > 0) return lines;
      throw new Error('Could not parse array from AI response');
    }
    return JSON.parse(jsonMatch[0]);
  }

  // For string types, strip any surrounding quotes and return
  return rawText.trim().replace(/^["']|["']$/g, '');
}

/**
 * Generate a 10-question quiz for a skill (mix of MCQ and True/False).
 * Uses the same multi-model race as resume suggestions — first success wins.
 * Returns array of question objects with correct answers included.
 */
async function generateSkillQuiz(skillName, skillDescription) {
  const messages = [
    {
      role: 'system',
      content: 'You are an expert quiz generator. Return ONLY a valid JSON array of exactly 10 quiz questions. No markdown, no code fences, no extra text.'
    },
    {
      role: 'user',
      content: `Generate a 10-question quiz to assess knowledge of "${skillName}".
Skill description: ${skillDescription}

Create exactly 7 multiple-choice questions and 3 True/False questions.
Return ONLY a JSON array in this exact format:
[
  {
    "type": "mcq",
    "question": "Question text here?",
    "options": ["Option A", "Option B", "Option C", "Option D"],
    "correctIndex": 0
  },
  {
    "type": "tf",
    "question": "Statement to evaluate as true or false?",
    "options": ["True", "False"],
    "correctIndex": 0
  }
]

Rules:
- type is "mcq" for multiple choice, "tf" for true/false
- correctIndex is the 0-based index of the correct option
- MCQ questions must have exactly 4 options
- TF questions must have exactly 2 options: ["True", "False"]
- Questions should test conceptual and practical knowledge of ${skillName}
- Difficulty: beginner to intermediate
- No ambiguous or trick questions`
    }
  ];

  // Race all fast models — first successful response wins
  const racePromises = RESUME_FAST_MODELS.map(model =>
    callModel(model, messages, 30000, { maxRetries: 1 })
  );

  let rawText;
  try {
    rawText = await Promise.any(racePromises);
  } catch {
    // All fast models failed — fall back to primary model with longer timeout
    console.warn('Quiz AI race failed, trying primary model fallback...');
    rawText = await callModel(MODEL_POOL[0], messages, 45000, { maxRetries: 2 });
  }

  if (!rawText || !rawText.trim()) {
    throw new Error('AI returned empty response for quiz generation');
  }

  const jsonMatch = rawText.match(/\[[\s\S]*\]/);
  if (!jsonMatch) {
    throw new Error('Could not parse quiz questions from AI response');
  }

  const questions = JSON.parse(jsonMatch[0]);
  return questions.slice(0, 10);
}

module.exports = {
  generateRoadmapSingle,
  generateRoadmapAggregate,
  generateResourceSuggestions,
  generateResumeSuggestion,
  generateSkillQuiz,
  MODEL_POOL
};
