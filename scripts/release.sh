#!/bin/sh
# Usage: scripts/release.sh [--dry-run] X.Y.Z
# Sets the flake.nix version, turns CHANGELOG.md's "## Unreleased" section into
# "## vX.Y.Z (date)", commits "chore: bump version to X.Y.Z" and tags vX.Y.Z.
# It never pushes.
set -eu
cd "$(dirname "$0")/.."

dry=0
if [ "${1:-}" = --dry-run ]; then dry=1; shift; fi
[ $# -eq 1 ] || { echo "usage: $0 [--dry-run] X.Y.Z" >&2; exit 2; }
ver=${1#v}

echo "$ver" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || { echo "release: '$ver' is not X.Y.Z" >&2; exit 2; }
git rev-parse -q --verify "refs/tags/v$ver" >/dev/null && { echo "release: tag v$ver already exists" >&2; exit 1; }
grep -q '^## Unreleased$' CHANGELOG.md || { echo "release: CHANGELOG.md has no '## Unreleased' heading" >&2; exit 1; }
if [ "$dry" -eq 0 ] && [ -n "$(git status --porcelain)" ]; then
	echo "release: working tree is not clean" >&2
	exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

sed "s/^\( *version = \)\"[^\"]*\";/\1\"$ver\";/" flake.nix >"$tmp/flake.nix"
# New empty Unreleased section on top; the old one becomes the release.
sed "s/^## Unreleased\$/## Unreleased\\
\\
## v$ver ($(date +%Y-%m-%d))/" CHANGELOG.md >"$tmp/CHANGELOG.md"

cmp -s flake.nix "$tmp/flake.nix" && { echo "release: flake.nix version line not found or already $ver" >&2; exit 1; }

if [ "$dry" -eq 1 ]; then
	diff -u flake.nix "$tmp/flake.nix" || true
	diff -u CHANGELOG.md "$tmp/CHANGELOG.md" || true
	echo "would run: git commit -am \"chore: bump version to $ver\""
	echo "would run: git tag -a v$ver -m \"bravo $ver\""
	exit 0
fi

cp "$tmp/flake.nix" flake.nix
cp "$tmp/CHANGELOG.md" CHANGELOG.md
git commit -qam "chore: bump version to $ver"
git tag -a "v$ver" -m "bravo $ver"
echo "Committed and tagged v$ver. Not pushed: run 'git push --follow-tags' when ready."
# The README links releases/latest/download/bravo.skill, so every release needs the file.
echo "Then: gh release create v$ver --notes-file <notes> && sh scripts/package.sh && gh release upload v$ver dist/bravo.skill"
