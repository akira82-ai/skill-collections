# Claude Code Skill Collections

角色化精选技能集合，一条命令安装适合你角色的 Claude Code 技能包。

## 快速开始

```bash
curl -sSL https://raw.githubusercontent.com/akira82-ai/skill-collections/main/install.sh | bash -s -- content-creator
```

## 可用集合

| 集合 | 说明 | 安装命令 |
|------|------|----------|
| content-creator | 内容创作者 | `... \| bash -s -- content-creator` |

## 本地安装

```bash
git clone https://github.com/agiray/skill-collections.git
cd skill-collections
bash install.sh content-creator
```

## 验证安装

```bash
bash collections/content-creator/scripts/verify.sh
```

## 项目结构

```
skill-collections/
├── install.sh                    # 一键安装入口
├── collections/
│   └── content-creator/
│       ├── SKILL_COLLECTION.md   # 集合说明
│       ├── manifest.yaml         # 技能清单
│       └── scripts/
│           ├── install.sh        # 安装脚本
│           └── verify.sh         # 验证脚本
└── shared/
    └── installer.sh              # 共享函数库
```

## 创建新集合

1. 复制 `collections/content-creator/` 为新目录
2. 修改 `manifest.yaml` 和 `SKILL_COLLECTION.md`
3. 编辑 `scripts/install.sh` 中的技能列表
4. 更新 `README.md` 和本文件的帮助信息
