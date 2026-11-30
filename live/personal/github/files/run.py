#!/usr/bin/env python3
"""Daily personal-agent entrypoint.

The GitHub Actions workflow installs Python, the pinned opencode CLI and the
LiteLLM provider config, then runs this script. It reads the daily prompt and
hands it to `opencode run`, which talks to the LiteLLM gateway (the gateway owns
model routing and failover).

Everything the agent needs is already in the environment:
  - AI_MODEL / MODEL : model id (MODEL is set from the setup-opencode output)
  - ACTUAL_SYNC_ID, GOOGLE_EMAIL : repo variables
  - LITELLM_MASTER_KEY, DISCORD_BUDGET_WEBHOOK, ACTUAL_PASSWORD,
    GOOGLE_APP_PASSWORD, PERSONAL_GITHUB_PAT : repo secrets injected by the workflow
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    prompt_file = Path(os.environ.get("AGENT_PROMPT_FILE", root / "prompts" / "daily.md"))

    if not prompt_file.is_file():
        print(f"prompt file not found: {prompt_file}", file=sys.stderr)
        return 2

    prompt = prompt_file.read_text(encoding="utf-8").strip()
    if not prompt:
        print(f"prompt file is empty: {prompt_file}", file=sys.stderr)
        return 2

    opencode = shutil.which("opencode")
    if not opencode:
        print("opencode not found on PATH", file=sys.stderr)
        return 127

    model = os.environ.get("MODEL") or os.environ.get("AI_MODEL")
    # No --print-logs: this job handles financial data and email content, so keep
    # transcripts out of the retained Actions log.
    command = [opencode, "run", "--auto"]
    if model:
        command += ["--model", model]
    if os.environ.get("AGENT_NAME"):
        command += ["--agent", os.environ["AGENT_NAME"]]
    command.append(prompt)

    print(f"running opencode (model={model or 'default'}, prompt={len(prompt)} chars)", flush=True)

    # opencode prints tool calls and tool results to stdout. This job handles
    # financial and email data, so capture the transcript in a runner-temp file
    # and do not let it reach the retained Actions log.
    log_path = Path(os.environ.get("RUNNER_TEMP", "/tmp")) / "opencode-agent.log"
    with open(log_path, "w", encoding="utf-8") as log:
        rc = subprocess.call(command, stdout=log, stderr=subprocess.STDOUT)
    print(f"opencode finished (exit {rc}); transcript withheld from Actions logs", flush=True)
    try:
        log_path.unlink()
    except OSError:
        pass
    if rc != 0:
        print("opencode failed; re-run locally with the same prompt for details", file=sys.stderr)
    return rc


if __name__ == "__main__":
    raise SystemExit(main())
