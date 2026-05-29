# claude-zh-style

让 Claude Code **用地道中文回答中文问题**、并且**更准确地读懂中文指令**的一套全局配置。
为「英文能力强于中文」的前沿模型(如 Claude Opus)设计,**不靠**「翻成英文想完再翻回来」那种翻译环路。

一句话:**问题出在「写」和「读」,不在「想」。** 推理在模型内部是跨语言共享的;对中文的可测损伤集中在
**表层措辞 + 词汇检索**(输出端)和**语用理解**(输入端)。所以本系统只在这两端下功夫,而不去搬动推理。

## 两条腿

| 线 | 解决 | 常驻纪律(每轮自动) | 会增长的账本 | 强力按钮 |
|---|---|---|---|---|
| **质量线** | 翻译腔、生造词 | 发出前单遍表层校订 + 术语表(代码/精度不碰) | 项目 memory `answer-style.md` 的纠正记录 | `/zh-fix` |
| **理解准确线** | 读偏中文指令 | 按「读错代价」决定要不要挑明假设;不每轮复述 | 项目 memory `user-profile.md` 的「他说A其实要B」 | —(直接说「你理解错了」即触发改+记) |

两条账本就是让模型慢慢「心有灵犀」的燃料:你纠正得越随手,它越懂你。**这是渐近变好(同一个坑只踩一次),不是开关一开就满分。**

## 安装

> 也可以直接对一个 Claude Code 会话说:**「帮我克隆并安装 https://github.com/u7079256/claude-zh-style」** —— 它会按 [INSTALL.md](INSTALL.md) 自动执行。

```sh
# Linux / macOS(服务器),一行搞定:
git clone https://github.com/u7079256/claude-zh-style.git && sh claude-zh-style/install.sh
```
```powershell
# Windows,一行搞定:
git clone https://github.com/u7079256/claude-zh-style.git; powershell -ExecutionPolicy Bypass -File .\claude-zh-style\install.ps1
```

安装脚本做三件事,**幂等、绝不覆盖你已有的 `~/.claude/CLAUDE.md`**:
1. 把 `claude/zh-style.md` 拷到 `~/.claude/zh-style.md`;
2. 把 `zh-fix` / `zh-sync` 技能拷到 `~/.claude/skills/`,并记下本仓库位置(供 `zh-sync` 用);
3. 在 `~/.claude/CLAUDE.md` 末尾加**一行** `@~/.claude/zh-style.md`(已存在则跳过)。

装完**开一个新的 Claude Code 会话**;首次会弹一次导入授权,允许即可。

> 自定义 `CLAUDE_CONFIG_DIR` 的机器:脚本认这个环境变量,会装到对应目录。

## 用法

- **平时**:什么都不用做,两条腿自动跑。
- **中文写得烂**:`/zh-fix`(默认重写我上一条),或直接说「说人话 / 翻译腔太重 / 重写地道点」自动触发——深度重写 + 一遍对抗式复检,保技术含义、绝不碰代码。
- **我理解错了**:当场说「你理解错了,我是说…」——我改,并记进 `user-profile.md`。
- **看到具体的错**:点出来,我追加进对应账本;高频的提炼后写进 `claude/zh-style.md` 或 `skills/zh-fix/reference.md`,`git push` 后所有服务器 `git pull && install` 就都更新了。

## 更新

```sh
git pull
sh install.sh   # 重新拷贝即可;CLAUDE.md 的导入行不会重复添加
```

**或者直接对会话说**:「帮我更新中文系统:把 `X` 加进术语表」「把这条翻译腔加进清单」——`zh-sync` 技能会自动**改源文件 → 本机重装 → commit → push 到 GitHub**(先 `pull --rebase` 防冲突,绝不 force-push)。其它服务器之后 `git pull && install` 同步即可。

## 设计说明(为什么这么做)

- **不要翻译环路**:跨语言抽象本就共享(Wendler et al., ACL 2024;Semantic Hub, ICLR 2025),显式绕英文是多余的,而且「中→英→中」的双重表层转码恰恰在最薄弱处再灌一层翻译腔(Lost in Literalism, 2025)。
- **翻译腔是输出端现象**:中文句法偏离最大、且很大程度是微调期学来的死译(Guo et al. 2024;Lost in Literalism 2025)——所以用一道**单语**校订治,而非搬动推理。
- **生造词是词汇检索的概率赛跑**:整体术语锚点弱时,逐语素组合解码会赢——一份术语表 + 「不确定就留英文」的硬规则正好打断它。
- **理解偏差是输入端、且有天花板**:中文语用理解弱于英文(MultiPragEval, 2024);单轮防不住「自信的误读」,所以靠**事后记账**保证同一类只犯一次。
- **诚实边界**:以上机制证据多来自开源模型,Claude 闭源、未实测;大模型在中后层可能有语言专属处理(Lim et al. 2025),纯表层干预存在天花板。本系统是**机制驱动的设计**,靠你的实际纠正来收敛。

## 这个仓库装的 / 不装的

- ✅ 装:全局行为规则(`zh-style.md`)、`zh-fix` 技能。**跨机器、跨项目通用。**
- ❌ 不装:你某个项目专属的 memory / wiki。账本(纠正记录)是**每台机器本地增长**的状态,不随仓库同步;`memory-templates/` 只是可选的空模板,需要时手动塞进某个项目的 memory 目录。
