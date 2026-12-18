# Multi-Agent AI Finance Assistant

A modular financial research assistant built around Python agents, a FastAPI backend, and two available user interfaces: a Streamlit application and a Next.js dashboard.

[![Python](https://img.shields.io/badge/Python-3.11-blue)](https://www.python.org/) [![FastAPI](https://img.shields.io/badge/FastAPI-API-009688)](https://fastapi.tiangolo.com/) [![Streamlit](https://img.shields.io/badge/Streamlit-UI-FF4B4B)](https://streamlit.io/) [![Next.js](https://img.shields.io/badge/Next.js-15-black)](https://nextjs.org/) [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> **Important:** This is a research and software demonstration project, not a broker, financial adviser, or source of guaranteed market data. Forecasts are illustrative and must not be treated as trading recommendations.

## Overview

The project combines market-data retrieval, news/context gathering, analysis, and language-model output into a multi-agent finance assistant. It supports both a legacy Streamlit/orchestrator workflow and a newer asynchronous FastAPI pipeline used by the Next.js dashboard.

### What is included

- **Market data:** ticker history and snapshots using Yahoo Finance (`yfinance`).
- **AI-assisted research:** optional Google Gemini integration, with a deterministic data-grounded fallback when the model is not configured or unavailable.
- **Agent modules:** retrieval, analysis, language, market/API ingestion, scraping, and voice-related components.
- **Web applications:** Streamlit interface under `streamlit_app/` and a Next.js 15 frontend under `frontend/`.
- **FastAPI services:** legacy orchestrator (`orchestrator/orchestrator.py`) and the newer API (`api_v2.py`).
- **Forecast baseline:** a simple linear-trend endpoint with a chronological holdout MAE; optional MLflow tracking.
- **Operations:** Dockerfiles, Docker Compose, Railway configuration examples, tests, and setup scripts.

## Architecture

```text
                  ┌──────────────────────────┐
                  │      User interfaces     │
                  │ Streamlit   Next.js      │
                  └────────────┬─────────────┘
                               │ HTTP
                  ┌────────────▼─────────────┐
                  │       FastAPI API        │
                  │ api_v2.py / orchestrator │
                  └────────────┬─────────────┘
                               │
             ┌─────────────────┼──────────────────┐
             │                 │                  │
       ┌─────▼──────┐   ┌──────▼──────┐    ┌──────▼──────┐
       │ Market and │   │ Retrieval & │    │ Gemini LLM  │
       │ news data  │   │ analysis    │    │ (optional)  │
       └────────────┘   └─────────────┘    └─────────────┘
                               │
                       ┌───────▼────────┐
                       │ Fallback brief│
                       │ + API response│
                       └────────────────┘
```

The current Next.js dashboard talks to `api_v2.py`. The original Streamlit application and agent modules are retained in the repository; not every legacy agent workflow is part of the newer API contract.

## Repository layout

```text
.
├── agents/                 # retrieval, analysis, language and voice agents
├── data_ingestion/         # market/API and news ingestion modules
├── finance_agent/          # async market + multi-agent pipeline
├── frontend/               # Next.js 15 dashboard
├── ml/                     # MLflow model and tracking helpers
├── orchestrator/           # legacy FastAPI orchestrator
├── streamlit_app/          # Streamlit application
├── tests/                  # API and pipeline tests
├── api_v2.py               # current lean FastAPI API
├── requirements/           # split dependency groups
├── Dockerfile.api          # API container
├── docker-compose.yml      # MLflow + model serving + API stack
└── Makefile                # setup, API, test, lint and MLflow tasks
```

## Requirements

- Python **3.11** (the included `.python-version` and Makefile target Python 3.11).
- Node.js 20+ and npm (only for the Next.js frontend).
- Git.
- A Google Gemini API key for generated AI commentary. The API can return a market-data-based fallback without this key.
- Docker Engine and Docker Compose only if using the container-based stack.

## Quick start: FastAPI + Next.js

This is the recommended path for the newer web dashboard.

### 1. Clone and configure

```bash
git clone https://github.com/abhhimanyu29/mutli_ageint-system-.git
cd mutli_ageint-system-

python -m venv .venv
```

Activate the environment:

```bash
# macOS / Linux
source .venv/bin/activate

# Windows PowerShell
.venv\\Scripts\\Activate.ps1
```

Install the API runtime dependencies:

```bash
python -m pip install --upgrade pip
pip install -r requirements/core.txt -r requirements/tracking.txt
```

For development and tests, install the complete development set instead:

```bash
pip install -r requirements/dev.txt
```

Create a local environment file:

```bash
# macOS / Linux
cp .env.example .env

# Windows PowerShell
Copy-Item .env.example .env
```

Set `GEMINI_API_KEY` in `.env` if you want Gemini-generated responses. Keep real keys private; `.env` is ignored by Git.

### 2. Start the API

```bash
uvicorn api_v2:app --reload --host 127.0.0.1 --port 8000
```

Useful endpoints:

- Health: <http://localhost:8000/health>
- Interactive API docs: <http://localhost:8000/docs>
- Market snapshots: <http://localhost:8000/api/v1/market?symbols=AAPL,MSFT,NVDA>

### 3. Start the Next.js frontend

Open a second terminal:

```bash
cd frontend
npm install
```

Create `frontend/.env.local` containing:

```dotenv
NEXT_PUBLIC_API_URL=http://localhost:8000
```

Then run:

```bash
npm run dev
```

Open <http://localhost:3000>.

`NEXT_PUBLIC_API_URL` is embedded at Next.js build time. Set it before building/deploying the frontend.

## Alternative: run the Streamlit application

The original Streamlit application uses the legacy dependency set and orchestrator.

From the repository root, create and activate a Python 3.11 virtual environment, then install:

```bash
pip install -r requirements/legacy.txt
```

Start the legacy API in one terminal:

```bash
uvicorn orchestrator.orchestrator:app --reload --host 127.0.0.1 --port 8000
```

Start Streamlit in a second terminal:

```bash
streamlit run streamlit_app/app.py
```

Open <http://localhost:8501>. The Streamlit configuration uses `API_URL`; adjust `.streamlit/secrets.toml` or the relevant environment configuration if your API is hosted somewhere other than `http://fastapi:8000`.

## API reference

The newer API is implemented in `api_v2.py`.

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/health` | Health/readiness response |
| `GET` | `/api/v1/market?symbols=AAPL,MSFT` | Market snapshots for up to the requested tickers |
| `POST` | `/api/v1/assistant` | Non-streaming research answer |
| `POST` | `/api/v1/assistant/stream` | Server-Sent Events (SSE) assistant response |
| `GET` | `/api/v1/models/forecast/{symbol}?horizon=5` | Illustrative linear-trend baseline |

Example request:

```bash
curl -X POST http://localhost:8000/api/v1/assistant \\
  -H "Content-Type: application/json" \\
  -d '{"prompt":"Summarise the recent movement and risks for NVDA","symbols":["NVDA"]}'
```

The streaming assistant emits `status`, `context`, `token`, and `done` events. If Gemini is absent or the provider fails, the pipeline can fall back to a brief built from retrieved market data. Market/news availability and latency depend on upstream providers.

The forecast endpoint is a simple statistical baseline, not a validated predictive model. Its response includes a disclaimer and holdout error metric.

## Configuration

Copy `.env.example` to `.env` and set only the variables needed for your deployment.

| Variable | Purpose |
|---|---|
| `GEMINI_API_KEY` | Optional key for Gemini-generated responses |
| `GEMINI_MODEL` | Gemini model name |
| `CORS_ORIGINS` | Comma-separated allowed browser origins for the API |
| `MARKET_CACHE_TTL` | Market-data cache lifetime in seconds |
| `LOG_LEVEL` | Python logging level |
| `NEXT_PUBLIC_API_URL` | API base URL exposed to the Next.js browser bundle |
| `MLFLOW_TRACKING_URI` | Optional MLflow tracking server |
| `MLFLOW_EXPERIMENT_NAME` | MLflow experiment name |
| `NEWS_CACHE_TTL`, `EARNINGS_CACHE_TTL` | Cache lifetimes for research context |
| `MARKET_TIMEOUT`, `NEWS_TIMEOUT` | Upstream request timeouts |
| `LLM_FIRST_TOKEN_TIMEOUT`, `LLM_TOTAL_TIMEOUT` | Gemini streaming timeouts |

Never commit `.env`, `.env.local`, API tokens, service credentials, or private MLflow configuration.

## Tests and code quality

Install development dependencies:

```bash
pip install -r requirements/dev.txt
```

Run tests:

```bash
python -m pytest -q tests
```

Run lint checks:

```bash
ruff check finance_agent ml api_v2.py tests
```

The tests mock external market providers for deterministic pipeline/API checks. Live provider access is not required for those mocked tests, but the full dependency set must be installed.

## Docker

The repository contains separate container configurations for the API and frontend. The `docker-compose.yml` file is an MLflow-oriented stack that starts the MLflow tracking server, registers/serves the model, and runs the API; it is not simply a two-container Streamlit setup.

For the lean API image:

```bash
docker build -f Dockerfile.api -t finance-assistant-api .
docker run --rm -p 8000:8000 --env-file .env finance-assistant-api
```

For the complete MLflow stack:

```bash
docker compose up --build
```

The frontend has its own `frontend/Dockerfile`.

## Deployment notes

The root `railway.json` and `Dockerfile.api` are configured for the backend. `frontend/railway.json` and `frontend/Dockerfile` are provided for a separate frontend service.

For a two-service deployment:

1. Deploy the repository root as the backend service.
2. Configure backend `CORS_ORIGINS` with the deployed frontend origin.
3. Deploy the `frontend/` directory as a separate service using its Railway configuration.
4. Set `NEXT_PUBLIC_API_URL` to the public backend URL before the frontend build.
5. Verify the backend `/health` endpoint and then test the frontend.

Refer to [README_UPGRADE.md](README_UPGRADE.md) for the additional Railway and MLflow notes. Deployment providers, external API limits, and market-data availability can change independently of this repository.

## Screenshots

The `screenshots/` directory contains sample application captures:

![Dashboard](screenshots/home_dashboard.png)

![Stock comparison](screenshots/stocks_comparison.png)

![Analysis output](screenshots/generated_result.png)

## Contributing

Issues and pull requests are welcome. Please include reproducible steps for bugs and add or update tests when changing API or pipeline behavior.

## License

This project is distributed under the MIT License. See [LICENSE](LICENSE).
