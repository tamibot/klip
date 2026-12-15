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
| `main` | #11 merged on 15-Dec (merge commit b5d3d32). Builds with only the Command Line Tools on macOS 27, against the macOS 27 SDK. No open PRs. |
| Miguel's work | All in `main`: his `mike/macos27` branch, his area-text PR #10 (closed as merged by #11) and the `@StateVar` fix from his fork's PR integralmarketingmx/klip#4. His fork has no pushes since 13-Oct; its PR #2 (July, old tree) is obsolete, because everything in it is already here. |
| CI | `macos-15` (`macos-14` has no runners left: its jobs were cancelled within a second, so CI didn't run from 2-Nov to 15-Dec). Release build plus 93 tests in 16 suites. |
| Installed app (owner's Mac) | Built 15-Dec from #11's head f134287 (the same code as `main`), stamped `sdk 27.2`, signed with the stable local identity "Klip Code Signing". Running; history intact. The two previous builds are zipped outside the repo; unzipped, they would count as stray bundles. |
| Whisper model | Not on disk. The first voice note downloads ~0.6 GB (Large v3 Turbo compact) into `~/Documents/huggingface/...` (see question 1). |
| Website | GitHub Pages serves `main:/docs` (tamibot.github.io/klip). `main` is unprotected: a push to `docs/` publishes at once. |
| Releases | The latest GitHub release is v0.4 (15-Jun: MIT, OpenAI transcription, old shortcuts). The app is 0.6 and differs (see question 4). |

### macOS 27 and the Command Line Tools: the two rules
- **`@StateVar`, never `@State`, in views.** The macOS 27 SDK makes `@State` a macro whose plugin (SwiftUIMacros) ships only
  with Xcode. `StateVar` (`Sources/Klip/UI/StateCompat.swift`) names the same `State` property wrapper. `./build.sh` stops
  on a stray `@State`, because CI builds with Xcode and would not notice one.
- **swift-testing's macro plugin** moved to `…/host/plugins/testing` in CLT 27. `./test.sh` passes that path; plain
  `swift test` without it fails with `TestingMacros` not found.
- `build.sh` also stamps the real SDK version into the binary: Xcode 27's `swift build` was reported to stamp 14.0, which
  makes AppKit draw the pre-macOS 26 look. The build fails if the stamp and the SDK disagree.

## Local copies
- Owner's Mac: the old working copy was archived on 19-Nov into an iCloud-synced folder (exact path in the owner's private
  notes). Its `.git` is almost entirely evicted by iCloud, so git hangs there: use a fresh clone. Verified 15-Dec: its
  tracked files match 3176f39 byte for byte; nothing unpushed. Untracked extras: `.claude/settings.local.json` (8 permission
  rules, no secrets) and two third-party skills listed in `skills-lock.json` (`emilkowalski/skills` → apple-design,
  `avdlee/swiftui-agent-skill` → swiftui-expert-skill), reinstallable with `npx skills`.
- PC (Windows): read-only reference; Klip does not build on Windows.

## Restore on a new Mac
1. `xcode-select --install`, then `git clone https://github.com/tamibot/klip ~/Developer/klip`. Keep it outside iCloud.
2. `./test.sh` (expect 93 tests in 16 suites), then `./install.sh`. The first run creates the "Klip Code Signing" identity in
   the login keychain. Nothing to copy over: a new identity just means granting Screen Recording, Accessibility and
   Microphone again. Expect a keychain prompt to let `codesign` use that key (choose Always Allow). If signing fails with
   errSecInternalComponent, `install.sh` prints the `security set-key-partition-list` command to run. If `/Applications`
   isn't writable, it uses `sudo`. A fresh install sets the transcription language to Spanish (`es`); change it in Preferences.
3. `./doctor.sh` lists what still needs the user.
4. User data lives in `~/Library/Application Support/Klip` (history, images, audio). It is local only and never synced:
   see question 3.

## Map of `Sources/Klip`
`App` (entry, settings, hotkeys, localization, login item) · `Audio` (recorder, WhisperKit transcriber, meetings) ·
`Capture` (region, scrolling and screen capture) · `Clipboard` (history, storage, credential detection, vocabulary) ·
`Editor` (annotation canvas and model) · `UI` (panel, preferences, welcome, `StateCompat`). Tests: `Tests/KlipTests`, pure logic.

## Pending questions (owner's decision)
1. **Where does the Whisper model live?**
   - Context: WhisperKit downloads into `~/Documents`, which is synced and evicted by iCloud on the owner's Mac. An evicted
     model makes the first transcription hang while it downloads again.
   - Options: (a) leave it; (b) a small PR passing `downloadBase` = `~/Library/Application Support/Klip/models`, with the
     model check in `LocalTranscriber.localModelFolder` pointed at the same place; (c) turn off Desktop & Documents sync.
   - Recommendation: (b). It fixes the issue for every user and leaves iCloud settings alone.
   - Missing: the owner's OK to open that PR.
2. **Delete the archived working copy?** Nothing unique is in it (verified above). It sits in iCloud, and deleting it there
   also deletes it from iCloud, so it waits for the owner. Recommendation: delete it once a clone in `~/Developer/klip` exists.
3. **Back up the history?**
   - Context: `~/Library/Application Support/Klip` (about 289 MB) holds clipboard history, which can include things Klip flags
     as credentials.
   - Options: (a) no backup, as today; (b) encrypted local backup (Time Machine or an encrypted disk image); (c) a cloud drive.
   - Recommendation: (a) or (b). Never (c) unencrypted.
4. **Stale release.** The "Latest" release v0.4 describes a different app (MIT license, OpenAI transcription).
   - Options: (a) publish a source-only release v0.7 with notes and no binaries, since Klip is built locally on purpose
     (see README); (b) mark v0.4 as a pre-release; (c) leave it.
   - Recommendation: (a). Publishing is public, so it waits for the owner's OK.
5. **Thank Miguel?** His work is merged and credited (his commits and a `Co-Authored-By` on the `@StateVar` port), and #10
   closed as merged. A note to him is the owner's call.
6. **Low-risk leftovers in public history.** PR #10's description links a private claude.ai session (Miguel's text). The
   old bundle ids `com.proper.*` stay in the migration code on purpose. A planning file deleted in July is still in git
   history. Recommendation: leave all three. Rewriting history is destructive and breaks forks.

## Decisions
- 21-Jul: relicensed from MIT to Apache-2.0 (#7); hardened clipboard HTML and backup import (#9).
- 12-Nov: Miguel's `mike/macos27` merged into #11. `LocalTranscriber.swift` keeps main's prompt cap (24 tokens), two Core ML
  workers and `loadPipelineModel`, and takes Miguel's decode options (timestamps always on, VAD only over 60 s, retries) and
  his GPU escape hatch (`defaults write io.github.tamibot.klip whisperComputeUnits gpu`).
- 15-Dec: `@StateVar` (from integralmarketingmx/klip#4) instead of building against the macOS 26 SDK: the fallback depended on
  the CLT still shipping that SDK. CI moved to `macos-15`; the macOS 14 floor is enforced by `Package.swift`, not the runner.
  #11 merged with a merge commit so Miguel's commits land as they are.
- 15-Dec: the duplicate login item under the old id `com.proper.klip` is gone from the owner's Mac.

## Prompt to continue
```
Resume Klip (tamibot/klip, public repo). Read HANDOFF.md, README.md and DESIGN.md.
Then the pending questions in HANDOFF.md, starting with where the Whisper model lives.
Build and test only on a Mac (./test.sh, ./install.sh). Use @StateVar, not @State. Clone outside iCloud. Never commit secrets.
```
