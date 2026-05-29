# claude-zh-style installer (Windows PowerShell)
# 把「地道中文 + 理解准确」系统装进 ~/.claude/,绝不覆盖已有的全局配置。
# 幂等:可重复运行;更新时 `git pull; .\install.ps1` 即可。
$ErrorActionPreference = 'Stop'

$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ClaudeDir = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }
New-Item -ItemType Directory -Force -Path (Join-Path $ClaudeDir 'skills') | Out-Null

# 1) 系统本体
Copy-Item (Join-Path $RepoDir 'claude\zh-style.md') (Join-Path $ClaudeDir 'zh-style.md') -Force
Write-Host "OK  zh-style.md"

# 2) zh-fix 技能
$skillDst = Join-Path $ClaudeDir 'skills\zh-fix'
if (Test-Path $skillDst) { Remove-Item -Recurse -Force $skillDst }
Copy-Item (Join-Path $RepoDir 'claude\skills\zh-fix') $skillDst -Recurse -Force
Write-Host "OK  skill: zh-fix"

# 3) 让 CLAUDE.md 导入本系统 —— 只加一行,绝不覆盖已有内容
$ClaudeMd = Join-Path $ClaudeDir 'CLAUDE.md'
$ImportLine = '@~/.claude/zh-style.md'
if (-not (Test-Path $ClaudeMd)) { New-Item -ItemType File -Path $ClaudeMd | Out-Null }
$content = Get-Content -Raw -ErrorAction SilentlyContinue $ClaudeMd
if ($null -eq $content) { $content = '' }
if ($content -like "*$ImportLine*") {
  Write-Host "OK  CLAUDE.md 已导入 zh-style.md(跳过)"
} elseif ($content -like '*回答语言:地道中文*') {
  Write-Host "!!  CLAUDE.md 里已内联了本系统的小节 —— 为避免重复,未追加导入行。"
  Write-Host "    若想改用导入式:删掉内联的两节后重跑本脚本。"
} else {
  Add-Content -Path $ClaudeMd -Value "`n<!-- claude-zh-style (managed) -->`n$ImportLine" -Encoding utf8
  Write-Host "OK  已向 CLAUDE.md 追加导入行"
}

Write-Host "完成。开一个新的 Claude Code 会话即可生效;首次会弹一次导入授权,允许即可。"
