#!/usr/bin/env bash
# Run the site locally at http://localhost:4000 with live reload.
#
# Uses a conda environment for Ruby, because Homebrew no longer supports
# Intel Macs and the macOS system Ruby (2.6) is too old for Jekyll 4.
# First run creates the environment and installs gems; later runs just serve.
#
# Usage: ./serve.sh [extra jekyll serve flags, e.g. --drafts]

set -euo pipefail
cd "$(dirname "$0")"

ENV_NAME="jekyll"

if ! command -v conda >/dev/null 2>&1; then
  echo "conda not found. Install Miniconda or Miniforge first." >&2
  exit 1
fi

if ! conda env list | awk '{print $1}' | grep -qx "$ENV_NAME"; then
  echo "Creating conda environment '$ENV_NAME' with Ruby 3.3..."
  conda create -y -n "$ENV_NAME" -c conda-forge ruby=3.3 compilers make
fi

run() { conda run --no-capture-output -n "$ENV_NAME" "$@"; }

if ! run bundle check >/dev/null 2>&1; then
  echo "Installing gems..."
  run bundle install
fi

exec conda run --no-capture-output -n "$ENV_NAME" bundle exec jekyll serve --livereload "$@"
