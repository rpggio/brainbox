#!/bin/bash
# Run all tests for the Unison Notes API

set -e

echo "════════════════════════════════════════════════"
echo "  Unison Notes API - Test Runner"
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

echo "Unison UCM found: $(which ucm)"
echo "Version: $(ucm version 2>&1 | head -1 || echo 'unknown')"
echo ""

# Initialize Unison codebase if needed
if [ ! -d ".unison" ]; then
  echo "Initializing Unison codebase..."
  ucm -C . <<EOF
.> exit
EOF
  echo ""
fi

echo "Loading source files into Unison..."
echo ""

# Load all source files
ucm -C . <<EOF
.notes> load notes.u
.notes> load storage.u
.notes> load handlers.u
.notes> load server.u
.notes> load tests.u
.notes> load integration_tests.u
.notes> load edge_case_tests.u
.notes> exit
EOF

echo ""
echo "════════════════════════════════════════════════"
echo "  Running Tests"
echo "════════════════════════════════════════════════"
echo ""

# Run all test suites
ucm -C . <<EOF
.notes> run runAllTestSuites
.notes> exit
EOF

echo ""
echo "════════════════════════════════════════════════"
echo "  Tests Complete"
echo "════════════════════════════════════════════════"
echo ""
