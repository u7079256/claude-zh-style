# INSTALL —— 给 Claude Code / AI agent 的安装说明

> 当用户说「帮我安装 claude-zh-style」「装一下我的中文系统」之类时,按下面执行。
> 目标:把「地道中文 + 理解准确」全局行为 + `zh-fix` 技能装进**当前机器**的 `~/.claude/`。
> **幂等**;**绝不覆盖**用户已有的 `~/.claude/CLAUDE.md`(脚本只追加一行)。

## 一步到位(优先这条)

**Linux / macOS:**
```sh
git clone https://github.com/u7079256/claude-zh-style.git && sh claude-zh-style/install.sh
```

**Windows (PowerShell):**
```powershell
git clone https://github.com/u7079256/claude-zh-style.git; powershell -ExecutionPolicy Bypass -File .\claude-zh-style\install.ps1
```

> 仓库已经克隆过了?直接在仓库根目录跑 `sh install.sh`(或 `.\install.ps1`)即可。

## 脚本做了什么(供你核对,不要手动再做一遍)
1. `cp claude/zh-style.md` → `~/.claude/zh-style.md`
2. `cp -r claude/skills/zh-fix` → `~/.claude/skills/zh-fix`
3. 向 `~/.claude/CLAUDE.md` 追加一行 `@~/.claude/zh-style.md`(已存在、或已内联本系统则跳过)

## 装完务必告诉用户
- **重启 / 新开一个 Claude Code 会话** —— 当前会话不会重新加载新装的技能与 CLAUDE.md,不重开等于没生效。
- 新会话首次会**弹一次导入授权**(因为 CLAUDE.md 里出现了 `@` 导入),允许即可。
- 验证:问一句中文看回答顺不顺,或敲 `/zh-fix` 看技能在不在。

## 红线
- 不要 `sudo`;只动当前用户的 `~/.claude/`。
- 不要覆盖或重写用户已有的 `~/.claude/CLAUDE.md` —— 脚本只追加一行,守住这个保证。
- 不要去同步用户的 memory 记录文件(`answer-style.md` / `user-profile.md`)—— 那是每台机器本地增长的状态。
