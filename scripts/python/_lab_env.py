"""Shared helper to resolve AI-103 lab configuration from env vars or Terraform outputs."""

from __future__ import annotations

import os
import subprocess
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parents[2]


def get_config(env_name: str, module_name: str, output_name: str, required: bool = True) -> str:
    """Return env_name if set; otherwise read output_name from a deployed Terraform module."""
    val = os.getenv(env_name, "").strip()
    if val:
        return val

    mod_dir = ROOT_DIR / "modules" / module_name
    if (mod_dir / "terraform.tfstate").exists():
        try:
            res = subprocess.run(
                ["terraform", f"-chdir={mod_dir}", "output", "-raw", output_name],
                check=True,
                capture_output=True,
                text=True,
            )
            val = res.stdout.strip()
            if val:
                return val
        except (subprocess.CalledProcessError, FileNotFoundError):
            pass

    if required:
        raise RuntimeError(
            f"Missing '{env_name}'. Either export {env_name} or deploy modules/{module_name} first."
        )
    return ""
