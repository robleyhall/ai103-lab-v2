#!/usr/bin/env bash
set -euo pipefail

# AI-103 Lab Tool Installer (macOS / Linux)
# Installs Terraform, Azure CLI, jq, and creates a local Python virtual environment
# for the AI-103 SDK exercises.

OS="$(uname -s)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "=== AI-103 Lab Tool Installer (OS: ${OS}) ==="

if [ "$OS" = "Darwin" ]; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew is required on macOS. Install from https://brew.sh and re-run."
    exit 1
  fi
  command -v terraform >/dev/null 2>&1 || brew install hashicorp/tap/terraform
  command -v az >/dev/null 2>&1 || brew install azure-cli
  command -v jq >/dev/null 2>&1 || brew install jq
elif [ "$OS" = "Linux" ]; then
  if ! command -v az >/dev/null 2>&1; then
    echo "Install Azure CLI: https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-linux"
  fi
  if ! command -v terraform >/dev/null 2>&1; then
    echo "Install Terraform: https://developer.hashicorp.com/terraform/install"
  fi
  if ! command -v jq >/dev/null 2>&1 && command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y jq
  fi
else
  echo "Unsupported OS for automated install: ${OS}. Install Terraform, Azure CLI, Python 3.10+, and jq manually."
fi

if command -v python3 >/dev/null 2>&1; then
  if [ ! -d "${ROOT_DIR}/.venv" ]; then
    echo "Creating Python virtual environment at ${ROOT_DIR}/.venv ..."
    python3 -m venv "${ROOT_DIR}/.venv"
  fi
  echo "Installing Python SDK dependencies into .venv ..."
  "${ROOT_DIR}/.venv/bin/pip" install --upgrade pip >/dev/null
  "${ROOT_DIR}/.venv/bin/pip" install -r "${SCRIPT_DIR}/requirements.txt"
  echo "Activate the environment before running Python scripts:"
  echo "  source ${ROOT_DIR}/.venv/bin/activate"
else
  echo "Python 3 not found. Install Python 3.10+ before running SDK exercises."
fi

echo "Done. Next, run: ./prerequisites/check-prerequisites.sh"
