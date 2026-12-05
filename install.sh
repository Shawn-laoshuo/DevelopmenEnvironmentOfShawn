#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
target="$config_dir/nvim"
source_dir="$repo_dir/nvim"

if [[ ! -f "$source_dir/init.lua" ]]; then
  echo "找不到仓库中的 nvim/init.lua" >&2
  exit 1
fi

mkdir -p "$config_dir"
if [[ -L "$target" && "$(readlink -f "$target")" == "$source_dir" ]]; then
  echo "已连接：$target -> $source_dir"
  exit 0
fi

if [[ -e "$target" || -L "$target" ]]; then
  backup="$config_dir/nvim.backup.$(date +%Y%m%d-%H%M%S)"
  if [[ -e "$backup" || -L "$backup" ]]; then
    echo "备份路径已存在：$backup" >&2
    exit 1
  fi
  mv -- "$target" "$backup"
  echo "原配置已备份到：$backup"
fi

ln -s -- "$source_dir" "$target"
echo "已连接：$target -> $source_dir"
