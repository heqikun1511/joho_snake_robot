#!/usr/bin/env bash
# Import only missing repositories declared by the canonical manifest.
set -Eeuo pipefail

readonly PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
readonly MANIFEST="${PROJECT_ROOT}/repos/joho_snake_robot.repos"

if ! command -v vcs >/dev/null 2>&1; then
  echo 'error: vcstool is required; install it with: sudo apt install python3-vcstool' >&2
  exit 1
fi

cd -- "${PROJECT_ROOT}"
vcs import --skip-existing --workers 1 . < "${MANIFEST}" # 先导入电脑侧仓库与实机集成仓库，不递归初始化历史子模块。
bash "${PROJECT_ROOT}/autonomous_system/scripts/clone_all_repos.sh" --dev # 由唯一的实机清单将功能源码导入 autonomous 下。
