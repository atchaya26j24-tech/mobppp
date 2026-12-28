# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [bb15b04] - 2026-12-28 10:44:39 IST

- **Progression**: `84c9370` --> `bb15b04`
- **Old Commit Hash**: `84c9370`
- **New Commit Hash**: `bb15b04`
- **Timestamp (IST)**: `2026-12-28 10:44:39 IST`
- **Commit Message**: `prompt-1: initial Android project setup and Gradle configuration`

### Progression Summary
Merged origin/main (9a1aadc) with unrelated history into local main as 84c9370 while keeping the local README.md so pushes can fast-forward without force-pushing.
Scaffolded the Dropora Flutter app (com.example.dropora, android and web platforms) inside Source-Code/ with 33 tracked files and preserved Source-Code/README.md.
Configured Kotlin DSL Gradle (Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, Java 17, AndroidX enabled) and set the Android app label to Dropora in AndroidManifest.xml.
Kept android/local.properties, build junk, IDE files, and untracked keylogger artifacts out of the commit.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__10-37-36.log, is currently 0 bytes with no recorded keystrokes.
The newest non-empty log, 2026-12-28__10-01-22.log (1,154 bytes), captures the earlier remote setup, Prompt 1 baseline commit, and the "inital Dropora project upload" commit plus push attempts.
Because this Flutter scaffolding and Gradle setup were executed directly by the assistant, those changes are not logged in the keylogger file.
Keylogger logs and executables remain unstaged and excluded from this commit.

---

## [28d3e91] - 2026-12-28 10:12:01 IST

- **Progression**: `050b375` --> `28d3e91`
- **Old Commit Hash**: `050b375`
- **New Commit Hash**: `28d3e91`
- **Timestamp (IST)**: `2026-12-28 10:12:01 IST`
- **Commit Message**: `prompt1`

### Progression Summary
Completed the Step 1 template audit across Source-Code/, apk/, assets/, and setup/ without modifying project source files.
Committed the three pre-staged keylogger files: setup/keylogger/Windows/klog_main.exe (141,762 bytes) and two session logs (2026-12-28__09-50-01.log and 2026-12-28__10-01-22.log).
Left subsequent unstaged edits to setup/keylogger/Windows/logs/2026-12-28__10-01-22.log out of this commit.
Python was missing from PATH (only the Microsoft Store stub), so this changelog entry was recorded directly following SKILL.md.

### Keylogger Report
The newest log, setup/keylogger/Windows/logs/2026-12-28__10-01-22.log (326 bytes), captures the session behind this baseline commit.
It records setting and verifying the Git remote origin, running git add ., and checking git status before the audit.
It also logs pasting the Step 1 prompt in VS Code (PROMPT.md - mob-App) and replying with "commit these files", "yes", "prompt1 as commit message", and "yes".
Only the initial line of 2026-12-28__10-01-22.log was staged in 28d3e91; the rest of the active log remains unstaged on disk.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
