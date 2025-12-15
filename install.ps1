$ErrorActionPreference = "Stop"

# ---- Settings ----
$PYTHON_BIN = $env:PYTHON_BIN
if ([string]::IsNullOrWhiteSpace($PYTHON_BIN)) { $PYTHON_BIN = "py -3.10" }

$VENV_DIR = $env:VENV_DIR
if ([string]::IsNullOrWhiteSpace($VENV_DIR)) { $VENV_DIR = "venv" }

Write-Host "Using python: " -NoNewline
& $PYTHON_BIN --version

# ---- Fresh venv ----
Write-Host "Creating venv: $VENV_DIR"
if (Test-Path $VENV_DIR) { Remove-Item -Recurse -Force $VENV_DIR }

& $PYTHON_BIN -m venv $VENV_DIR

# Activate venv
& "$VENV_DIR\Scripts\Activate.ps1"

python -m pip install -U pip setuptools wheel

# ---- Protobuf pin ----
# On Windows wheels exist, so no need --no-binary.
Write-Host "Installing protobuf==3.20.3..."
pip uninstall -y protobuf | Out-Null
pip install "protobuf==3.20.3"

# ---- Main requirements (pinned) ----
Write-Host "Installing pinned requirements..."
pip install -r requirements.txt

# ---- Install CREPE without deps ----
Write-Host "Installing crepe (no-deps)..."
pip install --no-deps "crepe==0.0.10"

# ---- Install DDSP without deps ----
Write-Host "Installing ddsp (no-deps)..."
pip install --no-deps "ddsp==3.6.0"

# ---- Install Apache Beam (required for ddsp_prepare_tfrecord) ----
Write-Host "Installing apache-beam..."
pip install "apache-beam[gcp]==2.48.0"

# ---- Sanity check ----
Write-Host "Sanity check..."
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
print("crepe:", getattr(crepe, "__version__", "ok"))
print("ddsp:", ddsp.__version__)
EOF

Write-Host ""
Write-Host "✅ Done."
Write-Host "Tip: set PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION=python"
Write-Host "     before running train.py/export.py if you ever see protobuf-related crashes."
