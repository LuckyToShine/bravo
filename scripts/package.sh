#!/bin/sh
# Build dist/bravo.skill: a zip with a top-level bravo/ folder holding the
# same files flake.nix installs.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

mkdir "$stage/bravo"
cp "$root/SKILL.md" "$root/LICENSE" "$root/README.md" "$root/logo.webp" "$stage/bravo/"
cp -R "$root/references" "$stage/bravo/"

mkdir -p "$root/dist"
rm -f "$root/dist/bravo.skill"
# Sorted list and -X (no extra attributes) keep the archive layout stable.
(cd "$stage" && find bravo -type f | LC_ALL=C sort | zip -q -X "$root/dist/bravo.skill" -@)
echo "Built $root/dist/bravo.skill"
