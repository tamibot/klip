# HANDOFF · Klip

State as of 15-Dec-2026. Product, install and usage: [README.md](README.md). Visual design (glass, materials): [DESIGN.md](DESIGN.md).
Owner: the `tamibot` account (repo admin).
This repository is **public**: no credentials, client data or personal details go here.

## What it is
Klip, a native macOS clipboard manager (Swift, AppKit/SwiftUI): clipboard history, capture and annotation, OCR,
scrolling capture, screen recording to GIF, on-device voice notes (Whisper via Core ML / WhisperKit).
Apache-2.0. Local-first: no telemetry, no account, no server. Site: tamibot.github.io/klip.

## State (checked 15-Dec)
| What | State |
|---|---|
| `main` | Only this file changed since 3176f39 (1-Nov); the code is the same. |
| PR **#11** `fix/macos27` | Open, mergeable. Merges Miguel's `mike/macos27` (macOS 27 build, transcriber fixes, area text) on top of `main`, plus the CI runner fix and a README that matches it. 93/93 tests on macOS 27.2.1 + CLT 27.2 (12-Nov) and in CI. |
| PR **#10** (Miguel's fork, area text) | Open; its commit is inside #11 and closes when #11 lands. |
| CI | **Has not run since 2-Nov.** `macos-14` lost its hosted runners: every job was cancelled within a second (#11 on 12-Nov, `main` on 15-Dec). #11 now runs on `macos-15` (commit 9678a99): **green on 15-Dec**, release build and 93/93 tests. `main` gets the fix when #11 merges. |
| Installed app (owner's Mac) | Built from `fix/macos27` and installed 12-Nov, signed with the stable local identity "Klip Code Signing". Running. |
| Whisper model | Not on disk. The first voice note downloads ~0.6 GB (Large v3 Turbo compact) into `~/Documents/huggingface/...` (see question 2). |
| Website | GitHub Pages serves `main:/docs` (tamibot.github.io/klip). `main` is unprotected: a push to `docs/` publishes at once. |
| Releases | The latest GitHub release is v0.4 (15-Jun: MIT, OpenAI transcription, old shortcuts). The app is 0.6 and differs (see question 7). |

### Why #11 matters
On macOS 27 with only the Command Line Tools, `./install.sh` from `main` fails:
`plugin for module 'SwiftUIMacros' not found` (the macOS 27 SDK needs SwiftUI macros that ship only with Xcode), and
`./test.sh` fails the same way on `TestingMacros`. `fix/macos27` builds against the macOS 26 SDK the CLT still carry and
passes the swift-testing plugin path. With Xcode installed, `main` compiles; #11's `build.sh` also stamps the real SDK
version, because Xcode 27's `swift build` was reported to stamp 14.0 and make AppKit draw the pre-macOS 26 look.

## Local copies
- Owner's Mac: the working copy was archived on 19-Nov into an iCloud-synced folder (exact path in the owner's private notes).
  Its `.git` is almost entirely evicted by iCloud, so git hangs there: use `gh api` or a fresh clone.
  Verified 15-Dec: its 95 tracked files are byte-identical to 3176f39; nothing unpushed. The only untracked extras are
  `.claude/settings.local.json` (8 permission rules, no secrets) and two third-party skills listed in `skills-lock.json`
  (`emilkowalski/skills` → apple-design, `avdlee/swiftui-agent-skill` → swiftui-expert-skill), reinstallable with `npx skills`.
- The previous app (v0.6, 2-Oct) is zipped on the owner's Mac, outside the repo. Unzipped it would count as a stray bundle.
- PC (Windows): read-only reference; Klip does not build on Windows.

## Restore on a new Mac
1. `git clone https://github.com/tamibot/klip ~/Developer/klip`. Keep it outside iCloud.
2. On macOS 27 without Xcode: `git checkout fix/macos27` until #11 is merged. Its fallback needs `MacOSX26.sdk` inside the
   Command Line Tools (`ls "$(xcrun --show-sdk-path)/.."`). If a future CLT drops it, the build fails again with the
   SwiftUIMacros error: install Xcode, whose toolchain carries the macro plugins, and build normally.
3. `./test.sh` (expect 93 tests), then `./install.sh`. The first run creates the "Klip Code Signing" identity in the login
   keychain. Nothing to copy over: a new identity just means granting Screen Recording, Accessibility and Microphone again.
   Expect a keychain prompt to let `codesign` use that key (choose Always Allow). If signing fails with errSecInternalComponent,
   `install.sh` prints the `security set-key-partition-list` command to run. If `/Applications` isn't writable, it uses `sudo`.
   A fresh install sets the transcription language to Spanish (`es`). Change it in Preferences.
4. `./doctor.sh` lists what still needs the user.
5. User data lives in `~/Library/Application Support/Klip` (history, images, audio). It is local only and never synced:
   see question 5.

## Map of `Sources/Klip`
`App` (entry, settings, hotkeys, localization, login item) · `Audio` (recorder, WhisperKit transcriber, meetings) ·
`Capture` (region, scrolling and screen capture) · `Clipboard` (history, storage, credential detection, vocabulary) ·
`Editor` (annotation canvas and model) · `UI` (panel, preferences, welcome). Tests: `Tests/KlipTests`, pure logic.

## Pending questions (owner's decision)
1. **Merge #11?**
   - Context: `main` does not build on macOS 27 + CLT 27. #11 does, and adds Miguel's transcriber fixes (no lost head or tail
     on notes over 30 s, context-word prompt off by default) and area text.
   - Options: (a) merge once CI on `macos-15` is green; (b) keep it open and build from the branch; (c) split area text out.
   - Recommendation: (a). (b) leaves `main` unbuildable on current macOS and CI dead on `main`. (c) costs a rebase for no gain:
     area text has its own tests.
   - How: use a **merge commit**, not squash or rebase. That keeps Miguel's commit f26568d, so #10 closes itself and credits him.
   - Missing: only the owner's OK. CI on #11 is green (15-Dec, macos-15, 93/93 tests).
2. **Where does the Whisper model live?**
   - Context: WhisperKit downloads into `~/Documents`, which is synced and evicted by iCloud on the owner's Mac. An evicted
     model makes the first transcription hang while it downloads again.
   - Options: (a) leave it; (b) a small PR passing `downloadBase` = `~/Library/Application Support/Klip/models`, with the
     model check in `LocalTranscriber.localModelFolder` pointed at the same place; (c) turn off Desktop & Documents sync.
   - Recommendation: (b). It fixes the issue for every user and leaves iCloud settings alone.
   - Missing: the owner's OK to open that PR.
3. **Where does the working copy live?**
   - Options: (a) fresh clone in `~/Developer/klip` and later delete the archived copy; (b) keep the archived copy.
   - Recommendation: (a). Nothing unique is lost (verified above), but the archived copy is still in iCloud and deleting it
     there also deletes it from iCloud, so it waits for the owner.
4. **Duplicate login item.** One is still registered under the old id `com.proper.klip` and points at the same app.
   Remove it by hand in System Settings › General › Login Items & Extensions. No code change.
5. **Back up the history?**
   - Context: `~/Library/Application Support/Klip` (about 289 MB) holds clipboard history, which can include things Klip flags
     as credentials.
   - Options: (a) no backup, as today; (b) encrypted local backup (Time Machine or an encrypted disk image); (c) a cloud
     drive.
   - Recommendation: (a) or (b). Never (c) unencrypted.
6. **Tell Miguel** that #10 ships inside #11? Talking to collaborators is the owner's call.
7. **Stale release.** The "Latest" release v0.4 describes a different app (MIT license, OpenAI transcription).
   - Options: (a) after #11, publish a source-only release v0.7 with notes and no binaries, since Klip is built locally on
     purpose (see README); (b) mark v0.4 as a pre-release; (c) leave it.
   - Recommendation: (a). Publishing is public, so it waits for the owner's OK.
8. **Low-risk leftovers in public history.** PR #10's description links a private claude.ai session (Miguel's text). The
   old bundle ids `com.proper.*` stay in the migration code on purpose. A planning file deleted in July is still in git
   history. Recommendation: leave all three. Rewriting history is destructive and breaks forks.

## Decisions
- 21-Jul: relicensed from MIT to Apache-2.0 (#7); hardened clipboard HTML and backup import (#9).
- 12-Nov: #11 resolves its `LocalTranscriber.swift` conflicts by keeping main's prompt cap (24 tokens), two Core ML workers
  and `loadPipelineModel`, and taking Miguel's decode options and GPU escape hatch
  (`defaults write io.github.tamibot.klip whisperComputeUnits gpu`).
- 15-Dec: CI moves to `macos-15`. The macOS 14 floor is enforced by `Package.swift`, not by the runner.

## Prompt to continue
```
Resume Klip (tamibot/klip, public repo). Read HANDOFF.md, README.md and DESIGN.md.
First decision: PR #11 (fix/macos27): check its CI on macos-15, then the questions in HANDOFF.md.
Build and test only on a Mac (./test.sh, ./install.sh). Clone outside iCloud. Never commit secrets.
```
