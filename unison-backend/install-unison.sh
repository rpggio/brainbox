#!/bin/bash
# Unison Installation Script
# This script downloads and installs the Unison Codebase Manager (UCM)

set -e

echo "════════════════════════════════════════════════"
echo "  Unison Installation Script"
echo "════════════════════════════════════════════════"
echo ""

# Detect OS and architecture
OS=$(uname -s)
ARCH=$(uname -m)

echo "Detected system: $OS ($ARCH)"
echo ""

# Determine the correct download URL
case "$OS" in
  Linux*)
    if [ "$ARCH" = "x86_64" ]; then
      PLATFORM="linux-x64"
    elif [ "$ARCH" = "aarch64" ]; then
      PLATFORM="linux-arm64"
    else
      echo "Error: Unsupported architecture: $ARCH"
      exit 1
    fi
    ;;
  Darwin*)
    if [ "$ARCH" = "x86_64" ]; then
      PLATFORM="macos-x64"
    elif [ "$ARCH" = "arm64" ]; then
      PLATFORM="macos-arm64"
    else
      echo "Error: Unsupported architecture: $ARCH"
      exit 1
    fi
    ;;
  *)
    echo "Error: Unsupported operating system: $OS"
    exit 1
    ;;
esac

echo "Platform: $PLATFORM"
echo ""

# Set installation directory
INSTALL_DIR="${HOME}/.local/bin"
mkdir -p "$INSTALL_DIR"

echo "Installation directory: $INSTALL_DIR"
echo ""

# Download the latest Unison release
echo "Downloading Unison UCM..."
echo ""

# Note: You may need to update the version number manually
# Check https://github.com/unisonweb/unison/releases for the latest version
VERSION="latest"

# Try to get the latest release version from GitHub API
if command -v curl &> /dev/null; then
  LATEST_VERSION=$(curl -s https://api.github.com/repos/unisonweb/unison/releases/latest | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/' || echo "")
  if [ -n "$LATEST_VERSION" ]; then
    VERSION="$LATEST_VERSION"
    echo "Latest version: $VERSION"
  fi
fi

# Construct download URL
# Note: The actual download URL format may vary
# Check the GitHub releases page for the correct format
DOWNLOAD_URL="https://github.com/unisonweb/unison/releases/download/${VERSION}/ucm-${PLATFORM}.tar.gz"

echo "Download URL: $DOWNLOAD_URL"
echo ""

# Download and extract
TMP_DIR=$(mktemp -d)
cd "$TMP_DIR"

if curl -L -f "$DOWNLOAD_URL" -o ucm.tar.gz; then
  echo "Download successful!"
  echo ""
  echo "Extracting..."
  tar -xzf ucm.tar.gz

  # Find the ucm binary
  UCM_BINARY=$(find . -name "ucm" -type f | head -n 1)

  if [ -n "$UCM_BINARY" ]; then
    mv "$UCM_BINARY" "$INSTALL_DIR/ucm"
    chmod +x "$INSTALL_DIR/ucm"
    echo "Unison UCM installed to: $INSTALL_DIR/ucm"
  else
    echo "Error: Could not find ucm binary in the archive"
    exit 1
  fi
else
  echo ""
  echo "═══════════════════════════════════════════════════════════════"
  echo "  Automatic download failed."
  echo "═══════════════════════════════════════════════════════════════"
  echo ""
  echo "Please install Unison manually:"
  echo ""
  echo "1. Visit: https://www.unison-lang.org/docs/usage-topics/installation/"
  echo "2. Or download from: https://github.com/unisonweb/unison/releases"
  echo "3. Extract the archive and place 'ucm' in your PATH"
  echo ""
  echo "For Linux/macOS, you can also try:"
  echo "  - Using your package manager (if available)"
  echo "  - Building from source: https://github.com/unisonweb/unison"
  echo ""
  exit 1
fi

# Cleanup
cd - > /dev/null
rm -rf "$TMP_DIR"

echo ""
echo "════════════════════════════════════════════════"
echo "  Installation Complete!"
echo "════════════════════════════════════════════════"
echo ""
echo "Add the following to your shell profile (~/.bashrc, ~/.zshrc, etc.):"
echo ""
echo "  export PATH=\"\$PATH:$INSTALL_DIR\""
echo ""
echo "Then reload your shell or run:"
echo "  source ~/.bashrc  # or ~/.zshrc"
echo ""
echo "Verify installation by running:"
echo "  ucm version"
echo ""
echo "To get started with the notes API:"
echo "  cd $(dirname "$0")"
echo "  ./run-tests.sh"
echo ""
