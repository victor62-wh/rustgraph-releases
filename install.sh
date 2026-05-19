#!/bin/bash
# RustGraph Installation Script
#
# Usage:
#   curl -sSL https://raw.githubusercontent.com/victor62-wh/rustgraph-releases/main/install.sh | bash
#
# Or with options:
#   curl -sSL ... | bash -s -- --prefix /opt/rustgraph --version v1.0.0
#
# Environment variables:
#   RUSTGRAPH_INSTALL_DIR   Override install directory
#   RUSTGRAPH_DOWNLOAD_URL  Override download base URL

set -euo pipefail

# Colors (disabled if not a terminal)
if [ -t 1 ]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    CYAN='\033[0;36m'
    BOLD='\033[1m'
    NC='\033[0m'
else
    RED='' GREEN='' YELLOW='' BLUE='' CYAN='' BOLD='' NC=''
fi

REPO="victor62-wh/rustgraph-releases"
VERSION=""
INSTALL_PREFIX=""
NO_VERIFY=false
OS=""
ARCH=""
PLATFORM=""
DOWNLOADER=""
USE_SUDO=false

# --- Logging ---

info()  { printf "${BLUE}%s${NC}\n" "$*"; }
warn()  { printf "${YELLOW}WARNING: %s${NC}\n" "$*"; }
error() { printf "${RED}ERROR: %s${NC}\n" "$*" >&2; }
ok()    { printf "${GREEN}%s${NC}\n" "$*"; }

# --- Banner ---

banner() {
    printf "${CYAN}"
    cat <<'BANNER'
    ____            __  ______                 __
   / __ \__  ______/ /_/ ____/________ _____  / /_
  / /_/ / / / / __/ __/ / __/ ___/ __ `/ __ \/ __ \
 / _, _/ /_/ (__  ) /_/ /_/ / /  / /_/ / /_/ / / / /
/_/ |_|\__,_/____/\__/\____/_/   \__,_/ .___/_/ /_/
                                      /_/
BANNER
    printf "${NC}\n"
    info "RustGraph Installer"
    echo ""
}

# --- Argument parsing ---

parse_args() {
    while [ $# -gt 0 ]; do
        case "$1" in
            --prefix)
                [ $# -ge 2 ] || { error "--prefix requires a directory argument"; exit 1; }
                INSTALL_PREFIX="$2"; shift 2 ;;
            --version)
                [ $# -ge 2 ] || { error "--version requires a version argument"; exit 1; }
                VERSION="$2"; shift 2 ;;
            --no-verify)
                NO_VERIFY=true; shift ;;
            --help|-h)
                cat <<EOF
RustGraph Installer

Usage: install.sh [OPTIONS]

Options:
  --prefix DIR      Install directory (default: /usr/local or ~/.local)
  --version VER     Specific version to install (default: latest)
  --no-verify       Skip SHA256 checksum verification
  -h, --help        Show this help message

Environment variables:
  RUSTGRAPH_INSTALL_DIR   Override install directory
  RUSTGRAPH_DOWNLOAD_URL  Override download base URL

Examples:
  # Install latest version
  curl -sSL https://raw.githubusercontent.com/victor62-wh/rustgraph-releases/main/install.sh | bash

  # Install specific version to custom directory
  curl -sSL ... | bash -s -- --prefix /opt/rustgraph --version v1.0.0
EOF
                exit 0 ;;
            *)
                error "Unknown option: $1 (use --help for usage)"; exit 1 ;;
        esac
    done
}

# --- Platform detection ---

detect_platform() {
    local os_raw arch_raw
    os_raw="$(uname -s)"
    arch_raw="$(uname -m)"

    case "$os_raw" in
        Linux)          OS="linux" ;;
        Darwin)         OS="darwin" ;;
        MINGW*|MSYS*|CYGWIN*) OS="windows" ;;
        *) error "Unsupported OS: $os_raw"; exit 1 ;;
    esac

    case "$arch_raw" in
        x86_64|amd64)   ARCH="x86_64" ;;
        aarch64|arm64)  ARCH="aarch64" ;;
        *) error "Unsupported architecture: $arch_raw"; exit 1 ;;
    esac

    PLATFORM="${OS}-${ARCH}"
    info "Platform: ${PLATFORM}"
}

# --- Downloader detection ---

detect_downloader() {
    if command -v curl >/dev/null 2>&1; then
        DOWNLOADER="curl"
    elif command -v wget >/dev/null 2>&1; then
        DOWNLOADER="wget"
    else
        error "Neither curl nor wget found. Please install one of them."
        exit 1
    fi
}

download() {
    local url="$1" dest="$2"
    if [ "$DOWNLOADER" = "curl" ]; then
        curl -fsSL "$url" -o "$dest"
    else
        wget -q "$url" -O "$dest"
    fi
}

download_text() {
    local url="$1"
    if [ "$DOWNLOADER" = "curl" ]; then
        curl -fsSL "$url"
    else
        wget -qO- "$url"
    fi
}

# --- Version detection ---

get_latest_version() {
    if [ -n "$VERSION" ]; then
        echo "$VERSION"
        return
    fi

    local base_url="${RUSTGRAPH_DOWNLOAD_URL:-https://github.com/${REPO}/releases}"
    local ver=""

    # Try VERSION file first (avoids GitHub API rate limits)
    ver="$(download_text "${base_url}/latest/download/VERSION" 2>/dev/null || true)"
    if [ -n "$ver" ]; then
        echo "$ver"
        return
    fi

    # Fallback: GitHub API
    ver="$(download_text "https://api.github.com/repos/${REPO}/releases/latest" 2>/dev/null \
        | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/')"
    if [ -n "$ver" ]; then
        echo "$ver"
        return
    fi

    error "Failed to determine latest version. Use --version to specify one."
    exit 1
}

# --- Existing install detection ---

detect_existing_install() {
    local existing
    existing="$(command -v rustgraph-server 2>/dev/null || true)"
    if [ -n "$existing" ]; then
        local current_ver
        current_ver="$("$existing" --version 2>/dev/null | head -1 || echo "unknown")"
        info "Existing installation found: ${existing} (${current_ver})"
    fi
}

# --- Install directory ---

determine_install_dir() {
    # Priority: --prefix > RUSTGRAPH_INSTALL_DIR > /usr/local > ~/.local
    if [ -n "$INSTALL_PREFIX" ]; then
        return
    fi

    if [ -n "${RUSTGRAPH_INSTALL_DIR:-}" ]; then
        INSTALL_PREFIX="$RUSTGRAPH_INSTALL_DIR"
        return
    fi

    # Try /usr/local if writable or sudo available
    if [ -w "/usr/local/bin" ]; then
        INSTALL_PREFIX="/usr/local"
    elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
        INSTALL_PREFIX="/usr/local"
        USE_SUDO=true
    else
        INSTALL_PREFIX="${HOME}/.local"
    fi

    info "Install directory: ${INSTALL_PREFIX}/bin"
}

maybe_sudo() {
    if [ "$USE_SUDO" = true ]; then
        sudo "$@"
    else
        "$@"
    fi
}

# --- Download and verify ---

download_and_verify() {
    local version="$1"
    local ext="tar.gz"
    [ "$OS" = "windows" ] && ext="zip"

    local archive_name="rustgraph-server-${PLATFORM}.${ext}"
    local base_url="${RUSTGRAPH_DOWNLOAD_URL:-https://github.com/${REPO}/releases/download/${version}}"

    TMPDIR="$(mktemp -d)"
    trap 'rm -rf "$TMPDIR"' EXIT

    info "Downloading RustGraph ${version}..."
    download "${base_url}/${archive_name}" "${TMPDIR}/${archive_name}" || {
        error "Download failed: ${base_url}/${archive_name}"
        exit 1
    }

    # SHA256 verification
    if [ "$NO_VERIFY" = false ]; then
        info "Verifying checksum..."
        if download "${base_url}/SHA256SUMS.txt" "${TMPDIR}/SHA256SUMS.txt" 2>/dev/null; then
            local expected actual
            expected="$(grep "${archive_name}" "${TMPDIR}/SHA256SUMS.txt" | awk '{print $1}')"
            if [ -n "$expected" ]; then
                if command -v sha256sum >/dev/null 2>&1; then
                    actual="$(sha256sum "${TMPDIR}/${archive_name}" | awk '{print $1}')"
                elif command -v shasum >/dev/null 2>&1; then
                    actual="$(shasum -a 256 "${TMPDIR}/${archive_name}" | awk '{print $1}')"
                else
                    warn "No sha256sum or shasum found, skipping verification"
                    return
                fi
                if [ "$expected" != "$actual" ]; then
                    error "Checksum mismatch!"
                    error "  Expected: ${expected}"
                    error "  Actual:   ${actual}"
                    exit 1
                fi
                ok "Checksum verified"
            else
                warn "Archive not found in SHA256SUMS.txt, skipping verification"
            fi
        else
            warn "SHA256SUMS.txt not available, skipping verification"
        fi
    fi
}

# --- Install binaries ---

install_binaries() {
    local ext="tar.gz"
    [ "$OS" = "windows" ] && ext="zip"

    local archive_name="rustgraph-server-${PLATFORM}.${ext}"
    local extract_dir="${TMPDIR}/extracted"
    mkdir -p "$extract_dir"

    info "Extracting..."
    if [ "$ext" = "tar.gz" ]; then
        tar -xzf "${TMPDIR}/${archive_name}" -C "$extract_dir"
    else
        unzip -qo "${TMPDIR}/${archive_name}" -d "$extract_dir"
    fi

    # Create directories
    maybe_sudo mkdir -p "${INSTALL_PREFIX}/bin"
    maybe_sudo mkdir -p "${INSTALL_PREFIX}/etc/rustgraph"

    # Install binaries: server (required), rgql and rustgraph-mcp (optional)
    local bin_ext=""
    [ "$OS" = "windows" ] && bin_ext=".exe"

    local binaries=("rustgraph-server" "rgql" "rustgraph-mcp")
    local installed=0

    for bin in "${binaries[@]}"; do
        local src="${extract_dir}/${bin}${bin_ext}"
        if [ -f "$src" ]; then
            maybe_sudo cp "$src" "${INSTALL_PREFIX}/bin/"
            maybe_sudo chmod +x "${INSTALL_PREFIX}/bin/${bin}${bin_ext}"
            ok "  Installed ${bin}"
            installed=$((installed + 1))
        else
            if [ "$bin" = "rustgraph-server" ]; then
                error "rustgraph-server binary not found in archive"
                exit 1
            fi
            warn "  ${bin} not found in archive (optional)"
        fi
    done

    # Install default config if not present
    if [ ! -f "${INSTALL_PREFIX}/etc/rustgraph/rustgraph.toml" ]; then
        local cfg="${extract_dir}/rustgraph.toml"
        if [ -f "$cfg" ]; then
            maybe_sudo cp "$cfg" "${INSTALL_PREFIX}/etc/rustgraph/"
            ok "  Installed default config"
        fi
    else
        info "  Config already exists, skipping"
    fi

    info "Installed ${installed} binaries"
}

# --- Post-install ---

post_install() {
    local version="$1"
    echo ""
    ok "=========================================="
    ok "  RustGraph ${version} installed successfully!"
    ok "=========================================="
    echo ""

    # Verify installation
    local server="${INSTALL_PREFIX}/bin/rustgraph-server"
    if [ -x "$server" ]; then
        local installed_ver
        installed_ver="$("$server" --version 2>/dev/null | head -1 || echo "${version}")"
        info "Server version: ${installed_ver}"
    fi

    # PATH check
    case ":${PATH}:" in
        *":${INSTALL_PREFIX}/bin:"*) ;;
        *)
            echo ""
            warn "Add ${INSTALL_PREFIX}/bin to your PATH:"
            echo ""
            printf "  ${BOLD}export PATH=\"%s/bin:\$PATH\"${NC}\n" "$INSTALL_PREFIX"
            echo ""
            local shell_rc=""
            if [ -n "${ZSH_VERSION:-}" ] || [ "$(basename "${SHELL:-}")" = "zsh" ]; then
                shell_rc="~/.zshrc"
            else
                shell_rc="~/.bashrc"
            fi
            echo "  Add this to ${shell_rc} to make it permanent."
            echo ""
            ;;
    esac

    # Quick start
    echo "Getting started:"
    printf "  ${BOLD}rustgraph-server${NC}                  # Start the server\n"
    printf "  ${BOLD}rgql --host localhost:50051${NC}       # Connect with CLI\n"
    echo ""

    # SDK install hints
    printf "${CYAN}Client SDKs:${NC}\n"
    echo "  Python:  pip install rustgraph"
    echo "  Node.js: npm install @rustgraph/client"
    echo "  Java:    <groupId>com.rustgraph</groupId>"
    echo "           <artifactId>rustgraph-client</artifactId>"
    echo "  Go:      go get github.com/rustgraph/rustgraph-go"
    echo "  Spark:   <artifactId>rustgraph-spark</artifactId>"
    echo ""
    info "Documentation: https://github.com/victor62-wh/rustgraph-releases"
}

# --- Main ---

main() {
    banner
    parse_args "$@"
    detect_platform
    detect_downloader

    local version
    version="$(get_latest_version)"
    info "Version: ${version}"
    echo ""

    detect_existing_install
    determine_install_dir
    download_and_verify "$version"
    install_binaries
    post_install "$version"
}

main "$@"
