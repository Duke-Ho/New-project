from __future__ import annotations

from pathlib import Path
from uuid import uuid4

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from .generator import GenerationService
from .models import GenerationRequest, GenerationResponse

ROOT_DIR = Path(__file__).resolve().parents[2]
OUTPUT_ROOT = ROOT_DIR / "generated_apps"

app = FastAPI(title="Prompt To Web App Backend", version="0.1.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

service = GenerationService(output_root=OUTPUT_ROOT)


@app.get("/healthz")
def healthz() -> dict[str, str]:
    return {"status": "ok", "service": "prompt-to-web-app-backend"}


@app.post("/api/generate", response_model=GenerationResponse)
def generate(payload: GenerationRequest) -> GenerationResponse:
    requested_name = payload.project_name or f"web-app-{uuid4().hex[:8]}"

    try:
        result = service.generate_project(
            prompt=payload.prompt,
            project_name=requested_name,
            agent_provider=payload.agent_provider,
        )
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error)) from error

    output_dir = OUTPUT_ROOT / result.project_name
    return GenerationResponse(
        job_id=uuid4().hex,
        status="completed",
        project_name=result.project_name,
        summary=result.summary,
        output_directory=str(output_dir),
        preview_command=f"cd {output_dir} && npm install && npm run dev",
        files=result.files,
    )
