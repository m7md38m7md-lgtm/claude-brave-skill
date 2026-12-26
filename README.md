# Brave for Claude Code

[بالعربي](#بالعربي)

A [Claude Code](https://code.claude.com/docs) skill that lets Claude work in **your own Brave browser** on Windows, with your tabs and your logins. Ask for something on a website, and Claude runs the whole task in one command: open, search, click, fill, read.

- **Fast.** Many steps run in one go. Opening Wikipedia, searching and reading the article took about 3 seconds in testing.
- **Starts Brave for you.** If Brave is closed, it opens it. If Brave is open without its debugging port, it restarts it once and brings your tabs back. Private windows do not come back.
- **Careful.** It stops before buttons that look final (buy, send, delete, agree) unless you asked for exactly that. It does not fill fields that look like a password, a login code, or a card or ID number: it puts the cursor there and you type. It leaves your own tabs alone unless the task is about one of them.

> [!WARNING]
> Brave runs with its debugging port open on your computer (`127.0.0.1:9222`). While it is open, any program on your computer can control Brave and use the accounts you are signed in to. To close the port, quit Brave completely and open it from its normal icon.

## Requirements

- Windows 10 or 11 (tested on 11)
- [Brave](https://brave.com/download/)
- [Node.js](https://nodejs.org/) 22 or later (tested on 24)
- [Git for Windows](https://git-scm.com/downloads/win)

## Install

```powershell
git clone https://github.com/m7md38m7md-lgtm/claude-brave-skill "$HOME/.claude/skills/brave"
```

Start a new Claude Code session. Type `/brave` and what you want, or just ask:

> /brave find the three cheapest 27-inch monitors on this shop and compare them

## Optional

**Open Brave with every new session.** Add this to `~/.claude/settings.json`. If you already have a `hooks` section, merge the two. It opens Brave minimized when it is closed, and does nothing when it is open.

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup",
        "hooks": [
          {
            "type": "command",
            "command": "node \"$HOME/.claude/skills/brave/brave.mjs\" --warm",
            "async": true,
            "timeout": 30
          }
        ]
      }
    ]
  }
}
```

**Use it for every website without typing `/brave`.** Add this to `~/.claude/CLAUDE.md`:

```markdown
For anything on a website or in the browser, load the `brave` skill first. Do not use the built-in browser pane or Playwright instead, unless I ask for them.
```

## How it works

Claude writes the steps, one per line, and `brave.mjs` runs them in Brave. You can run it yourself from Git Bash too:

```bash
node ~/.claude/skills/brave/brave.mjs <<'EOS'
open https://en.wikipedia.org
fill search = Riyadh
press Enter
read main 500
EOS
```

| File | What it is |
|---|---|
| `SKILL.md` | What Claude reads: every step, and when to stop and ask you |
| `brave.mjs` | Runs the steps. No packages to install |
| `brave-close.ps1` | Closes Brave the way Windows does at sign-out, so your tabs can be restored |

Set `BRAVE_PORT` to use a port other than 9222.

## Update or remove

```powershell
git -C "$HOME/.claude/skills/brave" pull
```

To remove it, delete `~/.claude/skills/brave` and anything you added from the Optional section.

## License

[MIT](LICENSE)

---

<div dir="rtl">

## بالعربي

مهارة لـ Claude Code تخلي Claude يشتغل على **متصفح Brave حقك** في ويندوز، بتبويباتك وحساباتك. تطلب منه شيء في موقع، وينفذ المهمة كاملة بأمر واحد: يفتح، يبحث، يضغط، يعبي، ويقرأ.

- **سريعة:** خطوات كثيرة بأمر واحد. فتح ويكيبيديا والبحث وقراءة المقال أخذ حوالي 3 ثواني في التجربة.
- **تشغّل Brave لحالها:** إذا كان مسكّر تفتحه. وإذا كان مفتوح بدون منفذ التحكم تعيد تشغيله مرة وحدة وترجّع تبويباتك. النوافذ الخاصة ما ترجع.
- **حذرة:** توقف قبل الأزرار اللي شكلها نهائي (شراء، إرسال، حذف، موافقة) إلا إذا طلبت هذا الشيء بالضبط. وما تعبي خانات كلمة المرور أو رمز الدخول أو رقم البطاقة أو الهوية: تحط المؤشر في الخانة وأنت تكتب. وما تلمس تبويباتك إلا إذا كانت المهمة عنها.

**انتبه:** Brave يشتغل ومنفذ التحكم مفتوح على جهازك. طول ما هو مفتوح، أي برنامج على جهازك يقدر يتحكم في Brave ويستخدم حساباتك المفتوحة. عشان تقفل المنفذ، سكّر Brave بالكامل وافتحه من أيقونته العادية.

**التركيب:** ثبّت [Node.js](https://nodejs.org/) (إصدار 22 أو أحدث) و[Git for Windows](https://git-scm.com/downloads/win)، ثم انسخ الأمر من قسم [Install](#install) وشغّله في PowerShell. بعدها افتح جلسة جديدة في Claude Code واكتب `/brave` ومعها طلبك.

**التشغيل التلقائي:** إذا تبي Brave يفتح مع كل جلسة، أو تبي Claude يستخدمه بدون ما تكتب `/brave`، انسخ الإضافات من قسم [Optional](#optional).

**الرخصة:** [MIT](LICENSE). تقدر تستخدمها وتعدلها وتنشرها، بشرط يبقى نص الرخصة معها.

</div>

---

Unofficial. Not affiliated with Brave Software or Anthropic.
