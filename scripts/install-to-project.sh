#!/usr/bin/env bash
# Injects generic AI skills and rules into a target project repository.
# Usage: ./scripts/install-to-project.sh /path/to/project

set -euo pipefail

TARGET_DIR="${1:-}"

if [ -z "$TARGET_DIR" ] || [ ! -d "$TARGET_DIR" ]; then
  echo "Usage: $0 /path/to/target/project"
  exit 1
fi

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Installing AI Project Skills into: $TARGET_DIR"

mkdir -p "$TARGET_DIR/.agents/skills"
mkdir -p "$TARGET_DIR/.agents/rules"

# Copy skills
cp -r "$SOURCE_DIR/skills/"* "$TARGET_DIR/.agents/skills/"

# Copy rules
cp -r "$SOURCE_DIR/rules/"* "$TARGET_DIR/.agents/rules/"

# Make scripts executable
find "$TARGET_DIR/.agents/skills" -type f -name "*.sh" -exec chmod +x {} +

echo "✓ Successfully installed skills and rules into $TARGET_DIR/.agents/"
