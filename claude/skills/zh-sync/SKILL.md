---
name: zh-sync
description: 更新「地道中文」系统的术语表 / 翻译腔清单 / 规则,并同步到 GitHub —— 本地 + 远程一起更新。触发:用户说「帮我更新(中文系统 / 术语表)」「把 X 加进术语表」「把这条翻译腔加进清单」「X 应该保留英文」「同步一下 zh-style」「push 术语表」等。流程:改 claude-zh-style 仓库源文件 → 本机重装生效 → commit → push 到 origin。
---

# zh-sync:更新并同步「地道中文」系统

把用户要加的术语 / 翻译腔模式 / 规则改动,写进 claude-zh-style 仓库源文件,
**本地立即生效 + 推送到 GitHub**(其它服务器之后 `git pull && install` 就拿到了)。

## 1. 找到仓库($REPO)
按顺序定位 claude-zh-style 的克隆目录:
1. 读 `~/.claude/.zh-style-repo`(安装时写入的绝对路径)—— 有就用它;
2. 否则看当前工作目录是不是该仓库(含 `claude/zh-style.md` 且有 `.git`);
3. 否则在 `~`、常见盘符下找;
4. 仍找不到 → 问用户仓库在哪,或提示先 `git clone`。

## 2. 想清楚改哪个文件(按改动性质)
- **新术语 / 错误硬译反例** → `$REPO/claude/skills/zh-fix/reference.md` 对应表;若高频常用,**同时**加进 `$REPO/claude/zh-style.md` 的内联术语行(那行才是每轮常驻可见的)。
- **新翻译腔模式** → reference.md 的 16 项清单;高频的同时进 zh-style.md 的 6 条。
- **该保留英文的词** → 两处的 keep-English 清单。
- **规则 / 行为调整** → `$REPO/claude/zh-style.md` 对应小节。
保持原有表格 / 编号格式,插到合适位置,不动其它条目。

## 3. 先同步,避免冲突
`git -C "$REPO" pull --rebase`(别的机器可能先推过)。有冲突就**停下报告**,不要瞎合并。

## 4. 改文件
按第 2 步编辑。改完用一句话说清改了什么。

## 5. 本机立即生效
跑仓库里的安装脚本,让本机 `~/.claude/` 拿到更新:
- Linux/macOS:`sh "$REPO/install.sh"`
- Windows:`powershell -ExecutionPolicy Bypass -File "$REPO\install.ps1"`
（reference.md 是 `/zh-fix` 调用时才读,所以本会话内再调 `/zh-fix` 就能读到最新;常驻规则 zh-style.md 的改动要新开会话才加载。)

## 6. 推送远程
```
git -C "$REPO" add -A
git -C "$REPO" commit -m "zh-sync: <一句话说明加了什么>"   # 结尾带 Co-Authored-By 行
git -C "$REPO" push
```
push 若因鉴权失败 → 如实报告,让用户自己 push 或配置凭据。**绝不 force-push。**

## 7. 收尾
报告:改了哪些文件、commit 号、已 push。提醒其它服务器 `git pull && install` 即可同步。

## 红线
- push 前先 `pull --rebase`;**绝不 force-push**。
- 只改 claude-zh-style 仓库内的文件,不碰用户其它仓库。
- 一次 commit 一类改动,消息写清加了什么,保持可追溯。
- 找不到仓库或不确定改哪 → 先问,别猜着乱改。
