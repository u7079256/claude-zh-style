#!/usr/bin/env sh
# claude-zh-style installer (Linux / macOS)
# 把「地道中文 + 理解准确」系统装进 ~/.claude/,绝不覆盖已有的全局配置。
# 幂等:可重复运行;更新时 `git pull && ./install.sh` 即可。
set -eu

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
mkdir -p "$CLAUDE_DIR/skills"

# 1) 系统本体
cp "$REPO_DIR/claude/zh-style.md" "$CLAUDE_DIR/zh-style.md"
echo "OK  $CLAUDE_DIR/zh-style.md"

# 2) 所有技能(目录丢进去即可被发现,无需注册)
for d in "$REPO_DIR"/claude/skills/*/; do
  [ -d "$d" ] || continue
  name="$(basename "$d")"
  rm -rf "$CLAUDE_DIR/skills/$name"
  cp -R "$d" "$CLAUDE_DIR/skills/$name"
  echo "OK  skill: $name"
done

# 3) 记下本仓库位置,供 zh-sync 技能「帮我更新」时定位
printf '%s\n' "$REPO_DIR" > "$CLAUDE_DIR/.zh-style-repo"
echo "OK  recorded repo path -> $CLAUDE_DIR/.zh-style-repo"

# 4) 让 CLAUDE.md 导入本系统 —— 只加一行,never clobber 已有内容
CLAUDE_MD="$CLAUDE_DIR/CLAUDE.md"
IMPORT_LINE="@~/.claude/zh-style.md"
[ -f "$CLAUDE_MD" ] || : > "$CLAUDE_MD"
if grep -qF "$IMPORT_LINE" "$CLAUDE_MD"; then
  echo "OK  CLAUDE.md 已导入 zh-style.md(跳过)"
elif grep -qF "回答语言:地道中文" "$CLAUDE_MD"; then
  echo "!!  CLAUDE.md 里已内联了本系统的小节 —— 为避免重复,未追加导入行。"
  echo "    若想改用导入式:删掉内联的「地道中文 / 理解准确」两节后重跑本脚本。"
else
  printf '\n<!-- claude-zh-style (managed) -->\n%s\n' "$IMPORT_LINE" >> "$CLAUDE_MD"
  echo "OK  已向 CLAUDE.md 追加导入行"
fi

echo "完成。开一个新的 Claude Code 会话即可生效;首次会弹一次导入授权,允许即可。"
