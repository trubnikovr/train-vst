#!/usr/bin/env bash
set -euo pipefail

# ---- Settings ----
PYTHON_BIN="${PYTHON_BIN:-python3.10}"
VENV_DIR="${VENV_DIR:-venv}"

echo "Using python: $($PYTHON_BIN --version)"

# ---- System deps (Homebrew) ----
if command -v brew >/dev/null 2>&1; then
  echo "Installing brew deps..."
  brew install libsndfile portaudio ffmpeg || true
else
  echo "Homebrew not found. Please install brew, then run again."
  exit 1
fi

# ---- Fresh venv ----
echo "Creating venv: $VENV_DIR"
rm -rf "$VENV_DIR"
$PYTHON_BIN -m venv "$VENV_DIR"
source "$VENV_DIR/bin/activate"

python -m pip install -U pip setuptools wheel

# ---- protobuf 3.20.3 from source (important on Apple Silicon) ----
# Some wheels are not available/compatible on arm64, so we force source build.
echo "Installing protobuf==3.20.3 (source build)..."
pip uninstall -y protobuf >/dev/null 2>&1 || true
pip install --no-binary=:all: "protobuf==3.20.3"

# ---- Main requirements (pinned) ----
echo "Installing pinned requirements..."
pip install -r requirements.txt

# ---- Install CREPE without deps (avoids hmmlearn/h5py pin hell on M2) ----
echo "Installing crepe (no-deps)..."
pip install --no-deps "crepe==0.0.10"

# ---- Install DDSP without deps (we control deps manually) ----
echo "Installing ddsp (no-deps)..."
pip install --no-deps "ddsp==3.6.0"

# ---- Install Apache Beam (required for ddsp_prepare_tfrecord) ----
echo "Installing apache-beam..."
pip install "apache-beam[gcp]==2.48.0"

# ---- Sanity check ----
echo "Sanity check..."
python - <<'EOF'
import numpy as np
import google.protobuf
import tensorflow as tf
import tensorflow_probability as tfp
import tensorflow_datasets as tfds
import gin
import crepe
import ddsp

print("numpy:", np.__version__)
print("protobuf:", google.protobuf.__version__)
print("tf:", tf.__version__)
print("tfp:", tfp.__version__)
print("tfds:", tfds.__version__)
print("gin:", gin.__version__ if hasattr(gin, "__version__") else "ok")
print("crepe:", getattr(crepe, "__version__", "ok"))
print("ddsp:", ddsp.__version__)
EOF

echo
echo "✅ Done."
echo "Tip: export PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION=python"
echo "     before running train.py/export.py if you ever see protobuf-related crashes."
