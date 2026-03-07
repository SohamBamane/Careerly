// routes/resume.js - Resume builder CRUD + PDF parsing
const express = require('express');
const router = express.Router();
const Resume = require('../models/resume');
const { authenticate } = require('../middleware/auth');
const { generateResumeSuggestion } = require('../services/openrouter');

// GET /api/resume/mine — list all resumes for authenticated user
router.get('/mine', authenticate, async (req, res) => {
  try {
    const resumes = await Resume.find({ userId: req.userId })
      .select('title personalInfo.name createdAt updatedAt')
      .sort({ updatedAt: -1 });
    res.json({ resumes });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// POST /api/resume — create a new resume
router.post('/', authenticate, async (req, res) => {
  try {
    const { title, personalInfo, summary, experience, education, skills, projects, certifications } = req.body;

    const resume = new Resume({
      userId: req.userId,
      title: title || 'My Resume',
      personalInfo: personalInfo || {},
      summary: summary || '',
      experience: experience || [],
      education: education || [],
      skills: skills || [],
      projects: projects || [],
      certifications: certifications || [],
    });

    await resume.save();
    res.status(201).json({ message: 'Resume created', resume });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// GET /api/resume/:id — get a single resume
router.get('/:id', authenticate, async (req, res) => {
  try {
    const resume = await Resume.findOne({ _id: req.params.id, userId: req.userId });
    if (!resume) {
      return res.status(404).json({ error: 'Resume not found' });
    }
    res.json({ resume });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// PUT /api/resume/:id — update a resume
router.put('/:id', authenticate, async (req, res) => {
  try {
    const resume = await Resume.findOne({ _id: req.params.id, userId: req.userId });
    if (!resume) {
      return res.status(404).json({ error: 'Resume not found' });
    }

    const { title, personalInfo, summary, experience, education, skills, projects, certifications } = req.body;

    if (title !== undefined) resume.title = title;
    if (personalInfo !== undefined) resume.personalInfo = personalInfo;
    if (summary !== undefined) resume.summary = summary;
    if (experience !== undefined) resume.experience = experience;
    if (education !== undefined) resume.education = education;
    if (skills !== undefined) resume.skills = skills;
    if (projects !== undefined) resume.projects = projects;
    if (certifications !== undefined) resume.certifications = certifications;

    await resume.save();
    res.json({ message: 'Resume updated', resume });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// DELETE /api/resume/:id — delete a resume
router.delete('/:id', authenticate, async (req, res) => {
  try {
    const result = await Resume.findOneAndDelete({ _id: req.params.id, userId: req.userId });
    if (!result) {
      return res.status(404).json({ error: 'Resume not found' });
    }
    res.json({ message: 'Resume deleted' });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// POST /api/resume/parse-pdf — accept uploaded PDF, return extracted text
router.post('/parse-pdf', authenticate, async (req, res) => {
  try {
    if (!req.files || !req.files.resume) {
      return res.status(400).json({ error: 'No PDF file uploaded. Use field name "resume".' });
    }

    const file = req.files.resume;

    // Mobile devices (iOS/Android) often send PDFs as application/octet-stream.
    // Accept by MIME type OR by file extension as fallback.
    const nameLower = (file.name || '').toLowerCase();
    const isPdf =
      file.mimetype === 'application/pdf' ||
      file.mimetype === 'application/octet-stream' ||
      nameLower.endsWith('.pdf');

    if (!isPdf) {
      return res.status(400).json({ error: 'Only PDF files are supported.' });
    }

    let pdfParse;
    try {
      pdfParse = require('pdf-parse');
    } catch (e) {
      return res.status(500).json({ error: 'PDF parsing library not installed. Run: npm install pdf-parse' });
    }

    const data = await pdfParse(file.data);
    const extractedText = (data.text || '').trim();

    if (!extractedText) {
      return res.status(422).json({
        error: 'No readable text found in this PDF. It may be a scanned image. Try building from scratch.',
      });
    }

    // Return raw text — the Flutter app will use this to pre-fill form fields
    res.json({ extractedText, pageCount: data.numpages });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// POST /api/resume/ai-suggest — AI-powered resume section suggestions
// Uses multi-model race (fastest model wins) via OpenRouter
router.post('/ai-suggest', authenticate, async (req, res) => {
  try {
    const { type, context } = req.body;

    const validTypes = ['summary', 'bullets', 'skills', 'projectDescription'];
    if (!type || !validTypes.includes(type)) {
      return res.status(400).json({
        error: `Invalid type. Must be one of: ${validTypes.join(', ')}`,
      });
    }

    if (!context || typeof context !== 'object') {
      return res.status(400).json({ error: 'context object is required' });
    }

    const result = await generateResumeSuggestion(type, context);
    res.json({ type, result });
  } catch (error) {
    console.error('Resume AI suggest error:', error.message);
    res.status(500).json({ error: 'AI suggestion failed: ' + error.message });
  }
});

module.exports = router;
