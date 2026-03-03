# Daily Study Skill for Claude Code

> 讓 AI 每天幫你搜尋、整理、寄送學習內容 — 打開信箱就能學。

一個 Claude Code 技能，自動從網路搜尋學習素材，整理成精美 HTML 郵件（中英對照），每天定時寄到你的信箱。

![License](https://img.shields.io/badge/license-MIT-green)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-blue)
![Node](https://img.shields.io/badge/node-v18%2B-brightgreen)

---

## Demo

每天收到的郵件長這樣：

```
📚 TOEIC 每日學習 - 2026-03-03 | 10 個高頻單字 + 練習題

┌─────────────────────────────────────────┐
│ 📚 今日 TOEIC 高頻單字（10 個）         │
│                                         │
│ 1. accommodate (v.) 動詞                │
│    中文定義：容納；提供住宿；配合       │
│    例句：The conference room can         │
│    accommodate up to 50 participants.   │
│                                         │
│ 2. itinerary (n.) 名詞                  │
│    中文定義：行程表；旅行計畫           │
│    ...                                  │
│─────────────────────────────────────────│
│ 📝 練習題（仿 TOEIC Part 5 選擇題）    │
│                                         │
│ Q1. The hotel can _______ groups of     │
│     up to 200 guests.                   │
│ (A) accommodate  (B) accumulate         │
│ (C) accompany    (D) accomplish         │
│                                         │
│ ✅ 解答：(A) accommodate                │
│    飯店可以「容納」最多 200 位賓客      │
└─────────────────────────────────────────┘
```

---

## Features

| 功能 | 說明 |
|------|------|
| **4 種內建主題** | TOEIC、IELTS、JLPT、Python（也支援自訂主題）|
| **每封 10 個重點** | 單字/技巧，含定義與例句 |
| **3 道練習題** | 選擇題 + 解答，鞏固記憶 |
| **中英對照** | 繁體中文解說，適合台灣使用者 |
| **定時自動寄送** | Windows Task Scheduler / macOS crontab |
| **Token 自動刷新** | 設定一次，永久運作 |

---

## Quick Start

### 1. 下載與安裝

**Windows：**
```powershell
git clone https://github.com/simon25382/daily-study-skill.git
cd daily-study-skill
powershell -ExecutionPolicy Bypass -File install.ps1
```

**macOS / Linux：**
```bash
git clone https://github.com/simon25382/daily-study-skill.git
cd daily-study-skill
bash install.sh
```

### 2. Gmail API 設定（只需一次）

1. 前往 [Google Cloud Console](https://console.cloud.google.com)
2. 建立專案 → 啟用 **Gmail API**
3. 建立「**OAuth 2.0 用戶端 ID**」（桌面應用程式）
4. 下載 JSON，重新命名為 `gcp-oauth.keys.json`
5. 放到 `~/.gmail-mcp/gcp-oauth.keys.json`
6. 前往「**OAuth 同意畫面 → 測試使用者**」加入你的 Gmail
7. 執行授權腳本：
   ```bash
   node ~/.claude/scripts/gmail-auth.js
   ```
8. 在瀏覽器開啟顯示的 URL → 登入 → 授權 → 完成

### 3. 使用

在 Claude Code 中輸入：

```
/daily-study
```

會問你 3 個問題：

| # | 問題 | 選項範例 |
|---|------|---------|
| 1 | 學習主題 | TOEIC / IELTS / JLPT / Python / 自訂 |
| 2 | 發送時間 | 08:00 AM / 12:00 PM / 18:00 PM / 只發送一次 |
| 3 | 收件信箱 | your-email@gmail.com |

選完後自動執行：**搜尋 → 生成內容 → 發送郵件 → 設定排程**

---

## How It Works

```
/daily-study
     │
     ▼
┌─ Step 0 ─┐    ┌─ Step 1 ─┐    ┌─ Step 2 ─┐    ┌─ Step 3 ─┐    ┌─ Step 4 ─┐
│ 問 3 題   │ → │ WebSearch │ → │ AI 彙整   │ → │ 生成 HTML │ → │ Gmail 發送│
│ 主題/時間 │    │ 搜尋素材  │    │ Top 10    │    │ 精美郵件  │    │ 直接寄出  │
│ /信箱     │    │           │    │ + 3 題    │    │           │    │ + 排程    │
└───────────┘    └───────────┘    └───────────┘    └───────────┘    └───────────┘
```

---

## File Structure

```
daily-study-skill/
├── README.md                  # 本文件
├── SKILL.md                   # 技能定義（安裝時複製到 ~/.agents/skills/）
├── install.ps1                # Windows 一鍵安裝
├── install.sh                 # macOS/Linux 一鍵安裝
└── scripts/
    ├── send-gmail.js          # Gmail API 發送（自動刷新 Token）
    ├── gmail-auth.js          # OAuth 授權設定（只需執行一次）
    ├── run-daily-study.ps1    # Windows Task Scheduler 排程腳本
    └── run-daily-study.sh     # macOS/Linux crontab 排程腳本
```

---

## Requirements

- [Node.js](https://nodejs.org/) v18+
- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code)（`npm install -g @anthropic-ai/claude-code`）
- Google Cloud 專案（啟用 Gmail API）

---

## Troubleshooting

| 問題 | 解決方式 |
|------|---------|
| `Email sent!` 沒出現 | 執行 `node ~/.claude/scripts/gmail-auth.js` 重新授權 |
| Token 過期 | `send-gmail.js` 會自動刷新，無需手動處理 |
| 排程沒有執行 | 檢查 Task Scheduler：`Get-ScheduledTask -TaskName 'Daily Study Email'` |
| 日誌在哪裡 | `~/.claude/logs/daily-study.log` |

---

## License

MIT — 歡迎自由使用、修改與分享。
