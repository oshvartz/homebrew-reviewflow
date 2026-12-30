# reviewFlow

[![Downloads](https://img.shields.io/github/downloads/oshvartz/homebrew-reviewflow/total)](https://github.com/oshvartz/homebrew-reviewflow/releases)

A client-side GitHub PR review tool with an IDE-like layout. Runs as a native desktop app on macOS with an encrypted vault that stores your tokens behind a master password.

![reviewFlow teaser](screenshots/reviewflow-teaser.gif)

## Video tour

Install, GitHub hosts, search, Markdown comments and more, in under two minutes (with sound):

https://github.com/user-attachments/assets/a05c73d1-9714-4a73-807e-f1a4e3503ff3

## Features

- **IDE-Style Layout** — Activity rail (Files, Conversation, History, Checks, Inbox), resizable sidebar, diff viewer, and PR details panel
- **PR Inbox** — Incoming, outgoing, and involved PRs in one place, with a repo filter (`⌘5` or `I`)
- **Diff Viewer** — Unified or side-by-side diffs with syntax highlighting, inline commenting, change-by-change navigation, in-file search (`⌘F` pre-fills the selected text), and copy-file-to-clipboard
- **Markdown Preview** — Changed Markdown files render as a preview you can comment on directly, block by block
- **Mermaid Diagrams** — Mermaid fenced code blocks in Markdown files, PR descriptions, and comments render as interactive diagrams with zoom and pan
- **Viewed-File Tracking** — Mark files as reviewed and track progress across the PR
- **Comment Threads** — Reply, resolve, and jump from any comment straight to its line in the code; outdated comments are grouped separately
- **Reviewer Filtering** — Filter comments and history by contributor
- **Extensionless File Support** — Diff viewer previews extensionless text files (e.g. `Makefile`, `Dockerfile`)
- **Checks** — CI results for the PR, with failing checks first (`⌘6`)
- **Keyboard Shortcuts** — `⌘K` open PR, `⌘1`–`⌘6` switch views, `⌘⏎` submit review (see **? Shortcuts** in the status bar)
- **Encrypted Vault** — AES-256-GCM encryption with Argon2 key derivation; unlocked with a master password
- **Multi-Host Support** — Store PAT tokens for multiple GitHub instances (github.com + Enterprise) in one vault
- **Persistent Login** — Vault auto-unlocks on app restart after entering your master password once
- **Deep links** — Open a PR in a new review window from Terminal, Automator, or other apps via the `reviewflow://` URL scheme (see [Deep links](#deep-links))

## Install + First Launch

```bash
brew tap oshvartz/reviewflow
brew install --cask reviewflow
```

Then open **reviewFlow.app** from Applications (or Spotlight).

### What the install does

Homebrew removes the macOS **quarantine flag** from `reviewFlow.app` after every install and upgrade. It runs this for you:

```bash
xattr -dr com.apple.quarantine /Applications/reviewFlow.app
```

- **Why:** the app is not notarized (no paid Apple Developer certificate). macOS flags every downloaded app, and while the flag is there it blocks reviewFlow on first launch or opens it to a blank window.
- **What it means for you:** macOS will not show its usual "downloaded from the internet" warning for reviewFlow, so install it only if you trust this source. Homebrew still checks the download against the SHA-256 in the cask.
- **What it does not touch:** only this flag, on this app. No system-wide security setting changes.

If the app is still blocked or opens blank, macOS did not let Homebrew make the change. Run the command above yourself.

## First-Time Setup

### 1. Create Your Master Password

On first launch you are prompted to create a master password. This password encrypts your token vault — choose something you won't forget, as it cannot be recovered.

### 2. Add a GitHub Host and Token

1. Click **"Sign in"** in the top bar.
2. Enter your GitHub host:
   - `github.com` for public GitHub
   - `your.enterprise.host` for GitHub Enterprise
3. Enter your Personal Access Token (PAT) with `repo` scope.
4. Click **"Authenticate"**.

### 3. Load a Pull Request

Pick a PR from the **Inbox**, or paste a full PR URL into the top bar (`⌘K`) and press **Enter**:

```
https://github.com/owner/repo/pull/123
https://your.enterprise.host/org/repo/pull/456
```

## Deep links

reviewFlow registers the custom URL scheme **`reviewflow://`**. The `pr` query parameter must be a **URL-encoded** full PR URL (`https://…/pull/N` for GitHub or GitHub Enterprise).

### Open from Terminal

```bash
open 'reviewflow://open?pr=https%3A%2F%2Fgithub.com%2Forg%2Frepo%2Fpull%2F123'
```

Replace the encoded segment with your own PR URL (encode spaces and special characters), or build the URL in the shell, for example:

```bash
PR_URL='https://github.com/org/repo/pull/123'
ENC=$(python3 -c 'import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1], safe=""))' "$PR_URL")
open "reviewflow://open?pr=${ENC}"
```

### Quick Action on macOS (Services)

Use a **Quick Action** so you can select a PR link in Safari, Slack, Mail, etc., and open it in reviewFlow.

1. Open **Automator** → **New Document** → **Quick Action** (on older macOS: **Service**).
2. Set **Workflow receives current** → **text** in **any application**.
3. Add **Run Shell Script** (Library → Utilities). Set shell to `/bin/bash` (or `/bin/zsh`) and **Pass input** → **as arguments**.
4. Paste:

```bash
#!/bin/bash

extract_pr_url() {
  echo "$1" | grep -oE 'https?://[^[:space:]"'"'"'<>]+/pull/[0-9]+' | head -1
}

# 1. Try «class URLD» clipboard type (set by browser/Slack "Copy Link")
CLIP_URL=$(osascript -e 'try
  set u to (the clipboard as «class URLD»)
  return u as text
on error
  return ""
end try' 2>/dev/null | tr -d '\r\n')
URL=$(extract_pr_url "$CLIP_URL")

# 2. Try plain clipboard
if [[ -z "$URL" ]]; then
  URL=$(extract_pr_url "$(pbpaste | tr -d '\r\n')")
fi

# 3. Try argument (works when selected text IS the URL)
if [[ -z "$URL" ]]; then
  URL=$(extract_pr_url "$1")
fi

if [[ -z "$URL" ]]; then
  osascript -e 'display alert "No PR URL found" message "Right-click the PR link, choose Copy Link, then trigger this action."'
  exit 1
fi

ENC=$(python3 -c 'import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1], safe=""))' "$URL")
open "reviewflow://open?pr=${ENC}"
```

5. Save (for example **Open in reviewFlow**).
6. Trigger the action:
   - **Selected text is the URL** (e.g. you selected `https://github.com/…/pull/123`): trigger directly.
   - **Labeled link in browser or Slack** (text says "Introduce Central Package Management"): right-click the link → **Copy Link**, then trigger the action.

The script checks the clipboard URL type set by browsers and Slack when you use Copy Link, then falls back to plain clipboard text, then to the selected text.

**Notes:** Install the app and run it at least once so macOS registers the URL scheme. If the app shows the vault lock screen first, unlock the vault; the PR opens after the main UI is ready.

## Update

```bash
brew upgrade --cask reviewflow
```

## Uninstall

```bash
brew uninstall --cask reviewflow
brew untap oshvartz/reviewflow
```
