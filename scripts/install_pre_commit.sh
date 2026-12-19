#!/usr/bin/env bash
# 为当前集成工作区及已克隆的自有子仓库安装提交前检查。
set -Eeuo pipefail                                                                                                                                                                                           # 任一步骤失败立即停止，避免报告错误的安装结果。
readonly workspace_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"                                                                                                                             # 根据脚本位置确定工作区。
if ! command -v pre-commit >/dev/null 2>&1; then                                                                                                                                                             # 检查开发机是否已安装钩子管理工具。
  echo '请先执行 sudo apt install pre-commit，或使用 pipx install pre-commit。' >&2                                                                                                                                   # 提示开发依赖的安装方式。
  exit 1                                                                                                                                                                                                     # 缺少工具时停止安装。
fi                                                                                                                                                                                                           # 结束工具检查。
repositories=("${workspace_root}" "${workspace_root}/autonomous_system" "${workspace_root}/simulation" "${workspace_root}"/firmware/* "${workspace_root}"/src/* "${workspace_root}"/autonomous_system/src/*) # 只枚举项目约定的仓库位置。
installed_count=0                                                                                                                                                                                            # 记录实际完成安装的仓库数。
for repository in "${repositories[@]}"; do                                                                                                                                                                   # 按顺序处理各独立 Git 仓库。
  [[ -e "${repository}/.git" && -f "${repository}/.pre-commit-config.yaml" ]] || continue                                                                                                                    # 跳过未克隆、第三方或未配置的目录。
  printf '安装提交前检查：%s\n' "${repository}"                                                                                                                                                                      # 显示正在处理的仓库。
  ( # 隔离切换目录，避免影响后续仓库路径。
    cd -- "${repository}"                                  # 进入对应独立仓库。
    pre-commit validate-config                             # 安装前验证配置文件结构。
    pre-commit install                                     # 安装钩子并保留 pre-commit 的既有钩子迁移机制。
  )                                                        # 结束当前仓库的安装过程。
  installed_count=$((installed_count + 1))                 # 累计成功安装数量。
done                                                       # 结束所有仓库的安装。
printf '完成：%s 个仓库；首次检查会联网下载固定版本工具。\n' "${installed_count}" # 汇总安装结果并说明首次运行行为。
