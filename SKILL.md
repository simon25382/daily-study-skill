# daily-study

A configurable skill that searches the web for study material on any topic, formats a daily learning email, sends it, and optionally sets up a recurring schedule.

## Metadata

- **name**: daily-study
- **description**: User-invoked via `/daily-study`. Searches web for study content, formats a bilingual email, sends it, and can schedule daily delivery.
- **disable-model-invocation**: true
- **allowed-tools**: WebSearch, Bash, Write, AskUserQuestion

---

## Instructions

### Step 0 — Quick Setup (3 Questions)

When invoked, first use **AskUserQuestion** to ask the user these 3 questions in a single call:

**Question 1 — Topic**
- question: "要搜尋什麼學習主題？"
- header: "主題"
- options:
  - label: "TOEIC 多益單字 (Recommended)"
    description: "搜尋 TOEIC 高頻單字、商務英語詞彙與 Part 5/6 練習題"
  - label: "IELTS 雅思單字"
    description: "搜尋 IELTS 學術與一般英語高頻詞彙"
  - label: "日文 JLPT N3-N1"
    description: "搜尋 JLPT 高頻單字與文法"
  - label: "Python 每日技巧"
    description: "搜尋 Python 實用技巧、標準庫用法與最佳實踐"
- multiSelect: false

**Question 2 — Send Time**
- question: "每天幾點發送？"
- header: "發送時間"
- options:
  - label: "08:00 AM (Recommended)"
    description: "早上 8 點，通勤時段學習"
  - label: "12:00 PM"
    description: "中午 12 點，午休時段學習"
  - label: "06:00 PM"
    description: "下午 6 點，下班後學習"
  - label: "只發送一次"
    description: "立即發送，不設定排程"
- multiSelect: false

**Question 3 — Email**
- question: "發送到哪個信箱？（可選 Other 輸入自訂信箱）"
- header: "收件信箱"
- options:
  - label: "simon25382@gmail.com (Recommended)"
    description: "預設收件信箱"
  - label: "eminem32320@gmail.com"
    description: "寄件帳號同時收一份"
- multiSelect: false

---

### Step 1 — Search Phase

Based on the user's **Topic** selection, run 3 WebSearch queries:

**TOEIC 多益單字：**
1. `TOEIC 高頻單字 {current_year}`
2. `TOEIC most common vocabulary words {current_year}`
3. `TOEIC part 5 6 7 frequent words grammar`

**IELTS 雅思單字：**
1. `IELTS academic vocabulary high frequency {current_year}`
2. `IELTS 雅思高頻單字 {current_year}`
3. `IELTS reading writing essential words band 7`

**日文 JLPT N3-N1：**
1. `JLPT N2 高頻單字 {current_year}`
2. `JLPT vocabulary list N2 N1 most common`
3. `JLPT 文法 N2 頻出問題`

**Python 每日技巧：**
1. `Python tips and tricks {current_year}`
2. `Python standard library useful functions`
3. `Python best practices clean code`

If the user chose a **custom topic** (Other), generate 3 relevant search queries for that topic.

---

### Step 2 — Aggregate & Format Content

Select the **top 10 items** from search results (words, tips, or concepts depending on topic).

For each item, prepare:
- Title (English + Chinese if applicable)
- Definition / Explanation
- Example sentence or code snippet

Also create **3 practice questions** relevant to the topic:
- Language topics: fill-in-the-blank multiple choice (A/B/C/D) with answer key and Chinese explanations
- Technical topics: code output prediction or best practice quiz with Chinese explanations

---

### Step 3 — Generate HTML Email

Use the following HTML template structure. Adapt the emoji and section titles based on the chosen topic:

| Topic | Emoji | Section Title |
|-------|-------|---------------|
| TOEIC | 📚 | 今日 TOEIC 高頻單字 |
| IELTS | 📖 | 今日 IELTS 高頻單字 |
| JLPT  | 🇯🇵 | 今日 JLPT 高頻單字 |
| Python| 🐍 | 今日 Python 技巧 |
| Other | 💡 | 今日學習重點 |

```html
<html><head><style>
body{font-family:'Segoe UI',Arial,sans-serif;max-width:680px;margin:0 auto;color:#333;background:#f9f9f9}
.container{background:#fff;padding:28px 32px;border-radius:8px;box-shadow:0 2px 8px rgba(0,0,0,.07)}
h2{color:#1a3a6b;border-bottom:2px solid #0066cc;padding-bottom:8px}
.date{color:#888;font-size:.95em;margin-top:-8px;margin-bottom:20px}
.word-card{border-left:4px solid #0066cc;padding:10px 16px;margin:16px 0;background:#f0f6ff;border-radius:0 6px 6px 0}
.word-title{font-size:1.1em;color:#1a3a6b;margin:0 0 4px}
.pos{color:#0066cc;font-style:italic;font-size:.9em}
.cn{margin:4px 0}
.example{color:#555;font-style:italic;margin:4px 0 0}
.quiz-section{background:#fff8e1;border:1px solid #ffe082;border-radius:8px;padding:20px 24px;margin-top:28px}
.question{margin:16px 0 8px}
.options{color:#444;line-height:1.9}
.answer-section{background:#e8f5e9;border:1px solid #a5d6a7;border-radius:8px;padding:16px 24px;margin-top:20px}
.answer-line{margin:6px 0}
hr{border:none;border-top:1px solid #e0e0e0;margin:28px 0}
.footer{color:#aaa;font-size:.85em;text-align:center;margin-top:20px}
</style></head><body>
<div class="container">
  <h2>[emoji] [Section Title]（10 個）</h2>
  <p class="date">日期：[YYYY-MM-DD] ｜ 每日學習</p>

  <!-- 10 content cards -->
  <div class="word-card">
    <p class="word-title">[number]. [Title] <span class="pos">([part of speech])</span></p>
    <p class="cn"><strong>中文定義：</strong>[Chinese definition]</p>
    <p class="example"><strong>例句：</strong><em>[Example]</em></p>
  </div>
  <!-- repeat for all 10 -->

  <hr>
  <div class="quiz-section">
    <h2>📝 練習題</h2>
    <p style="color:#777;margin-top:-8px;font-size:.9em">請選出最適合的答案</p>
    <!-- 3 questions with (A)(B)(C)(D) options -->
  </div>

  <div class="answer-section">
    <h3>✅ 解答</h3>
    <!-- answers with Chinese explanations -->
  </div>

  <hr>
  <p class="footer">每日學習 · 自動發送 · 繁體中文版</p>
</div>
</body></html>
```

- 繁體中文 for all Chinese text
- Keep examples professional and contextually relevant to the topic

---

### Step 4 — Save & Send Email

Determine the scripts directory dynamically:
- Scripts path: `~/.claude/scripts/` (expand `~` to user's home directory)

1. Use **Write** to save the HTML email to `~/.claude/scripts/email-body.html`

2. Use **Bash** to send:
   ```
   node ~/.claude/scripts/send-gmail.js "[user's email]" "[emoji] [Topic] 每日學習 - [YYYY-MM-DD] | 10 個重點 + 練習題" ~/.claude/scripts/email-body.html
   ```
   On Windows, expand `~` to `$USERPROFILE` or `C:\Users\<username>`.

3. Confirm success: output must contain `Email sent! Message ID:`.

---

### Step 5 — Schedule (if not "只發送一次")

If the user selected a specific send time, set up a recurring schedule:

**Windows (Task Scheduler):**
```powershell
powershell.exe -NoProfile -Command "
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument '-WindowStyle Hidden -NonInteractive -File \"$env:USERPROFILE\.claude\scripts\run-daily-study.ps1\"'
$trigger = New-ScheduledTaskTrigger -Daily -At '[USER_SELECTED_TIME]'
$settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit (New-TimeSpan -Minutes 10) -StartWhenAvailable
Register-ScheduledTask -TaskName 'Daily Study Email' -Action $action -Trigger $trigger -Settings $settings -RunLevel Limited -Force
"
```

**macOS/Linux (crontab):**
```bash
(crontab -l 2>/dev/null; echo "[CRON_TIME] ~/.claude/scripts/run-daily-study.sh") | crontab -
```

Confirm the task was registered.

---

## Notes

- Always use today's actual date in the subject line and email body
- The email should be self-contained — no external links
- 繁體中文 for all Chinese text
- Each daily run should try to pick DIFFERENT words/tips from previous days
- The send-gmail.js script auto-refreshes expired tokens
