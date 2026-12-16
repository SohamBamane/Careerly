# Careerly

![Careerly Banner](careerly_app/banner.png)

An AI-powered career roadmap platform. Careerly generates personalized, stage-by-stage learning roadmaps based on your career goals, current skills, and available time — then helps you track progress, build resumes, and discover learning resources.

📄 Published: “Careerly AI Career Roadmap Builder”, IRJMETS, Vol. 08, Issue 03, March 2026.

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
| AI | OpenRouter — Claude 3.5 Sonnet, Gemini 1.5 Pro, Llama 3.1 Sonar (Perplexity) |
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
</table>

---

## Getting Started

### Backend

See [`backend/README.md`](backend/README.md) for API setup and documentation.

### Flutter App

See [`careerly_app/README.md`](careerly_app/README.md) for app setup and build instructions.
