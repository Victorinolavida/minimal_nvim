#!/bin/bash
# Formats all .lua files recursively using stylua

# Exit if any command fails
set -eo pipefail

# Check if stylua is installed
if ! command -v stylua &> /dev/null; then
  echo "Error: stylua is not installed. Install it first."
  exit 1
fi

# Format all Lua files
echo "Formatting all Lua files..."

# xargs exits non-zero if stylua fails on any file, and stops at the first failure.
find . -type f -name "*.lua" -print0 | xargs -0 --no-run-if-empty stylua

echo "✅ Formatting complete!"