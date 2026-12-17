# FishFarm

[![CI](https://github.com/MohamedAmineTB/FishFarmFinaleForm/actions/workflows/ci.yml/badge.svg)](https://github.com/MohamedAmineTB/FishFarmFinaleForm/actions/workflows/ci.yml)

**Smart water · smarter farming.** Real-time water-quality monitoring, alerts and decision support for fish farms.

**[▶ Live demo](https://fishfarm-aq15.onrender.com)** · [Watch the video](https://github.com/MohamedAmineTB/FishFarmFinaleForm/raw/main/docs/fishfarm-video.mp4) · [Run it locally](#run-it-locally)

<p align="center">
  <a href="https://github.com/MohamedAmineTB/FishFarmFinaleForm/raw/main/docs/fishfarm-video.mp4">
    <img src="docs/fishfarm-video-poster.jpg" alt="FishFarm video: every basin, every 6 seconds. Click to play." width="300">
  </a>
  <br>
  <sub>42-second tour. Click the image to play the video.</sub>
</p>

## What is FishFarm?

FishFarm is a web application for fish farms. It watches the water in every basin around the clock, warns the right
person when something goes wrong, predicts night-time oxygen drops before they happen, and keeps the team, the tasks
and the money of the farm in one place.

It is a complete product, not a mock-up. Readings flow from a sensor simulator through a data pipeline into
PostgreSQL, where a database trigger raises the alerts. A FastAPI back end serves a React front end and pushes every
change to open screens instantly over WebSockets.

## The problem

Fish can't tell you when the water goes bad. Dissolved oxygen in particular falls overnight, when nobody is watching,
and a single bad night can kill a basin's stock. Most small and mid-sized farms still rely on manual checks, paper logs
and phone calls:

- **Problems are found too late.** A low-oxygen event at 04:00 is discovered at the morning round.
- **Alerts reach the wrong person.** A broken probe is a job for the technician, a low-oxygen basin is a job for the
  worker on shift, and the owner wants the summary.
- **Data is scattered.** Readings, maintenance, shift reports and finances live in different notebooks and
  spreadsheets, so nobody sees the whole farm.

FishFarm checks every basin every 6 seconds, routes each alert to the role that can act on it, and estimates in the
evening whether oxygen will fall below the safe level before dawn, so the farmer can act in time.

## Features

**For the owner**
- Live overview: open alerts, today's three most important actions and profit.
- Basins with live gauges, 24-hour charts and species-specific safe ranges.
- Editable revenue and costs per basin, with margins.
- Reports inbox with read state, team accounts and fine-grained permissions.
- AI Ops page: assistant usage, latency, cost and feedback.

**For the worker on shift**
- Today's shift at a glance, water alerts to tick off with a note, tasks and shift reports.

**For the technician**
- Probe health (stuck, drifting, spiky, offline), hardware alerts and maintenance logs.

**Across the app**
- **Real-time:** every number, alert, report, task and permission comes from the back end, survives a refresh and
  reaches every open screen of the farm instantly.
- **Oxygen prediction:** a machine-learning model estimates the risk of an oxygen drop before 06:00.
- **Farm assistant:** ask questions in English, French or Arabic ("How is Basin 3 doing?", "Why did oxygen drop last
  night?") and get answers built from the farm's own live data, with charts and sources. Actions such as creating a
  task only run after you approve them.
- **New farms start empty.** Add a first basin (its three probes are created automatically) or load the demo farm
  with one click.
- **Works on phones**, including right-to-left layout for Arabic.

| Owner overview | Basin detail | Farm assistant | Phone |
|---|---|---|---|
| ![Owner overview](docs/screenshots/10-owner-overview.png) | ![Basin detail](docs/screenshots/12-owner-basin-detail-oxygen.png) | ![Assistant](docs/screenshots/26-assistant-answer-with-chart.png) | ![Phone](docs/screenshots/52-mobile-owner-overview.png) |

## Tech stack

| Layer | Technology |
|---|---|
| Front end | React 18, TypeScript, Vite, React Router, custom CSS and hand-drawn SVG charts, GSAP, Lenis |
| Back end | Python 3.12, FastAPI, Pydantic v2, SQLAlchemy 2.0, Alembic |
| Database | PostgreSQL 16, pgvector, SQL trigger for alerts, row-level security for the assistant |
| Auth | bcrypt, JWT access token, rotating refresh token in an httpOnly cookie, roles and server-side permissions |
| Real-time | PostgreSQL `LISTEN/NOTIFY` → FastAPI WebSocket |
| Data engineering | Sensor simulator, pandas ETL with accept/reject logging, hourly aggregation, sensor-health job, 30-day backfill with `COPY` |
| Machine learning | scikit-learn random forest with time-based evaluation |
| Farm assistant | Anthropic API (default), any OpenAI-compatible endpoint such as Ollama, or a built-in demo mode; SSE streaming; hybrid search over a cited knowledge base |
| Quality | pytest, Ruff, ESLint, Prettier, Playwright end-to-end tests, GitHub Actions |
| Packaging | Docker, docker compose; a single-container image for free hosting on Render |

## Try the demo

The quickest way is the **[live demo](https://fishfarm-aq15.onrender.com)**: press **Try the live demo** on the home page. The demo farm has
four basins, twelve probes and 30 days of history, and the data keeps updating while you watch.

To sign in with a specific role, use these demo accounts:

| Role | Email | Password | Sign in on |
|---|---|---|---|
| Owner | `nadia@lacvert.farm` | `demo1234` | Owner sign in |
| Worker | `karim@lacvert.farm` | `demo1234` | Team sign in |
| Technician | `samir@lacvert.farm` | `demo1234` | Team sign in |

Things to try:

- Open **Basin 3** as the owner and watch the oxygen gauge move.
- Ask the assistant "How are my basins?", "How is Basin 3 doing?" or "Comment va le bassin 1 ?".
- Sign in as the technician and look at probe health.
- Change a team member's permissions as the owner and watch their screen update.

The hosted demo runs on a free plan: after 15 minutes without visitors it goes to sleep, and the next visit takes about
a minute to wake it up with a fresh demo farm.

## Run it locally

You need [Docker](https://docs.docker.com/get-docker/) with docker compose.

```bash
git clone https://github.com/MohamedAmineTB/FishFarmFinaleForm.git
```

```bash
cd FishFarmFinaleForm && docker compose up --build
```

Open **http://localhost:8080**. The first start migrates the database, loads the demo farm, trains the model and
indexes the knowledge base. This takes about a minute.

No API key is needed: the assistant then runs in **demo mode**. It calls the same tools on the same live data and
answers from templates. For free-form answers, copy `.env.example` to `.env`, set `ANTHROPIC_API_KEY=...`, and run
`docker compose up` again.

### Single container

`deploy/Dockerfile` packs the whole app (PostgreSQL with pgvector, the API, the pipeline and the website) into one
container that fits in 512 MB and loads a fresh demo farm on every start:

```bash
docker build -f deploy/Dockerfile -t fishfarm . && docker run -p 10000:10000 fishfarm
```

Then open **http://localhost:10000**.

### Deploy for free on Render

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/MohamedAmineTB/FishFarmFinaleForm)

`render.yaml` describes a free Render web service built from `deploy/Dockerfile`. Press the button, sign in to Render
with GitHub and press **Apply**. The assistant runs in demo mode unless you add `ANTHROPIC_API_KEY` to the service's
environment.

### Develop without Docker

```bash
# back end (Python 3.11+, PostgreSQL running)
cd backend && pip install -r requirements-dev.txt
alembic upgrade head && python -m app.seed && python -m app.assistant.ingest
uvicorn app.main:app --reload            # API on :8000
python -m app.pipeline.runner            # simulator + ETL + jobs
pytest

# front end
cd frontend && npm install && npm run dev   # http://localhost:5173
npx playwright test                         # end-to-end flows
```

## Architecture

```mermaid
flowchart LR
  subgraph pipeline[Pipeline service]
    SIM[Sensor simulator<br/>every 6 s] --> ETL[pandas ETL<br/>validate · clean · log]
    JOBS[Jobs: hourly aggregation,<br/>sensor health, predictions]
  end
  ETL -->|INSERT readings| DB[(PostgreSQL 16<br/>+ pgvector)]
  JOBS --> DB
  DB -->|trigger: alert engine<br/>pg_notify| API[FastAPI]
  API -->|REST + SSE| UI[React app]
  API -->|WebSocket per farm| UI
  API --> LLM[Language model provider<br/>Anthropic · OpenAI-compatible · demo]
  ML[scikit-learn model] --> API
```

**The life of one reading:**

1. The simulator produces a reading for each probe every 6 seconds, following a day-night pattern per species. It
   also produces some dirty data and occasional probe faults on purpose.
2. The ETL (pandas) rejects missing, impossible and duplicate values, logs the counts in `etl_runs`, and inserts the
   clean rows.
3. A **PostgreSQL trigger** on `readings` compares the value with the species' safe range, opens one alert per probe
   with a severity, recalculates the basin status and publishes an event with `pg_notify`.
4. The API listens for those events and forwards them over WebSocket to the clients of the same farm. The React app
   updates values, gauges, badges and counters without reloading the page.
5. Batch jobs aggregate hourly statistics, detect broken probes from rolling statistics (and route them to the
   technician), and refresh the oxygen predictions every 5 minutes.

## Oxygen-drop prediction

The model predicts whether dissolved oxygen will fall below the species' warning level before 06:00, so the farmer can
act in the evening. It is trained on 30 days of history with features such as the evening oxygen decline, last night's
low, temperature, pH, hour of day and feeding load. The test set is the last 25 % of the period, never shuffled.

| Held-out week | Precision | Recall | F1 |
|---|---|---|---|
| Random forest | 0.89 | 1.00 | 0.94 |
| Baseline "it dipped last night" | 0.98 | 1.00 | 0.99 |

The simple baseline wins on this simulated data, and [`ml/README.md`](ml/README.md) explains why. Predictions are
always labelled as estimates in the app.

## Farm assistant

The assistant is deliberately narrow: it answers questions about this farm, not anything else. Deterministic code owns
alerts, thresholds and who can see what; the language model only chooses which trusted tool to call and explains the
result.

- **14 tools** (12 read, 2 write): basins, readings, alerts, maintenance, finances, oxygen prediction, knowledge search,
  sensor health, basin comparison, what-if simulator, daily briefing, plus task creation and alert acknowledgement.
  The two write tools only run after the user presses **Approve**.
- **Knowledge base:** 11 paraphrased, cited notes (FAO, UF/IFAS, SRAC, OMAFRA, Stehfest et al.). Hybrid search combines
  PostgreSQL full-text search with vector similarity using Reciprocal Rank Fusion. Answers show their sources.
- **Panel:** streamed text, tool steps, inline charts, risk cards, comparison bars, "Data used", approval cards,
  feedback, follow-up suggestions, conversation history, voice input, PDF export, English / French / Arabic, and an
  emergency banner when a basin is critical.

**Evaluation.** A golden test set of 48 cases in [`evals/golden.jsonl`](evals/golden.jsonl) runs in CI in demo mode.
The build fails if tool choice falls below 0.95, retrieval hit@4 or number grounding below 0.85, or if any refusal,
approval or forbidden-content case fails. The saved report ([`evals/results.json`](evals/results.json), from a run of
the first 44 cases) scored 1.00 on tool choice, retrieval hit@4, out-of-scope refusals, approval for actions, forbidden
content and answer language, and 0.95 on number grounding (every number in an answer must appear in that turn's tool
results).

## Security

- **Multi-tenancy:** every query is filtered by the farm of the signed-in user, taken from the database, never from the
  request. A basin of another farm answers "not found".
- **Permissions are enforced by the API** (403), not just hidden in the menu, and pushed live to the member's screen.
- **Assistant isolation:** the assistant's tools run as a read-only database role on views protected by PostgreSQL
  row-level security. The server sets the farm id from the JWT; the model never supplies it.
- **Prompt injection:** text written by people (reports, notes) reaches the model as data, and answers are rendered as
  escaped markdown, never raw HTML.
- **Limits:** per-user request limits, a daily token budget, a maximum input length and a maximum number of tool rounds.
- **Secrets:** API keys live only in the back end's git-ignored `.env`. Passwords are hashed with bcrypt. The refresh
  token is httpOnly, rotated on use and revoked on sign-out.

## Limitations

- The farm is simulated. The model's scores describe simulated data, not a real farm.
- In demo mode the assistant answers from templates. Free-form answers in any wording need an API key (or a local
  model through Ollama).
- Sea bass and sea bream have no verified thresholds yet; only generic oxygen limits are used, and they are flagged as
  not verified.
- No email or SMS notifications yet: alerts reach people in the app.

## Learn more

[Machine learning details](ml/README.md) · [Evaluation results](evals/results.json) · [Golden test set](evals/golden.jsonl)
