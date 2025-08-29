# SD.Next on Apple Silicon (macOS) — Clean Install (M‑series)

This repo provides a **clean, repeatable install** of **SD.Next** (A1111 fork) on Apple Silicon Macs (M1/M2/M3/M4) using PyTorch **MPS** (no CUDA/xformers). It includes:

- ✅ One‑shot **installer** with stable version pins (Torch 2.4.1 / TV 0.19.1 / TA 2.4.1 / Diffusers 0.35.1)
- 🧹 Optional **nuke** script to reclaim disk
- 🚀 Simple **launcher** (`--medvram --listen --skip-requirements`)
- 🧩 Notes for IP‑Adapter + ControlNet
- 🛠 Troubleshooting for common macOS/MPS issues

> **Tested on:** macOS 14/15, Apple Silicon Max, 48 GB RAM (works fine with ≥32 GB).

---

## Quick start

```bash
# 1) (Optional) remove old installs/caches
curl -fsSL https://raw.githubusercontent.com/<YOUR_GH_USER>/sdnext-macos/main/nuke-sdnext.sh -o ~/nuke-sdnext.sh
chmod +x ~/nuke-sdnext.sh && ~/nuke-sdnext.sh

# 2) Install SD.Next
mkdir -p "$HOME/Documents/AI/Images/sd-next"
curl -fsSL https://raw.githubusercontent.com/<YOUR_GH_USER>/sdnext-macos/main/sdnext-macos-setup.sh -o "$HOME/Documents/AI/Images/sd-next/sdnext-macos-setup.sh"
chmod +x "$HOME/Documents/AI/Images/sd-next/sdnext-macos-setup.sh"

# optionally inline your HF token for model downloads
HF_TOKEN=hf_xxxxxxxxxxxxxxxxx "$HOME/Documents/AI/Images/sd-next/sdnext-macos-setup.sh"
# or run without the token and paste it in the UI later
"$HOME/Documents/AI/Images/sd-next/sdnext-macos-setup.sh"

# 3) Launch
"$HOME/Documents/AI/Images/sd-next/launch-sdnext.sh"
```

Open the URL printed in terminal (typically `http://127.0.0.1:7860`).

**First‑run in the UI**
1. Settings → **HuggingFace** → paste your token
2. Models → **Reference Models** → **Stable Diffusion 3.5 (Medium)**
3. Settings → **Models & Loading** → **Offload = Balanced** (enable **VAE tiling** if tight)

---

## Scripts

- `sdnext-macos-setup.sh` — installer + launcher generator (uses `$HOME`, no usernames)
- `nuke-sdnext.sh` — removes SD.Next folders and common caches

See **Troubleshooting** in the README for version mismatches (Torch/Diffusers/NumPy).

---

## License

MIT — feel free to copy/modify. PRs welcome.
