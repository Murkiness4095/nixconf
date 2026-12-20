#!/usr/bin/env bash
# 更新 flake input：支持正向选择、反向排除与额外参数透传。
#
#   flake-update.sh                       更新全部 input
#   flake-update.sh nixpkgs sops-nix       只更新指定的 input
#   flake-update.sh --except nixpkgs       更新除 nixpkgs 外的全部
#   flake-update.sh -x nixpkgs,disko       排除多个（逗号分隔，或重复 -x）
#   flake-update.sh -n ...                只打印将执行的命令
#   flake-update.sh -- <参数>...          追加参数给 nix flake update
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

only=()
except=()
extra=()
dry_run=false
while (($#)); do
  case "$1" in
    --except | -x)
      shift
      IFS=, read -ra names <<<"${1:?--except 需要一个 input 名}"
      except+=("${names[@]}")
      shift
      ;;
    --dry-run | -n)
      dry_run=true
      shift
      ;;
    -h | --help)
      awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0"
      exit 0
      ;;
    --)
      shift
      extra+=("$@")
      break
      ;;
    -*)
      echo "未知选项：$1（额外参数请放在 -- 之后）" >&2
      exit 2
      ;;
    *)
      only+=("$1")
      shift
      ;;
  esac
done

if ((${#only[@]})); then
  selected=("${only[@]}")
elif ((${#except[@]})); then
  # nix flake update 没有 --except，只能先列出全部 input 再取差集。
  mapfile -t all < <(nix eval --raw --impure --expr \
    'builtins.concatStringsSep "\n" (builtins.attrNames (builtins.fromJSON (builtins.readFile ./flake.lock)).nodes.root.inputs)')
  selected=()
  for input in "${all[@]}"; do
    skip=false
    for excluded in "${except[@]}"; do
      if [[ $input == "$excluded" ]]; then
        skip=true
        break
      fi
    done
    if ! $skip; then selected+=("$input"); fi
  done
  if ((${#selected[@]} == 0)); then
    echo "没有可更新的 input（排除后为空）" >&2
    exit 1
  fi
else
  selected=()
fi

cmd=(nix flake update "${selected[@]}" "${extra[@]}")
if $dry_run; then
  printf '%s' "${cmd[0]}"
  printf ' %q' "${cmd[@]:1}"
  echo
else
  exec "${cmd[@]}"
fi
