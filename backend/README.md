# 🎯 Careerly - AI Career Roadmap Builder Backend

A powerful AI-driven backend system that generates personalized career roadmaps using multiple AI models through OpenRouter API. Built with Node.js, Express, MongoDB, and integrated with Claude 3.5 Sonnet, Gemini 1.5 Pro and Llama 3.1 Sonar (Perplexity) via OpenRouter.

## ✨ Features

### Core Features
- 🤖 **Multi-Model AI Integration** - Aggregates responses from Claude 3.5 Sonnet, Gemini 1.5 Pro and Llama 3.1 Sonar (Perplexity)
- 📊 **Smart Skill Merging** - Combines AI outputs using similarity algorithms
- 📅 **Intelligent Scheduling** - Automatically distributes learning hours across weeks
- 📈 **Progress Tracking** - Track skill completion and learning hours
- 📝 **Resume Builder** - Create, edit, and manage resumes with AI suggestions
- 📄 **PDF Resume Parsing** - Extract information from uploaded PDF resumes
- 🎥 **YouTube Integration** - Curated video recommendations for each skill
- 🔐 **Secure Authentication** - JWT-based auth with bcrypt password hashing
- 📱 **RESTful API** - Clean, documented API endpoints
- ⚡ **Real-time Stats** - User and roadmap statistics
- 📁 **File Upload Support** - Handle resume uploads with 5MB limit

### AI Capabilities
- Career goal analysis
- Skill gap identification
- Personalized learning paths
- Project recommendations
- Timeline estimation
- Resume content suggestions
- Educational resource matching

## 🏗️ Architecture

```
careerly-backend/
├── middleware/          # Authentication & error handling
├── models/             # MongoDB schemas (User, Roadmap, Resume)
├── routes/             # API endpoints (auth, roadmap, user, resume)
├── services/           # OpenRouter AI integration & YouTube API
├── utils/              # Helper functions (parser, merge, scheduler)
├── migrate-roadmaps.js # Database migration script
├── server.js           # Main application entry
└── .env               # Environment configuration
```

## 🚀 Quick Start

### Prerequisites
- Node.js 16+ and npm
- MongoDB Atlas account (or local MongoDB)
- OpenRouter API key ([Get one here](https://openrouter.ai/))

### Installation

1. **Clone and navigate to backend**
```bash
cd Careerly-Project/backend
```

2. **Install dependencies**
```bash
npm install
```

3. **Configure environment**
Create a `.env` file:
```env
# Server Configuration
PORT=8000
NODE_ENV=development

# MongoDB Configuration
MONGO_URI=mongodb+srv://username:password@cluster.mongodb.net/database_name?retryWrites=true&w=majority

# OpenRouter AI Configuration
OPENROUTER_API_KEY=sk-or-v1-your-api-key-here
OPENROUTER_BASE=https://openrouter.ai/api/v1

# AI Settings
USE_AGGREGATE=true  # true = use multiple AI models, false = use single model

# JWT Authentication
JWT_SECRET=your-super-secret-jwt-key-at-least-32-characters-long

# YouTube API (Optional - for video recommendations)
YOUTUBE_API_KEY=your_youtube_api_key_here

# Optional: Logging
LOG_LEVEL=info

# Optional: Rate Limiting
RATE_LIMIT_WINDOW_MS=900000  # 15 minutes
RATE_LIMIT_MAX_REQUESTS=100

# Optional: CORS
CORS_ORIGIN=http://localhost:3000
```

4. **Start the server**
```bash
# Development mode with auto-reload
npm run dev

# Production mode
npm start
```

5. **Run database migrations (if needed)**
```bash
# One-time migration for existing roadmaps
node migrate-roadmaps.js
```

Server will run on `http://localhost:8000`

## 📚 API Documentation

See [API_DOCUMENTATION.md](./API_DOCUMENTATION.md) for complete endpoint documentation.

### Quick Reference

| Endpoint | Method | Auth | Description |
|----------|--------|------|-------------|
| `/api/auth/register` | POST | ❌ | Register new user |
| `/api/auth/login` | POST | ❌ | User login |
| `/api/user/profile` | GET | ✅ | Get user profile |
| `/api/user/profile` | PATCH | ✅ | Update profile |
| `/api/user/stats` | GET | ✅ | Get user statistics |
| `/api/roadmaps/generate` | POST | ✅ | Generate roadmap |
| `/api/roadmaps/mine` | GET | ✅ | List user's roadmaps |
| `/api/roadmaps/:id` | GET | ✅ | Get roadmap details |
| `/api/roadmaps/:id` | DELETE | ✅ | Delete roadmap |
| `/api/roadmaps/:id/progress` | GET | ✅ | Get progress stats |
| `/api/roadmaps/:id/skills/:skillId` | PATCH | ✅ | Update skill completion |
| `/api/resume/mine` | GET | ✅ | List user's resumes |
| `/api/resume` | POST | ✅ | Create new resume |
| `/api/resume/:id` | GET | ✅ | Get resume details |
| `/api/resume/:id` | PUT | ✅ | Update resume |
| `/api/resume/:id` | DELETE | ✅ | Delete resume |
| `/api/resume/parse` | POST | ✅ | Parse PDF resume |
| `/api/resume/:id/suggestions` | GET | ✅ | Get AI resume suggestions |

## 🤖 AI Models

The system uses OpenRouter to access multiple AI models:

| Model | Provider | Use Case |
|-------|----------|----------|
| Claude 3.5 Sonnet | Anthropic | Primary roadmap generation |
| Gemini 1.5 Pro | Google | Alternative perspective |
| Llama 3.1 Sonar | Perplexity | Research-enhanced responses |

### Single vs Aggregate Mode

**Single Mode** (`USE_AGGREGATE=false`)
- Uses one AI model (fastest)
- Good for testing and quick responses

**Aggregate Mode** (`USE_AGGREGATE=true`)
- Uses all 3 models in parallel
- Merges responses using smart algorithms
- More comprehensive and balanced roadmaps
- Recommended for production

## 🔧 Configuration

### Environment Variables

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `PORT` | No | 8000 | Server port |
| `NODE_ENV` | No | development | Environment mode |
| `MONGO_URI` | Yes | - | MongoDB connection string |
| `OPENROUTER_API_KEY` | Yes | - | OpenRouter API key |
| `OPENROUTER_BASE` | No | openrouter.ai/api/v1 | API base URL |
| `USE_AGGREGATE` | No | true | Use multi-model aggregation |
| `JWT_SECRET` | Yes | - | Secret for JWT tokens |
| `YOUTUBE_API_KEY` | No | - | YouTube Data API key for video recommendations |
| `LOG_LEVEL` | No | info | Logging level |
| `RATE_LIMIT_WINDOW_MS` | No | 900000 | Rate limit window (15 min) |
| `RATE_LIMIT_MAX_REQUESTS` | No | 100 | Max requests per window |
| `CORS_ORIGIN` | No | * | CORS allowed origins |

### MongoDB Schema

**User Schema:**
```javascript
{
  name: String,
  email: String (unique),
  passwordHash: String,
  profile: {
    careerGoal: String,
    priorSkills: [String],
    weeklyHours: Number,
    timelineMonths: Number
  }
}
```

**Roadmap Schema:**
```javascript
{
  user: ObjectId (ref: User),
  careerGoal: String,
  stages: [{
    title: String,
    estimated_weeks: Number,
    skills: [{
      name: String,
      description: String,
      estimated_hours: Number,
      project: String,
      completed: Boolean
    }]
  }],
  schedule: Object,
  meta: {
    createdAt: Date,
    updatedAt: Date,
    weeklyHours: Number,
    timelineMonths: Number,
    priorSkills: [String]
  }
}
```

**Resume Schema:**
```javascript
{
  userId: ObjectId (ref: User),
  title: String,
  personalInfo: {
    name: String,
    role: String,
    email: String,
    phone: String,
    location: String,
    linkedin: String,
    github: String
  },
  summary: String,
  experience: [{
    company: String,
    role: String,
    startDate: String,
    endDate: String,
    current: Boolean,
    bullets: [String]
  }],
  education: [{
    institution: String,
    degree: String,
    field: String,
    startYear: String,
    endYear: String,
    gpa: String
  }],
  skills: [String],
  projects: [{
    name: String,
    description: String,
    techStack: String,
    link: String
  }],
  certifications: [{
    name: String,
    issuer: String,
    date: String
  }]
}
```

## 🧪 Testing

### Using cURL

**Register a user:**
```bash
curl -X POST http://localhost:8000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "password": "password123"
  }'
```

**Generate a roadmap:**
```bash
curl -X POST http://localhost:8000/api/roadmaps/generate \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "careerGoal": "Full Stack Developer",
    "priorSkills": ["JavaScript", "HTML"],
    "weeklyHours": 15,
    "timelineMonths": 6
  }'
```

**Create a resume:**
```bash
curl -X POST http://localhost:8000/api/resume \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "title": "Software Developer Resume",
    "personalInfo": {
      "name": "John Doe",
      "email": "john@example.com",
      "role": "Full Stack Developer"
    },
    "summary": "Experienced developer with 3+ years in web technologies"
  }'
```

### Using Postman

1. Import the API endpoints
2. Set `Authorization` header with Bearer token
3. Configure base URL as `http://localhost:8000`
4. Test all endpoints with sample data

## 🔐 Security Features

- **JWT Authentication** - Secure token-based auth
- **Password Hashing** - Bcrypt with salt rounds
- **Helmet.js** - Security headers
- **CORS** - Configurable cross-origin requests
- **Input Validation** - Joi schema validation
- **Error Handling** - Centralized error management
- **Rate Limiting** - (Ready to implement)

## 📊 Key Algorithms

### 1. Skill Similarity Matching
Uses Jaccard similarity to merge similar skills from different AI models:
```javascript
similarity = intersection / union
threshold = 0.6
```

### 2. Skill Ranking
Ranks skills by:
- Number of AI models that recommended it
- Total estimated hours
- Stage placement

### 3. Schedule Generation
Greedy algorithm that:
- Distributes skills across weeks
- Respects weekly hour limits
- Handles skill overflow

## 🛠️ Tech Stack

- **Runtime**: Node.js 16+
- **Framework**: Express.js 5
- **Database**: MongoDB with Mongoose ODM
- **Authentication**: JWT + Bcrypt
- **Validation**: Joi
- **AI API**: OpenRouter (Claude 3.5 Sonnet, Gemini 1.5 Pro, Llama 3.1 Sonar (Perplexity))
- **Video API**: YouTube Data API v3
- **File Handling**: Express-fileupload, PDF-parse
- **Security**: Helmet.js
- **Logging**: Morgan
- **Dev Tools**: Nodemon, Mermaid CLI

## 📦 Dependencies

```json
{
  "dependencies": {
    "axios": "^1.12.2",
    "bcrypt": "^6.0.0",
    "cors": "^2.8.5",
    "dotenv": "^17.2.3",
    "express": "^5.1.0",
    "express-fileupload": "^1.5.2",
    "helmet": "^8.1.0",
    "joi": "^18.0.1",
    "jsonwebtoken": "^9.0.2",
    "mongodb": "^6.20.0",
    "mongoose": "^8.19.0",
    "morgan": "^1.10.1",
    "pdf-parse": "^1.1.1"
  },
  "devDependencies": {
    "@mermaid-js/mermaid-cli": "^11.12.0",
    "nodemon": "^3.1.10"
  }
}
```

## 🚧 Future Enhancements

- [ ] Rate limiting implementation (configurations ready)
- [ ] Redis caching for roadmaps and resumes
- [ ] WebSocket support for real-time updates
- [ ] Email notifications for roadmap milestones

- [ ] Resume templates and themes
- [ ] Social sharing features
- [ ] Admin dashboard
- [ ] Analytics and insights dashboard
- [ ] Collaborative roadmaps
- [ ] Integration with job boards

- [ ] Certificate generation
- [ ] Mobile app API optimization
- [ ] Advanced AI filtering and personalization
- [ ] Integration with LinkedIn API
- [ ] Interactive roadmap visualizations

## 🐛 Troubleshooting

### Common Issues

**MongoDB Connection Failed**
- Check MONGO_URI format
- Verify network access in MongoDB Atlas
- Ensure IP whitelist is configured

**OpenRouter API Errors**
- Verify API key is correct
- Check credit balance on OpenRouter
- Review rate limits

**JWT Token Invalid**
- Ensure JWT_SECRET is set
- Check token expiration (7 days)
- Verify Authorization header format

**YouTube API Issues**
- Ensure YOUTUBE_API_KEY is set (optional feature)
- Check YouTube Data API v3 quota limits
- Verify API key permissions

**File Upload Problems**
- Check file size (max 5MB)
- Ensure proper Content-Type headers
- Verify express-fileupload middleware is loaded

**Database Migration Issues**
- Run migration script: `node migrate-roadmaps.js`
- Check for schema compatibility
- Verify database permissions

## 📝 Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Make your changes with proper tests
4. Update documentation as needed
5. Submit a pull request

### Development Setup
```bash
# Install dependencies
npm install

# Copy environment template
cp .env.example .env

# Run database migrations (if needed)
node migrate-roadmaps.js

# Start development server
npm run dev
```

## 📄 License

MIT License - See LICENSE file for details

## 👥 Authors

- Development Team - Careerly Project

## 🙏 Acknowledgments

- OpenRouter for AI API access
- Anthropic Claude for intelligent responses
- Google Gemini for diverse AI perspectives
- Perplexity AI for research-enhanced responses
- YouTube Data API for educational content curation
- MongoDB for database solutions
- Express.js community

---

**Need Help?** Open an issue or check the troubleshooting section above

**API Documentation:** See [API_DOCUMENTATION.md](./API_DOCUMENTATION.md)

**Project Status:** Active Development
