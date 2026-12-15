# HANDOFF · Klip

State as of 14-Dec-2026 (project-wide wrap-up). Product, install and architecture: [README.md](README.md) and [DESIGN.md](DESIGN.md).
This repository is **public**: no credentials, client data or personal details go here.

## What it is
Klip, a native macOS clipboard manager (Swift, AppKit/SwiftUI): clipboard history, capture and annotation, OCR, scrolling capture,
screen recording to GIF, on-device voice notes (Whisper via Core ML). Apache-2.0. Site: tamibot.github.io/klip.

## Current state (checked 14-Dec)
- `main` = 3176f39 (1-Nov). No new commits since.
- Open PRs: **#11** `fix/macos27` (ba414a8, 12-Nov): merges Miguel's `mike/macos27` branch so it builds and tests with the
  Command Line Tools 27 (93/93 tests passed on 12-Nov); **#10** (Miguel's fork, area text) is included in #11.
- On macOS 27 + CLT 27.2, `./install.sh` from `main` does **not** build ("plugin for module 'SwiftUIMacros' not found");
  `fix/macos27` does. Merging #11 is the main open decision.
- CI (`.github/workflows/ci.yml`): build and tests on push. It does not publish releases or deploy anything.

## Last valid version
`main` for macOS 14-26; `fix/macos27` for macOS 27 until #11 is merged.

## Local copies
- Mac: `~/Desktop/Antigratity-google/copypaste_mac` (iCloud; its `.git` hangs when iCloud evicts objects, use `gh api` if so).
  The installed app is `/Applications/Klip.app`.
- PC (Windows): same path, read-only reference (Klip does not build on Windows). In sync with `origin/main` on 14-Dec.

## Decisions
- 21-Jul: relicensed from MIT to Apache-2.0 (#7); security hardening of clipboard HTML and backup import (#9).
- Local-first: no telemetry, no account, no server.

## Known issues and lessons
- The Whisper model (~632 MB) is downloaded on the first voice note into `~/Documents/huggingface/...`; if Documents is in
  iCloud it can be evicted.
- A duplicate login item under the old bundle id `com.proper.klip` may exist; remove it by hand.

## Pending (needs the owner)
1. Review and merge PR #11 (macOS 27).
2. Then pull on the Mac, reinstall with `./install.sh` and run `./test.sh`.

## Prompt to continue
```
Resume Klip (tamibot/klip, public repo, local folder copypaste_mac). Read HANDOFF.md, README.md and DESIGN.md.
First decision: PR #11 (fix/macos27). Build and test only on a Mac (./build.sh, ./test.sh). Never commit secrets.
```
