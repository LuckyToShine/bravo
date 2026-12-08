#!/bin/sh
# Structural lint: SKILL.md, README layout, references/, evals/ and flake.nix
# must agree with each other. POSIX sh plus grep, sed, awk, git.
set -u
cd "$(dirname "$0")/.." || exit 2

fails=0
fail() { echo "lint: $*" >&2; fails=$((fails + 1)); }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# 1. Frontmatter
awk 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 {print}' SKILL.md >"$tmp/fm"
grep -q '^name: *[^ ]' "$tmp/fm" || fail "SKILL.md frontmatter has no name"
# shortcut: catches the common YAML breaks (unquoted ": " or " #", unclosed quote), not full YAML; use a real parser if the frontmatter grows nested keys.
awk '/^[A-Za-z_-]+: / {
	k = $0; sub(/:.*/, "", k); v = $0; sub(/^[A-Za-z_-]+: */, "", v)
	q = substr(v, 1, 1)
	if (q == "\"" || q == "'\''") { if (length(v) < 2 || substr(v, length(v), 1) != q) print k " has an unclosed quote" }
	else if (v ~ /: / || v ~ / #/) print k " needs quotes (contains \": \" or \" #\")"
}' "$tmp/fm" >"$tmp/yaml"
while IFS= read -r msg; do fail "SKILL.md frontmatter is not valid YAML, $msg"; done <"$tmp/yaml"
desc=$(sed -n 's/^description: *//p' "$tmp/fm" | sed 's/^"\(.*\)"$/\1/')
if [ -z "$desc" ]; then
	fail "SKILL.md frontmatter has no description"
else
	len=$(printf '%s' "$desc" | wc -m | tr -d ' ')
	[ "$len" -le 1024 ] || fail "SKILL.md description is $len characters (max 1024)"
fi

# 2. Reference Map vs references/
ls references | LC_ALL=C sort >"$tmp/refs"
sed -n 's/^| `references\/\([^`]*\)`.*/\1/p' SKILL.md | LC_ALL=C sort >"$tmp/map"
for f in $(comm -23 "$tmp/map" "$tmp/refs"); do fail "Reference Map names references/$f, which does not exist"; done
for f in $(comm -13 "$tmp/map" "$tmp/refs"); do fail "references/$f is not in the SKILL.md Reference Map"; done

# 3. README layout tree vs references/ and eval count
awk '/^## Layout/ {on=1} on && /^## / && !/^## Layout/ {exit} on' README.md >"$tmp/layout"
sed -n 's/^│   [├└]── \([^ ]*\).*/\1/p' "$tmp/layout" | LC_ALL=C sort >"$tmp/tree"
for f in $(comm -23 "$tmp/tree" "$tmp/refs"); do fail "README layout lists references/$f, which does not exist"; done
for f in $(comm -13 "$tmp/tree" "$tmp/refs"); do fail "README layout is missing references/$f"; done

evals=$(find evals -mindepth 1 -maxdepth 1 -type d ! -name results | wc -l | tr -d ' ')
word=$(sed -n 's/.*evals\/ *\([A-Za-z0-9-]*\) test cases.*/\1/p' "$tmp/layout")
n=$(echo "$word" | awk '{
	split("one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty", w, " ")
	v = tolower($0); if (v ~ /^[0-9]+$/) { print v; exit }
	for (i = 1; i <= 20; i++) if (w[i] == v) { print i; exit }
}')
if [ -z "$n" ]; then
	fail "README layout has no 'evals/ ... N test cases' line"
elif [ "$n" -ne "$evals" ]; then
	fail "README layout says $n eval cases, evals/ has $evals"
fi

# 4. Eval case structure
for d in evals/*/; do
	d=${d%/}
	name=${d#evals/}
	[ "$name" = results ] && continue
	[ -f "$d/case.yaml" ] || fail "$d has no case.yaml"
	[ -f "$d/prompt.md" ] || fail "$d has no prompt.md"
	ls "$d"/graders/*.md >/dev/null 2>&1 || fail "$d has no graders/*.md"
	if [ -f "$d/case.yaml" ]; then
		cn=$(sed -n 's/^name: *//p' "$d/case.yaml" | head -n 1)
		[ "$cn" = "$name" ] || fail "$d/case.yaml name '$cn' differs from folder '$name'"
	fi
done

# 5. flake.nix version vs latest tag
fv=$(sed -n 's/^ *version = "\([^"]*\)";.*/\1/p' flake.nix | head -n 1)
tag=$(git describe --tags --abbrev=0 2>/dev/null)
if [ -z "$tag" ]; then
	fail "no git tag found (CI needs fetch-depth: 0)"
elif [ "v$fv" != "$tag" ] && [ "$fv" != "$tag" ]; then
	fail "flake.nix version $fv differs from latest tag $tag"
fi

if [ "$fails" -gt 0 ]; then
	echo "lint: $fails problem(s)" >&2
	exit 1
fi
echo "lint: ok"
