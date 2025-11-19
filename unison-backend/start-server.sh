#!/bin/bash
# Start the Unison Notes API server

set -e

echo "════════════════════════════════════════════════"
echo "  Unison Notes API - Server Startup"
echo "════════════════════════════════════════════════"
echo ""

# Check if UCM is installed
if ! command -v ucm &> /dev/null; then
  echo "Error: Unison UCM is not installed or not in PATH"
  echo ""
  echo "Please run: ./install-unison.sh"
  echo "Or install Unison from: https://www.unison-lang.org"
  echo ""
  exit 1
fi

# Default port
PORT=${1:-8080}

echo "Starting server on port $PORT..."
echo ""

# Initialize Unison codebase if needed
if [ ! -d ".unison" ]; then
  echo "Initializing Unison codebase..."
  ucm -C . <<EOF
.> exit
EOF
  echo ""
fi

# Load source files and start server
ucm -C . <<EOF
.notes> load notes.u
.notes> load storage.u
.notes> load handlers.u
.notes> load server.u
.notes> run startServer $PORT
EOF
