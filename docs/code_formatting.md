# 提交前代码格式检查

每个自有 Git 仓库使用独立的 `.pre-commit-config.yaml` 与 `.clang-format`，单独克隆后也可以使用。外层工作区的 Git 钩子不会覆盖子仓库。Orbbec 官方仓库、固件第三方驱动、构建及依赖产物不参与本次配置。

## 安装

在开发机安装 `pre-commit`（例如 `sudo apt install pre-commit`），然后在集成工作区执行：

```bash
./scripts/install_pre_commit.sh
```

脚本安装当前工作区及已存在、已配置的自有子仓库钩子；不提交、不推送、不合并、不格式化源码。单独克隆功能仓库时，在该仓库执行 `pre-commit install`。重新克隆仓库后需要重新安装钩子，因为 `.git/hooks` 不随 Git 传输。

首次检查需要联网下载工具，之后使用本机缓存；无需在只运行程序的树莓派上安装这些开发工具。上位机前端的 Prettier 钩子需要开发机已有 Node.js 和 npm。

## 检查内容

| 文件 | 工具与规则 |
| --- | --- |
| C/C++ | 固定 clang-format 20.1.8，沿用已有工作区风格，目标行宽 100、缩进 2；不重排中文注释段落 |
| Python | 固定 Ruff 0.11.13，仅格式化，目标行宽 100 |
| Shell | shfmt-py 3.7.0.1，缩进 2 |
| 上位机 TS/TSX/JS/CSS | Prettier 3.5.3，目标行宽 100 |
| 通用文本 | 行尾空白、文件末尾换行、冲突标记 |
| YAML/JSON | 语法检查；编辑器和 TypeScript 的 JSONC 配置跳过严格 JSON 检查 |

固定版本用于保持不同开发机的一致结果，不表示必须使用最新版本。升级工具版本时应单独检查格式差异。

## 使用

在准备提交的那个仓库内，选择文件检查：

```bash
pre-commit run --files path/to/file.cpp path/to/script.py
```

正式提交时，钩子默认检查暂存区文件。格式化工具修改文件后，本次提交会被中止；审阅差异，重新暂存所选文件，再重试提交。工具不会自动 `git add`、`commit` 或 `push`。

需要统一整个仓库历史代码时，可以手动执行：

```bash
pre-commit run --all-files
git diff --stat
git diff
```

这会实际修改源码，建议与功能修改分开进行，不能将全量格式化通过误认为功能测试通过。首次接入只配置和安装工具，不批量重排现有代码。

自动排版不能验证逐行中文注释是否存在、准确，也不能验证 ROS 接口、SPI 协议或运动行为。仍需遵守 `skill.md` 的中文注释规则，并运行与修改相应的编译检查。Shell heredoc、宏及生成代码变动尤其需要审阅。

Git 操作继续遵循仓库的授权要求。pre-commit 是本地辅助检查，可被跳过；若需要团队强制执行，后续可在 GitLab CI 加入同一套检查。

工具行为参考：[pre-commit 官方文档](https://pre-commit.com/)。
