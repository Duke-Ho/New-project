from __future__ import annotations

from pathlib import Path

from .agent import CodingAgent, StubCodingAgent
from .models import AgentOutput


class GenerationService:
    def __init__(self, output_root: Path):
        self.output_root = output_root

    def generate_project(self, prompt: str, project_name: str, agent_provider: str) -> AgentOutput:
        agent = self._agent_for(agent_provider)
        result = agent.generate(prompt=prompt, project_name=project_name)
        project_dir = self.output_root / result.project_name
        project_dir.mkdir(parents=True, exist_ok=True)

        for generated_file in result.files:
            destination = project_dir / generated_file.path
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_text(generated_file.content, encoding="utf-8")

        return result

    def _agent_for(self, agent_provider: str) -> CodingAgent:
        if agent_provider in {"stub", "openai", "anthropic"}:
            return StubCodingAgent()

        raise ValueError(f"Unsupported agent provider: {agent_provider}")
