# NixOS / nix-darwin 声明式配置 —— 快捷命令
#
# 用法：
#   just default      # 列出全部命令
#   just os           # 构建并激活系统（最常用）
#   just os --show-trace
#
# 所有 recipe 都以仓库根目录为工作目录（just 默认行为）。

# ────────────────────────────── 系统 ──────────────────────────────

# 构建并激活系统配置（默认主机，等价于 nixos-rebuild switch）
os *args:
    nh os switch . {{ if args == "" { "" } else { "-- " + args } }}

# 仅构建，不激活、不改动启动项
build *args:
    nh os build . {{ if args == "" { "" } else { "-- " + args } }}

# 构建并设为下次开机默认配置
boot *args:
    nh os boot . {{ if args == "" { "" } else { "-- " + args } }}

# 临时激活新配置，重启后自动回滚（适合验证有风险的改动）
test *args:
    nh os test . {{ if args == "" { "" } else { "-- " + args } }}

# 空跑：打印将要执行的动作，不做任何改动
dry:
    nh os switch . --dry

# 回滚到上一个 generation
rollback:
    nh os rollback

# 列出系统的 generation 历史
gens:
    nh os info

# 对比当前 generation 与上一次的闭包差异
diff:
    #!/usr/bin/env bash
    set -euo pipefail

    mapfile -t gens < <(ls -1dv /nix/var/nix/profiles/system-*-link 2>/dev/null || true)

    if [ "${#gens[@]}" -lt 2 ]; then
        echo "只有一个 generation，无可对比对象"
        exit 0
    fi

    nvd diff "${gens[-2]}" /run/current-system

# ────────────────────────────── 远程 ──────────────────────────────
# 远程目标默认为 root@<host>，可用 TARGET_HOST=root@192.168.1.154 覆盖。
# 例：just remote-switch n305
#     TARGET_HOST=root@192.168.1.154 just remote-boot n305

# 本机构建并推送到远程主机，立即切换（switch）
remote-switch host *args:
    #!/usr/bin/env bash
    set -euo pipefail
    host="{{host}}"
    gw="$(ip route show default | awk '{print $3; exit}')"
    ip="$(host "$host" "$gw" 2>/dev/null | awk '/has address/{print $4; exit}')"
    target="${TARGET_HOST:-root@${ip:-$host}}"
    nixos-rebuild switch --flake ".#$host" --target-host "$target" {{args}}

# 本机构建并推送到远程主机，设为下次启动默认（boot，不切换当前世代）
remote-boot host *args:
    #!/usr/bin/env bash
    set -euo pipefail
    host="{{host}}"
    gw="$(ip route show default | awk '{print $3; exit}')"
    ip="$(host "$host" "$gw" 2>/dev/null | awk '/has address/{print $4; exit}')"
    target="${TARGET_HOST:-root@${ip:-$host}}"
    nixos-rebuild boot --flake ".#$host" --target-host "$target" {{args}}

# 远程主机构建并立即切换（switch，--build-host 也为远程主机）
remote-build-switch host *args:
    #!/usr/bin/env bash
    set -euo pipefail
    host="{{host}}"
    gw="$(ip route show default | awk '{print $3; exit}')"
    ip="$(host "$host" "$gw" 2>/dev/null | awk '/has address/{print $4; exit}')"
    target="${TARGET_HOST:-root@${ip:-$host}}"
    nixos-rebuild switch --flake ".#$host" --target-host "$target" --build-host "$target" {{args}}

# 远程主机构建，设为下次启动默认（boot，不切换当前世代）
remote-build-boot host *args:
    #!/usr/bin/env bash
    set -euo pipefail
    host="{{host}}"
    gw="$(ip route show default | awk '{print $3; exit}')"
    ip="$(host "$host" "$gw" 2>/dev/null | awk '/has address/{print $4; exit}')"
    target="${TARGET_HOST:-root@${ip:-$host}}"
    nixos-rebuild boot --flake ".#$host" --target-host "$target" --build-host "$target" {{args}}

# ────────────────────────────── darwin ──────────────────────────────

# 构建并激活 nix-darwin 配置（在 macOS 上运行）
darwin *args:
    nh darwin switch . {{ if args == "" { "" } else { "-- " + args } }}

# 仅构建 nix-darwin 配置
darwin-build *args:
    nh darwin build . {{ if args == "" { "" } else { "-- " + args } }}

# 在 REPL 中加载 nix-darwin 配置
darwin-repl:
    nh darwin repl .

# ────────────────────────────── flake ──────────────────────────────

# 更新 flake input（不自动 rebuild）：just up [inputs...] [--except x] [-n]，just up -h 看全部用法
up *args:
    @scripts/flake-update.sh {{ args }}

# 校验 flake 的全部输出与模块求值
check *args:
    nix flake check {{ if args == "" { "" } else { "-- " + args } }}

# 打印 flake 的输出（packages / nixosConfigurations 等）
show:
    nix flake show

# 格式化仓库内全部 .nix 文件（nixfmt，RFC 风格）
fmt:
    #!/usr/bin/env bash
    set -euo pipefail

    mapfile -t files < <(git ls-files -co --exclude-standard '*.nix')

    if [ "${#files[@]}" -eq 0 ]; then
        echo "没有找到 .nix 文件"
        exit 0
    fi

    nixfmt "${files[@]}"
    echo "已格式化 ${#files[@]} 个文件"

# 仅检查格式是否合规，不修改文件
fmt-check:
    #!/usr/bin/env bash
    set -euo pipefail

    mapfile -t files < <(git ls-files -co --exclude-standard '*.nix')
    nixfmt --check "${files[@]}"

# ────────────────────────────── 维护 ──────────────────────────────

# 清理 30 天前的旧 generation 与无引用 store 路径
gc:
    sudo nix-collect-garbage --delete-older-than 30d

# 列出全部快捷命令
default:
    @just --list
