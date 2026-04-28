from __future__ import annotations

from pathlib import Path
from typing import List

from pydantic import BaseModel, Field


class GenerationRequest(BaseModel):
    prompt: str = Field(..., min_length=1)
    project_name: str | None = None
    agent_provider: str = "stub"


class GeneratedFile(BaseModel):
    path: str
    content: str


class GenerationResponse(BaseModel):
    job_id: str
    status: str
    project_name: str
    summary: str
    output_directory: str
    preview_command: str
    files: List[GeneratedFile]


class AgentOutput(BaseModel):
    project_name: str
    summary: str
    files: List[GeneratedFile]


def project_output_dir(root: Path, project_name: str) -> Path:
    return root / project_name
