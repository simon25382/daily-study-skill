# Daily Study Skill for Claude Code

A Claude Code skill that automatically searches for study material, formats it into a beautiful HTML email, and sends it to you daily.

## Features

- **4 built-in topics**: TOEIC, IELTS, JLPT, Python (or custom)
- **10 key items** per email with definitions and examples
- **3 practice questions** with answer key
- **Bilingual** (English + Traditional Chinese)
- **Scheduled delivery** via Task Scheduler (Windows) or crontab (macOS/Linux)
- **Auto token refresh** — set it and forget it

## Quick Start

### 1. Install

**Windows:**
```powershell
git clone https://github.com/<your-username>/daily-study-skill.git
cd daily-study-skill
powershell -ExecutionPolicy Bypass -File install.ps1
```

**macOS/Linux:**
```bash
git clone https://github.com/<your-username>/daily-study-skill.git
cd daily-study-skill
bash install.sh
```

### 2. Gmail API Setup (one-time)

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Create a new project
3. Enable **Gmail API**
4. Go to **APIs & Services > Credentials**
5. Create **OAuth 2.0 Client ID** (Desktop App type)
6. Download the JSON file, rename to `gcp-oauth.keys.json`
7. Place it at `~/.gmail-mcp/gcp-oauth.keys.json`
8. Go to **OAuth consent screen > Test users** and add your Gmail address
9. Run the auth script:
   ```
   node ~/.claude/scripts/gmail-auth.js
   ```
10. Open the URL in browser, sign in, and authorize

### 3. Use

In Claude Code:
```
/daily-study
```

You'll be asked 3 questions:
| # | Question | Example |
|---|----------|---------|
| 1 | Topic | TOEIC / IELTS / JLPT / Python / Custom |
| 2 | Send time | 08:00 AM / 12:00 PM / 只發送一次 |
| 3 | Email | your-email@gmail.com |

Then it automatically: searches → generates content → sends email → sets up schedule.

## File Structure

```
daily-study-skill/
├── README.md              # This file
├── install.ps1            # Windows installer
├── install.sh             # macOS/Linux installer
├── SKILL.md               # Skill definition (copied to ~/.agents/skills/)
└── scripts/
    ├── send-gmail.js      # Gmail API sender with auto token refresh
    ├── gmail-auth.js      # One-time OAuth setup
    ├── run-daily-study.ps1  # Windows Task Scheduler runner
    └── run-daily-study.sh   # macOS/Linux crontab runner
```

## Requirements

- [Node.js](https://nodejs.org/) v18+
- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code) (`npm install -g @anthropic-ai/claude-code`)
- A Google Cloud project with Gmail API enabled

## License

MIT
