#!/usr/bin/env bash
set -euo pipefail

# ----------------------------------------
# CONFIG
# ----------------------------------------
BASE_URL="https://raw.githubusercontent.com/oneSevenAR/Voyager-CLI/main"
VOYAGER_URL="$BASE_URL/voyager"
LOCAL_SCRIPT="./voyager"
INSTALL_SYSTEM=false

# ----------------------------------------
# PARSE FLAGS
# ----------------------------------------
usage() {
    cat <<'EOF'
Usage: install.sh [OPTIONS]

Install Voyager CLI.

Options:
  --user      Install into ~/bin (default)
  --system    Install system-wide into /usr/local/bin (requires root/sudo)
  -h, --help  Show this help message and exit
EOF
}

for arg in "$@"; do
    case "$arg" in
        --system)
            INSTALL_SYSTEM=true
            ;;
        --user)
            INSTALL_SYSTEM=false
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            usage >&2
            exit 1
            ;;
    esac
done

# ----------------------------------------
# FUNCTIONS
# ----------------------------------------
need_cmd() {
    command -v "$1" >/dev/null 2>&1
}

APT_UPDATED=false
install_dep_system() {
    local cmd="$1"
    local pkg="${2:-$1}"
    if need_cmd "$cmd"; then
        return 0
    fi

    echo "dependency missing: $cmd (installing $pkg)"
    if need_cmd apt-get; then
        if ! $APT_UPDATED; then
            apt-get update -y >/dev/null
            APT_UPDATED=true
        fi
        apt-get install -y "$pkg" >/dev/null
    elif need_cmd dnf; then
        dnf install -y "$pkg" >/dev/null
    elif need_cmd yum; then
        yum install -y "$pkg" >/dev/null
    elif need_cmd pacman; then
        pacman -Sy --noconfirm "$pkg" >/dev/null
    elif need_cmd apk; then
        apk add --no-cache "$pkg" >/dev/null
    else
        echo "WARNING: could not auto-install '$pkg' (unsupported package manager). Please install it manually." >&2
    fi
}

check_dep_user() {
    local cmd="$1"
    if ! need_cmd "$cmd"; then
        echo "WARNING: required command '$cmd' not found."
        echo "Please install '$cmd' using your system package manager."
        echo ""
    fi
}

TMP_SCRIPT=""
cleanup() {
    if [ -n "$TMP_SCRIPT" ]; then
        rm -f "$TMP_SCRIPT"
    fi
}
trap cleanup EXIT

resolve_source_script() {
    if [ -f "$LOCAL_SCRIPT" ]; then
        SOURCE_SCRIPT="$LOCAL_SCRIPT"
        return 0
    fi

    if ! need_cmd curl; then
        echo "Error: 'curl' is required to download voyager from $VOYAGER_URL." >&2
        exit 1
    fi

    TMP_SCRIPT=$(mktemp)
    echo "downloading voyager from $VOYAGER_URL..."
    curl -fsSL "$VOYAGER_URL" -o "$TMP_SCRIPT"
    SOURCE_SCRIPT="$TMP_SCRIPT"
}

add_to_path_rc() {
    local rc_file="$1"
    local export_line='export PATH="$HOME/bin:$PATH"'

    if [ -f "$rc_file" ] && grep -Fq "$export_line" "$rc_file"; then
        return 0
    fi

    printf '\n%s\n' "$export_line" >> "$rc_file"
    echo "added ~/bin to PATH in $rc_file"
}

# ----------------------------------------
# SYSTEM MODE INSTALL
# ----------------------------------------
if $INSTALL_SYSTEM; then
    if [ "${EUID:-$(id -u)}" -ne 0 ]; then
        echo "Error: system-wide installation requires root privileges. Run with sudo:" >&2
        echo "  sudo bash install.sh --system" >&2
        exit 1
    fi

    echo "[system install] installing voyager into /usr/local/bin"

    install_dep_system curl curl
    install_dep_system awk gawk

    resolve_source_script

    mkdir -p /usr/local/bin
    install -m 0755 "$SOURCE_SCRIPT" /usr/local/bin/voyager

    echo "done. run 'voyager' to test."
    exit 0
fi

# ----------------------------------------
# USER MODE INSTALL
# ----------------------------------------
echo "[user install] installing voyager into ~/bin"

check_dep_user curl
check_dep_user awk

resolve_source_script

mkdir -p "$HOME/bin"
install -m 0755 "$SOURCE_SCRIPT" "$HOME/bin/voyager"

if [[ ":$PATH:" != *":$HOME/bin:"* ]]; then
    shell_name="$(basename "${SHELL:-bash}")"
    if [ "$shell_name" = "zsh" ]; then
        add_to_path_rc "$HOME/.zshrc"
        rc_hint="~/.zshrc"
    else
        add_to_path_rc "$HOME/.bashrc"
        rc_hint="~/.bashrc"
    fi
    echo "done."
    echo ""
    echo "open a new terminal or run:"
    echo "    source $rc_hint"
else
    echo "done. run 'voyager' to test."
fi
