# Kiosk Ads — Remote Playlist Repository

This repository drives automatic ad updates for your 1080×1920 portrait kiosks.

- **Live Manifest URL:** `https://raw.githubusercontent.com/agorman-coder/kiosk-ads/main/playlist.json`

## How to Update Ads
1. Drop your `1080×1920` H.264 `.mp4` files into this folder (prefix with `01_`, `02_`, etc. to set playback order; delete any old ads you want removed).
2. Run:
   ```powershell
   .\publish.ps1
   ```
3. Your kiosks automatically download new/changed MP4s within ~5 minutes and loop them seamlessly offline.
