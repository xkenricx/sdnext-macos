#!/usr/bin/env bash
# nuke-sdnext.sh — remove SD.Next + caches to reclaim disk
set -euo pipefail

echo "[nuke] Removing SD.Next installs"
rm -rf "$HOME/Documents/AI/Images/SDnext"        "$HOME/Documents/AI/Images/sd-next"        "$HOME/Documents/AI/Images/stable-diffusion-webui"        "$HOME/stable-diffusion-webui"        "$HOME/.sdnext"        "$HOME/Library/Application Support/SD.Next"

echo "[nuke] Clearing caches (HuggingFace / Torch / Transformers)"
rm -rf "$HOME/.cache/huggingface" "$HOME/.cache/torch" "$HOME/.cache/transformers"

python3 -m pip cache purge 2>/dev/null || true

echo "[nuke] Done."
