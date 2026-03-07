const express = require('express');
const mongoose = require('mongoose');
const dotenv = require('dotenv');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const fileUpload = require('express-fileupload');

dotenv.config();

// Import routes
const authRoutes = require('./routes/auth');
const roadmapRoutes = require('./routes/roadmap');
const userRoutes = require('./routes/user');
const resumeRoutes = require('./routes/resume');

// Import middleware
const { errorHandler, notFoundHandler } = require('./middleware/errorHandler');

const app = express();

// Security & Logging Middleware
app.use(helmet());
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));
app.use(fileUpload({
  limits: { fileSize: 5 * 1024 * 1024 }, // 5MB limit
  abortOnLimit: true,
  responseOnLimit: 'File is too large'
}));

// Morgan logging (only in development)
if (process.env.NODE_ENV !== 'production') {
  app.use(morgan('dev'));
} else {
  app.use(morgan('combined'));
}

// MongoDB Connection with Retry Logic
const MONGO = process.env.MONGO_URI;
if (!MONGO) {
  console.error('❌ MONGO_URI not set in .env');
  process.exit(1);
}

let connectionAttempts = 0;
const maxConnectionAttempts = 5;

const connectToMongo = async () => {
  try {
    await mongoose.connect(MONGO, { 
      tls: true,
      retryWrites: true,
      w: 'majority',
      maxPoolSize: 10,
      minPoolSize: 2,
      serverSelectionTimeoutMS: 15000,
      socketTimeoutMS: 45000,
      family: 4,
      connectTimeoutMS: 15000
    });
    console.log('✅ MongoDB connected successfully');
    connectionAttempts = 0; // Reset on successful connection
  } catch (err) {
    connectionAttempts++;
    console.error(`❌ MongoDB connection error (attempt ${connectionAttempts}/${maxConnectionAttempts}):`, err.message);
    
    if (connectionAttempts < maxConnectionAttempts) {
      const delayMs = Math.min(1000 * Math.pow(2, connectionAttempts - 1), 10000);
      console.log(`⏳ Retrying connection in ${delayMs}ms...`);
      setTimeout(connectToMongo, delayMs);
    } else {
      console.error('❌ Max connection attempts reached. Exiting...');
      process.exit(1);
    }
  }
};

connectToMongo();

// Health check endpoint
app.get('/', (req, res) => {
  res.json({
    message: 'AI Career Roadmap Builder - Backend API',
    version: '1.0.0',
    status: 'running',
    endpoints: {
      auth: '/api/auth (POST /register, POST /login)',
      roadmaps: '/api/roadmaps (GET /mine, POST /generate, GET /:id, PATCH /:id/skills/:skillId, DELETE /:id, GET /:id/progress)',
      user: '/api/user (GET /profile, PATCH /profile, GET /stats)'
    }
  });
});

// API Routes
app.use('/api/auth', authRoutes);
app.use('/api/roadmaps', roadmapRoutes);
app.use('/api/user', userRoutes);
app.use('/api/resume', resumeRoutes);

// 404 Handler
app.use(notFoundHandler);

// Global Error Handler
app.use(errorHandler);

// Start Server
const PORT = process.env.PORT || 5000;
const server = app.listen(PORT, () => {
  console.log(`🚀 Server running on port ${PORT}`);
  console.log(`📍 Environment: ${process.env.NODE_ENV || 'development'}`);
  console.log(`📡 API Base URL: http://localhost:${PORT}`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM signal received: closing HTTP server');
  server.close(() => {
    console.log('HTTP server closed');
    mongoose.connection.close(false, () => {
      console.log('MongoDB connection closed');
      process.exit(0);
    });
  });
});

module.exports = app;
