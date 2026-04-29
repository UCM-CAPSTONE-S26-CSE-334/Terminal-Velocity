<div align="center">

# Terminal Velocity

A mobile-only Roblox physics game where the player controls a rolling ball using their phone's gyroscope and a touch slider to navigate through levels. Each level presents a real kinematics problem — displacement, projectile motion, or free fall — that the player must solve before the path opens. An AI tutor provides hints or a fully worked example with different numbers if the player gets stuck.

**Play on Roblox:** [Terminal Velocity](https://www.roblox.com/games/131767202732685/Terminal-Velocity)

</div>

## Overview

**Problem:** Physics concepts like kinematics are abstract and hard to connect to real experience. Textbook problems feel disconnected from anything physical.

**Motivation:** By making the player *be* the physics object — a ball subject to real acceleration and turning — the game creates a direct connection between solving the equation and feeling the result. Getting the answer right is what lets the ball move forward.

### Goals

- Teach introductory kinematics (displacement, projectile motion, free fall) through active problem solving embedded in gameplay
- Use the phone's gyroscope and a touch slider to make movement feel physical and intuitive
- Provide an AI tutor that can give nudges without giving the answer away, or walk through a fully solved parallel example

### Features

**Gameplay**
- [x] Gyroscope steering — tilt the phone left/right to steer the ball; includes deadzone, curve smoothing, and a calibration step
- [x] Touch slider acceleration — vertical drag slider controls forward/backward thrust with a capped max speed of 70 studs/s
- [x] Physics-based movement — `BodyVelocity` and `BodyGyro` constraints drive the ball; `AutoRotate` disabled so the game fully owns rotation
- [x] Player turned into a ball on spawn — character body parts hidden/removed, a visible ball part welded to the `HumanoidRootPart`

**Levels**
- [x] 4 levels: 3 kinematics problems + 1 freeplay race track
- [x] In-game level card UI — shows the problem text, a numeric input field, and a submit button with a dim overlay
- [x] Answer validation — the player's typed answer is compared to the correct value server-side; correct answer unlocks progression
- [x] Freeplay level — no problem required, just navigate the ramps

**AI Tutor**
- [x] Two help modes: minor hints (equations listed, no values substituted) or a fully worked example with different numbers
- [x] AI request routed through the Roblox server → external Node.js backend via `HttpService:GetAsync` to keep the API key off the client
- [x] Scrollable in-game AI help window with Get Hints, Get Example Solution, and Clear Text buttons
- [x] Rate limiting — 10 AI requests per minute per IP

**Data Persistence**
- [x] ProfileStore integration — player level progress saved and session-locked; GDPR-compliant `AddUserId` call
- [x] Studio vs. Live data separation — separate data stores for Roblox Studio testing and production

### Software Stack / Technologies Used

**Roblox (Game Client/Server)**
- Luau / Lua — all game scripts
- Rojo 7.6.1 — syncs the local `src/` file tree into Roblox Studio
- Aftman — cross-platform toolchain manager for Rojo
- ProfileStore — open-source Roblox data persistence library

**Backend (AI Server)**
- Node.js + Express 5 (ESM)
- OpenRouter API → GPT-4o-mini (AI hints and worked examples)
- `express-rate-limit` — IP-based rate limiting on the AI endpoint
- `levelData.json` — flat-file level database with problem text, correct answers, and relevant equations
- Deployed on Render at `https://s26-cse-334-1.onrender.com`

**Testing**
- Jest 29 + Supertest — tests in `test.app.js`
- `npm test` runs the full suite

## Quickstart

### Prerequisites

- Node.js 20+
- An [OpenRouter](https://openrouter.ai) API key
- Roblox Studio with [Aftman](https://github.com/LPGhatguy/aftman) installed (for editing the Roblox game)
- A mobile device with a gyroscope (required to play)

### Running the AI Backend Locally

1. Install dependencies:
   ```bash
   npm install
   ```
2. Create a `.env` file with your OpenRouter key:
   ```
   OPENROUTER_API_KEY=your_key_here
   ```
3. Start the server:
   ```bash
   npm start
   ```
4. The server runs on `http://localhost:3000`. Update `SERVER_URL` in `src/server/init.server.luau` if testing locally.

### Syncing to Roblox Studio (Rojo)

1. Install Aftman tools:
   ```bash
   aftman install
   ```
2. In the project root, start the Rojo server:
   ```bash
   rojo serve default.project.json
   ```
3. In Roblox Studio, connect via the Rojo plugin.

### Running Tests

```bash
npm test
```

### API Endpoints

| Method | Route | Description |
|--------|-------|-------------|
| `GET` | `/` | Health check — returns 200 |
| `GET` | `/api/aiHelper/:levelId/:promptId` | AI hint or worked example for a level (rate-limited) |

**`/api/aiHelper/:levelId/:promptId` behavior:**

| `promptId` | Response |
|------------|----------|
| `0` | Minor hints + relevant equations listed, no numbers substituted |
| `1` | Full step-by-step worked example with freshly invented numbers of the same problem type |

Returns `{ levelId, promptId, response: string }`. Returns 404 if level not found, 400 if level is freeplay or promptId is invalid.

## Structure

```
RobloxPhysicsBallGame/
├── src/
│   ├── server/
│   │   └── init.server.luau      — Server entry: ProfileStore setup, turns players into balls, wires AI RemoteFunction
│   ├── player/
│   │   └── startingPlayerScript.client.lua — Client entry point for player-specific setup
│   ├── character/
│   │   └── cameraLogicScript.client.lua    — Camera behavior for ball perspective
│   └── shared/
│       ├── ballMovement.luau      — Physics controller: BodyVelocity/BodyGyro, speed cap, force visualizer
│       ├── gyroscope.luau         — Phone gyroscope reader: deadzone, curve smoothing, calibration
│       ├── sliderInput.luau       — Touch/mouse vertical slider for acceleration control
│       ├── levelUiDisplay.luau    — In-game level card UI: problem text, answer input, submit button
│       ├── aiUiCreation.luau      — AI help window UI: scrollable response, Hints/Solution/Clear buttons
│       ├── levelData.luau         — Luau-side level data access
│       ├── uiCreation.luau        — General UI helpers (HUD, force visualizer)
│       ├── dataManager.luau       — ProfileStore profile registry (maps Player → profile)
│       ├── template.luau          — Default player data template for ProfileStore
│       └── ProfileStore.luau      — Open-source data persistence library
├── app.js                         — Express app factory: GET /, GET /api/aiHelper/:levelId/:promptId
├── server.js                      — HTTP server entry point
├── test.app.js                    — Jest + Supertest tests for the Express API
├── levelData.json                 — Level database (problem text, correct answers, equations, problem type)
├── default.project.json           — Rojo project definition (maps src/ into Roblox services)
├── aftman.toml                    — Aftman toolchain config (Rojo 7.6.1)
└── .env                           — OPENROUTER_API_KEY (not committed)
```

**Levels:**

| # | Title | Problem Type | Key Equation |
|---|-------|--------------|--------------|
| 1 | Level 1 — Kinematics | Displacement over time (solve for t) | `d = v₀t + ½at²` |
| 2 | Level 2 — Kinematics | Projectile horizontal range (solve for x) | `h = ½gt²`, `x = vₓt` |
| 3 | Freeplay Level 3 | Freeplay race track | — |
| 4 | Level 4 — Kinematics | Free fall time (solve for t) | `h = ½gt²` |

## Coding & Collaboration Conventions

- Use semantic commit messages (see `CONTRIBUTING.md` for full details).
- Open an Issue for every distinct unit of work (lab task, feature, bug, refactor, research).
- Create branches from `main` named after the Issue: `<type>/short-kebab` (e.g., `feat/scheduler-phase1`).
- Commit changes incrementally with semantic commit messages.
- Open a Pull Request early (draft) and link the Issue.
- Request peer review (if required) before merging.
- Squash merge or rebase to keep `main` linear (unless told otherwise).
