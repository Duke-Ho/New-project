# Prompt To Web App

This repository contains a macOS SwiftUI app plus a Python backend that turns
plain-language app ideas into starter web app code.

## Architecture

- `PromptToWebApp` macOS app:
  collects the idea, backend URL, and target agent provider.
- `backend` FastAPI service:
  accepts generation requests and writes generated files into `generated_apps/`.
- `generated_apps`:
  stores the web app output created by the backend.

The first version ships with a stub coding agent so the system works end to end
before you wire in a real provider such as OpenAI, Anthropic, or your own agent
orchestrator.

## Run The Backend

1. Create a virtual environment:
   `python3 -m venv backend/.venv`
2. Install dependencies:
   `backend/.venv/bin/pip install -r backend/requirements.txt`
3. Start the API:
   `./script/run_backend.sh`

## Run The macOS App

Use:

```bash
./script/build_and_run.sh
```

The SwiftUI app talks to `http://127.0.0.1:8000` by default.

## Next Step: Real Agent Integration

Replace `StubCodingAgent` in [agent.py](/Users/snowman.home/Documents/New%20project/backend/app/agent.py)
with a provider-backed implementation that:

- sends the incoming prompt to your AI coding agent,
- captures the generated project files,
- writes them into `generated_apps/<project-name>`,
- returns the file manifest back to SwiftUI.
