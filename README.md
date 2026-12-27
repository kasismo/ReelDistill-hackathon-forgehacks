# ReelDistill

> **Turn saved Instagram Reels into grounded, hype-free knowledge briefs — without sending passwords, scraping accounts, or burning tokens.**

Built for **ForgeHacks December 2026** | Track: **AI + Education** | License: **MIT**

---

## What It Does

Students and builders save dozens of educational Instagram Reels "for later" and never watch them again. **ReelDistill** turns that saved pile into one concise, grounded brief using a **single Gemini API key**:

- **Zero-credential ingestion:** Upload your official Meta `.zip` export (reads only `saved_posts`), or paste public Reel URLs. No Instagram login required.
- **Incremental history:** Tracks already-processed Reel IDs in your OS App Data folder so re-uploading a newer export skips old videos.
- **Anti-hype synthesis:** Uses local `ffmpeg` filtering, frame deduplication, `TF-IDF`, and `K-Means++` clustering *before* calling Gemini — merging duplicates, flagging clickbait as **Filtered Noise**, and citing sources inline (`[S#]`).
- **Simple BYOK setup:** Paste your **Gemini API key** directly inside the app UI (`☰` → **API Keys**). No `.env` files or terminal variables needed.

---

## Prerequisites

Make sure these are installed before running:

- **Git**
- **Java 17+** (JDK)
- **Maven**
- **FFmpeg** (available on your `PATH`)
- A **Google Gemini API key** from [Google AI Studio](https://www.google.com/search?q=https%3A%2F%2Faistudio.google.com%2Fapikey)

Quick check (works in any terminal):
```bash
git --version
java -version
mvn -version
ffmpeg -version
```

---

## How to Run (One App, One Terminal)

*(Replace `<REPO_URL>` with your GitHub repository URL.)*

### Windows (PowerShell)
```powershell
# 1. Install prerequisites (skip any you already have)
winget install --id Git.Git -e
winget install --id EclipseAdoptium.Temurin.17.JDK -e
winget install --id Apache.Maven -e
winget install --id Gyan.FFmpeg -e
```
*(Close and reopen PowerShell after installing.)*

```powershell
# 2. Clone and run
cd $HOME\Documents
git clone <https://github.com/kasismo/ReelDistill-hackathon-forgehacks> ReelDistill
cd $HOME\Documents\ReelDistill
mvn spring-boot:run
```

### macOS (Terminal)
```bash
# 1. Install prerequisites
brew install git openjdk@17 maven ffmpeg

# 2. Clone and run
cd "$HOME/Documents"
git clone <https://github.com/kasismo/ReelDistill-hackathon-forgehacks> ReelDistill
cd "$HOME/Documents/ReelDistill"
mvn spring-boot:run
```

### Linux (Ubuntu / Debian)
```bash
# 1. Install prerequisites
sudo apt update
sudo apt install -y git openjdk-17-jdk maven ffmpeg

# 2. Clone and run
cd "$HOME"
git clone <https://github.com/kasismo/ReelDistill-hackathon-forgehacks> ReelDistill
cd "$HOME/ReelDistill"
mvn spring-boot:run
```

---

## First Launch

1. Open **`http://localhost:8080`** in your browser.
2. Add your **Gemini API key** when prompted (or from `☰` → **API Keys**). The key stays locally on your machine — nothing runs until you add it.
3. Upload your Meta `.zip` export (Meta Accounts Center → *Download your information* → *Saved* → JSON) or paste public Reel URLs.

---

## Where Processed Reels Are Saved

Your processed Reel ID ledger (`processed_reels.json`) is stored outside `Temp` so it never gets wiped on cleanup:

| OS | Folder |
| :--- | :--- |
| **Windows** | `%APPDATA%\ReelDistill\` |
| **macOS** | `~/Library/Application Support/ReelDistill/` |
| **Linux** | `~/.local/share/reeldistill/` |

---

## Quick Troubleshooting

- **`mvn` / `ffmpeg` not found:** Close and reopen your terminal after installing so `PATH` updates.
- **Java version error:** Confirm `java -version` shows **17 or higher**.
- **Wrong directory:** Always run `mvn spring-boot:run` from inside the `ReelDistill` folder (`pwd` should end in `ReelDistill`).

---

## License

MIT
