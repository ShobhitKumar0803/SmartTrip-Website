# SmartTrip(Website)

AI-powered weather intelligence, seasonal suitability scoring, and itinerary planning platform for India — uniting a responsive Next.js web application, Node.js/Express API, Python Scikit-learn + Pandas ML pipeline, FastAPI weather-aware media service, and the existing Flutter/Dart mobile app.

Figma Make Reference: https://www.figma.com/make/eV3G8sOgtcofHRkix2DZCd/SmartTrip-India?t=5DH5t23eDrNXvBu9-0  
Live Firebase Hosting: https://smarttrip-india-2026.web.app

## Architecture & Tech Stack

| Layer | Directory | Technology | Purpose |
| --- | --- | --- | --- |
| Web Frontend | `web/` | Next.js (App Router), React, TypeScript, Tailwind CSS | Responsive UI (390px mobile, 768px tablet, 1440px+ desktop) exported to `web/out/` |
| Backend API | `server/` | Node.js, Express.js, TypeScript, Zod, Helmet, Rate Limit | Typed REST routes, ML bridge, weather image proxy, server-side Gemini API proxy |
| ML Pipeline | `ml_pipeline/` | Python, Scikit-learn (`MinMaxScaler`), Pandas, Joblib | 5-year Open-Meteo climatology scoring across 252 Indian districts & 27 states/UTs |
| Image API | `image_api/` | Python, FastAPI, Pillow | Weather-aware seasonal imagery (`https://smarttrip-india-image-api.onrender.com`) + `photo_cache.json` |
| Mobile App | `lib/`, `android/`, `ios/` | Flutter, Dart, Firebase Core/Auth/Firestore/AI | Native mobile app sharing data contracts, Firestore schema, and `/flutter-web` parity |
| Auth, DB & Maps | Root configs | Firebase Auth, Cloud Firestore (`firestore.rules`), Google Maps JS API | Owner-only `users/{uid}` sync, read-only `destinations`/`districts`, offline SVG map fallback |
| Hosting | Root configs | Firebase Hosting (`firebase.json`, `.firebaserc`), Vercel (`vercel.json`) | Static web hosting on Firebase (`smarttrip-india-2026`) and optional Vercel build config |

## Core Web Views & Parity

- **Explore (`/`)**: Search 11 curated destinations + 252 Indian districts, category chips, `Jan`–`Dec` month switcher, lazy/cached weather-aware imagery, `Live`/`Cached`/`Fallback`/`Demo` badges, and Retry banner.
- **Compare (`/compare`)**: Side-by-side 2–3 destination comparison synced with the active month selector and suitability highlights.
- **AI Planner (`/planner`)**:
  - **AI Chat**: Travel copilot with quick prompts, weather reasoning, clickable destination cards, voice input, and deterministic offline fallback.
  - **Build Itinerary**: Day-by-day schedule generator defaulting to Manali (`Oct`, `22°C`, `92/100`) consistent with Explore and AI Chat.
- **Destination Detail (`/destinations/[id]`) & Map (`/map`)**: Suitability ring, 4-metric breakdown, interactive 12-month historical chart, 7-day sample forecast, festivals, travel advisories, and Google Maps integration with offline India SVG map fallback.
- **Saved (`/saved`) & Profile (`/profile`)**: Saved places, planned trips with editable notes, `°C`/`°F` unit toggle, Firebase Auth sign-in/sync, and `/flutter-web` parity reference.

## Local Development

### 1. Web (`web/`)
```bash
cd web
cp .env.example .env.local
npm install
npm run dev
```

### 2. Express API (`server/`)
```bash
cd server
cp .env.example .env
npm install
npm run dev
```
Key endpoints:
- `GET /api/health`
- `GET /api/destinations?q=&category=&month=`
- `GET /api/destinations/:id`
- `GET / POST /api/predict`
- `GET /api/photos/batch?items=...`
- `POST /api/ai/chat`
- `POST /api/ai/itinerary`

### 3. Python ML & Image API (`ml_pipeline/`, `image_api/`)
```bash
python ml_pipeline/test_scorer.py --verify-only
python ml_pipeline/predict_bridge.py --district district_madhya-pradesh-bhopal --month Nov
```

## Verification Commands

```bash
cd web && npm run typecheck && npm run lint && npm test && npm run build
cd server && npm run typecheck && npm test && npm run build
python ml_pipeline/test_scorer.py --verify-only
flutter analyze --no-pub && flutter test --no-pub
```

## Deployment

### Firebase Hosting (`smarttrip-india-2026`)
```bash
cd web && npm run build
cd .. && firebase deploy --only hosting --project smarttrip-india-2026 --non-interactive
```

### Express Backend (`server/` on Render / Node Host)
Set these environment variables on your server host:
- `PORT=4000`
- `CORS_ORIGIN=https://smarttrip-india-2026.web.app,https://smarttrip-india-2026.firebaseapp.com`
- `GEMINI_API_KEY=<your-server-side-gemini-key>`
- `GEMINI_MODEL=gemini-2.5-flash`
- `IMAGE_API_BASE_URL=https://smarttrip-india-image-api.onrender.com`

Then rebuild `web/` with `NEXT_PUBLIC_API_BASE_URL=<deployed-server-url>` and redeploy Firebase Hosting.

## Security & Git Hygiene

Never commit `.env`, `.env.local`, `*firebase-adminsdk*.json`, `service-account*.json`, `android/key.properties`, `*.jks`, or `*.keystore`.
