#!/usr/bin/env sh
set -e

# DeveloperSet Unix Installer (Linux & macOS)
REPO="BleckWolf25/DeveloperSet"
INSTALL_DIR="${INSTALL_DIR:-/usr/local/bin}"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH="$(uname -m)"

case "$ARCH" in
  x86_64) ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *) echo "Unsupported architecture: $ARCH"; exit 1 ;;
esac

echo "🚀 Installing DeveloperSet for ${OS}/${ARCH}..."

RELEASE_URL="https://github.com/${REPO}/releases/latest/download/developerset_${OS}_${ARCH}.tar.gz"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

curl -fsSL "$RELEASE_URL" -o "$TMP_DIR/developerset.tar.gz"
tar -xzf "$TMP_DIR/developerset.tar.gz" -C "$TMP_DIR"

if [ -w "$INSTALL_DIR" ]; then
  mv "$TMP_DIR/developerset" "$INSTALL_DIR/developerset"
else
  sudo mv "$TMP_DIR/developerset" "$INSTALL_DIR/developerset"
fi

echo "✨ DeveloperSet installed successfully to ${INSTALL_DIR}/developerset!"
echo "Run 'developerset init' or 'developerset apply' to get started."
