#!/usr/bin/env bash
# sdnext-macos-setup.sh — SD.Next installer for Apple Silicon (macOS)
set -euo pipefail

APP_DIR="$HOME/Documents/AI/Images/sd-next"
REPO_URL="https://github.com/vladmandic/automatic.git"   # SD.Next fork
PY_VER_FORMULA="python@3.10"                              # Good baseline

# Torch/Diffusers pins tested on Apple Silicon
TORCH_VER="2.4.1"
TVISION_VER="0.19.1"
TAUDIO_VER="2.4.1"
DIFFUSERS_VER="0.35.1"

: "${HF_TOKEN:=}"

log(){ echo -e "\033[1;36m[sdnext]\033[0m $*"; }
err(){ echo -e "\033[1;31m[error]\033[0m $*" >&2; }

# Xcode CLT
if ! xcode-select -p >/dev/null 2>&1; then
  log "Installing Xcode Command Line Tools…"
  xcode-select --install || true
  log "Finish the pop-up installer if shown, then re-run if needed."
fi

# Homebrew
if ! command -v brew >/dev/null 2>&1; then
  log "Installing Homebrew…"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  [[ -d /opt/homebrew/bin ]] && echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
  [[ -f "$HOME/.zprofile" ]] && source "$HOME/.zprofile"
fi

# Brew deps
log "Installing brew deps (git, cmake, pkg-config, wget, ${PY_VER_FORMULA})…"
brew install git cmake pkg-config wget ${PY_VER_FORMULA}

# Resolve Python binary (python3 vs python3.10)
PYBIN="$(brew --prefix ${PY_VER_FORMULA})/bin/python3"
[[ -x "$PYBIN" ]] || PYBIN="$(brew --prefix ${PY_VER_FORMULA})/bin/python3.10"
[[ -x "$PYBIN" ]] || { err "Python not found at $PYBIN"; exit 1; }

log "Preparing $APP_DIR"
mkdir -p "$APP_DIR"
cd "$APP_DIR"

if [[ ! -d "$APP_DIR/repo/.git" ]]; then
  log "Cloning SD.Next…"
  git clone --depth=1 "$REPO_URL" repo
else
  log "Updating SD.Next…"
  (cd repo && git pull --ff-only)
fi

cd repo
log "Creating virtual environment…"
"$PYBIN" -m venv venv
source venv/bin/activate
python -m pip install --upgrade pip wheel setuptools

log "Installing Torch (MPS)…"
pip install "torch==${TORCH_VER}" "torchvision==${TVISION_VER}" "torchaudio==${TAUDIO_VER}"

# Core requirements (then pin diffusers to a known-good)
if [[ -f requirements_versions.txt ]]; then pip install -r requirements_versions.txt || true; fi
if [[ -f requirements.txt ]]; then pip install -r requirements.txt || true; fi
pip install "diffusers==${DIFFUSERS_VER}"

# QoL
pip install "huggingface_hub[cli]"

# env
cat > .env << 'EOV'
PYTORCH_ENABLE_MPS_FALLBACK=1
TOKENIZERS_PARALLELISM=false
EOV

# Optional HF login
if [[ -n "$HF_TOKEN" ]]; then
  log "Logging in to Hugging Face…"
  huggingface-cli login --token "$HF_TOKEN" --add-to-git-credential || true
fi

# Launcher (no --xformers/--no-half; add --skip-requirements)
cat > ../launch-sdnext.sh << 'EOL'
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/repo"
source venv/bin/activate
export PYTORCH_ENABLE_MPS_FALLBACK=1
./webui.sh --medvram --listen --skip-requirements
EOL
chmod +x ../launch-sdnext.sh

log "✅ Install complete."
cat << 'TIP'
Next steps:
1) Accept SD 3.5 Medium/Large terms on Hugging Face.
2) Run:  $HOME/Documents/AI/Images/sd-next/launch-sdnext.sh
3) In SD.Next → Settings → HuggingFace, paste your token.
4) Models → Reference Models → choose Stable Diffusion 3.5 (Medium) to auto-download.
5) Settings → Models & Loading → Offload: Balanced (enable VAE tiling if needed).
TIP
