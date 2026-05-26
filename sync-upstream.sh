#!/bin/bash
# sync-upstream.sh - Automated maintenance tool (Corrected)
# This script fetches updates from basecamp/omarchy while preserving
# the specialized Android installer and your personal overrides.

set -e

# Ensure upstream remote exists
if ! git remote | grep -q "upstream"; then
  echo "Adding upstream remote..."
  git remote add upstream https://github.com/basecamp/omarchy.git
fi

echo "Fetching updates from upstream..."
git fetch upstream

echo "Merging updates into local main..."
git merge upstream/main --no-commit --no-ff || {
  echo "Conflict detected. Please resolve manually, but DO NOT commit yet."
  exit 1
}

echo "Applying Android masks (protecting installer and overrides)..."
# Use 'git restore' to standardize on modern git commands
git restore --source=HEAD -- install-android.sh sync-upstream.sh overrides/ LICENSE

echo "Validating core engine integrity..."
# Validation runs from the repo root
if bash test/omarchy-cli-test.sh; then
  echo "Validation passed."
  git commit -m "Sync upstream features: $(date +%Y-%m-%d)"
  echo "Sync successful. Run ./install-android.sh to apply new updates."
else
  echo "Error: Validation failed. Upstream changes may have broken the engine."
  echo "Aborting auto-commit. Inspect the state manually."
  exit 1
fi
