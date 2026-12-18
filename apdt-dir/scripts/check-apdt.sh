#!/usr/bin/env bash
# check-apdt.sh —— 兼容转发壳（保留旧用法与退出码语义）。不含任何判据。
# 唯一实现是 apdt-dir/bin/apdt；本壳只有 exec 一行转发（README/CI/安装脚本仍按旧路径调用）。
set -u
HERE="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
exec bash "$HERE/../bin/apdt" check "$@"
