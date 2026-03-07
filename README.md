# Careerly

![Careerly Banner](careerly_app/banner.png)

An AI-powered career roadmap platform. Careerly generates personalized, stage-by-stage learning roadmaps based on your career goals, current skills, and available time — then helps you track progress, build resumes, and discover learning resources.

## Repository Structure

```
Careerly-Project/
├── backend/          # Node.js / Express REST API
└── careerly_app/     # Flutter mobile app
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| Mobile App | Flutter (Dart) |
| Backend API | Node.js, Express.js 5 |
| Database | MongoDB Atlas (Mongoose) |
| AI | OpenRouter — Claude 3.5, Gemini 1.5, Llama 3.1 |
| Auth | JWT + bcrypt |
| Video Resources | YouTube Data API v3 |

---

## Features

- **AI Roadmap Generation** — Multi-model AI generates personalized career paths with stages, skills, estimated hours, and project suggestions
- **Visual Roadmap Tree** — Interactive graph view of your learning path
- **Skill Progress Tracking** — Mark skills complete, track weekly hours
- **Skill Quizzes** — AI-generated knowledge checks per skill
- **Resume Builder** — Create, edit, and export resumes as PDF; import from existing PDF
- **YouTube Resources** — Curated video recommendations per skill
- **Local Notifications** — Learning reminders and milestone alerts
- **Dark / Light Theme** — Persistent user preference
- **Secure Auth** — JWT-based login and session management

---

## Screenshots

<table>
  <tr>
    <td align="center"><b>Splash</b></td>
    <td align="center"><b>Login</b></td>
    <td align="center"><b>Register</b></td>
    <td align="center"><b>Dashboard</b></td>
  </tr>
  <tr>
    <td><img src="careerly_app/assets/screenshots/flutter_00.png" width="170"/></td>
    <td><img src="careerly_app/assets/screenshots/flutter_01.png" width="170"/></td>
    <td><img src="careerly_app/assets/screenshots/flutter_02.png" width="170"/></td>
    <td><img src="careerly_app/assets/screenshots/flutter_03.png" width="170"/></td>
  </tr>
  <tr>
    <td align="center"><b>Profile</b></td>
    <td align="center"><b>Settings</b></td>
    <td align="center"><b>My Resumes</b></td>
    <td align="center"><b>Roadmap Overview</b></td>
  </tr>
  <tr>
    <td><img src="careerly_app/assets/screenshots/flutter_04.png" width="170"/></td>
    <td><img src="careerly_app/assets/screenshots/flutter_05.png" width="170"/></td>
    <td><img src="careerly_app/assets/screenshots/flutter_06.png" width="170"/></td>
    <td><img src="careerly_app/assets/screenshots/flutter_07.png" width="170"/></td>
  </tr>
  <tr>
    <td align="center"><b>Roadmap Stages</b></td>
    <td align="center"><b>Skill Detail</b></td>
    <td align="center"><b>YouTube Resources</b></td>
    <td align="center"><b>Skill Quiz</b></td>
  </tr>
  <tr>
    <td><img src="careerly_app/assets/screenshots/flutter_08.png" width="170"/></td>
    <td><img src="careerly_app/assets/screenshots/flutter_09.png" width="170"/></td>
    <td><img src="careerly_app/assets/screenshots/flutter_10.png" width="170"/></td>
    <td><img src="careerly_app/assets/screenshots/flutter_11.png" width="170"/></td>
  </tr>
  <tr>
    <td align="center"><b>Quiz Results</b></td>
    <td></td>
    <td></td>
    <td></td>
  </tr>
  <tr>
    <td><img src="careerly_app/assets/screenshots/flutter_12.png" width="170"/></td>
    <td></td>
    <td></td>
    <td></td>
  </tr>
</table>

---

## Getting Started

Both services must be running for the app to work. Start the backend first, then configure and run the Flutter app.

### 1. Backend

```bash
cd backend
npm install
cp .env.example .env   # fill in your credentials
npm run dev
```

See [backend/README.md](./backend/README.md) for full setup, environment variables, and API documentation.

### 2. Flutter App

```bash
cd careerly_app
flutter pub get
cp .env.example .env   # set BACKEND_HOST to your machine's local IP
flutter run
```

See [careerly_app/README.md](./careerly_app/README.md) for full setup, platform-specific connection notes, and build instructions.

---

## Environment Configuration

### Backend — `backend/.env`

```env
PORT=8000
MONGO_URI=mongodb+srv://user:password@cluster.mongodb.net/dbname
OPENROUTER_API_KEY=sk-or-v1-...
JWT_SECRET=your-secret-key
YOUTUBE_API_KEY=your-youtube-key
```

### Flutter App — `careerly_app/.env`

```env
BACKEND_HOST=192.168.x.x   # your machine's local IP
BACKEND_PORT=8000
```

Neither `.env` file is committed. Copy from the respective `.env.example` templates.

---

## Project Docs

| Document | Description |
|---|---|
| [backend/README.md](./backend/README.md) | API setup, env vars, endpoints, architecture |
| [careerly_app/README.md](./careerly_app/README.md) | Flutter setup, `.env` config, build instructions |
