#!/bin/sh
# Usage: scripts/golden.sh [worksheet.md]
# No argument: check every golden case in tests/golden/. pass/*.md must be
# clean; fail/N-*.md must fail stage N and no other stage.
# One argument: check that file and name each failed stage.
#
# Stages, in this script's own numbering (SKILL.md's Stage 3 and 4 are the
# stress-test and drafting):
#   1 riddle   Character Riddle Worksheet
#   2 board    Beat Board with therefore/but links
#   3 corner   Corner / Escape / Cost notes on the board
#   4 ledger   Consequence Ledger
#
# Limit: this checks structure, not story quality. It never runs a model, and a
# dull story with the right tables passes. Luck is a word list, so a
# coincidence told in other words gets through. "Planted" means the notes say
# "<item> planted in beat N" and the word before "planted" is in beat N's row;
# whether that item could really do the job is for the evals/ graders or a
# reader. It expects one complete story: excerpts, several episodes, and corners
# the character does not escape are reported as failures.
# POSIX sh plus awk, sed, sort, tr.
set -u
LC_ALL=C
export LC_ALL

# Prints one "<stage> <problem>" line per problem.
check() {
	awk '
	function bad(stage, msg) { print stage " " msg }
	function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
	function blank(s) { return s == "" || s ~ /^\[.*\]$/ || s ~ /^(\.\.\.|-+|tbd|TBD)$/ }
	BEGIN {
		nf = split("Trajectory|Trayectoria,Riddle|Acertijo,Stated motive|Motivo declarado,Real motive|Motivo real,Self-delusion|Autoengaño,First compromise|Primera concesión,Color/palette|Color/paleta,Open questions|Preguntas abiertas", field, ",")
	}
	{ gsub(/[*`\r]/, "") }

	# Tables: the header row decides which table the following rows belong to.
	/^[ \t]*\|.*\|[ \t]*$/ {
		n = split($0, c, "|") - 2
		for (i = 1; i <= n; i++) c[i] = trim(c[i + 1])
		if (c[1] ~ /^:?-+:?$/) next
		if (!table) {
			table = "other"
			if (n == 7 && c[1] == "#" && c[5] ~ /^(Link|Enlace)$/) table = "board"
			if (n == 6 && c[1] == "ID" && c[6] ~ /^(Status|Estado)$/) table = "ledger"
			next
		}
		if (table == "board") {
			nb++; id[nb] = c[1]; at[c[1]] = nb; beat[nb] = c[3]; head[nb] = c[4]
			link[nb] = tolower(c[5]); refs[nb] = c[6]; notes[nb] = c[7]
		} else if (table == "ledger") {
			nl++; lid[nl] = c[1]; seen[c[1]]++; from[nl] = c[2]; debt[nl] = c[3]
			who[nl] = c[4]; back[nl] = c[5]; status[nl] = tolower(c[6])
		}
		next
	}
	{ table = "" }

	tolower($0) ~ /^(character riddle|acertijo del personaje):/ {
		if (!riddle) { v = $0; sub(/^[^:]*:/, "", v); name = trim(v) }
		riddle = 1; next
	}
	/^(Mode|Modo): *(Pressure Cooker|Slow Burn|Olla a presión|Fuego lento)/ { mode = 1 }
	riddle && /^[^:]+:/ {
		k = $0; sub(/:.*/, "", k); v = $0; sub(/^[^:]*:/, "", v)
		if (!(trim(k) in value)) value[trim(k)] = trim(v)
	}

	END {
		# 1. Riddle
		if (!riddle) bad(1, "no CHARACTER RIDDLE worksheet")
		else {
			if (blank(name)) bad(1, "the worksheet names no character")
			for (i = 1; i <= nf; i++) {
				split(field[i], f, "|")
				v = (f[1] in value) ? value[f[1]] : value[f[2]]
				if (blank(v)) bad(1, f[1] " is missing or empty")
				else if (i == 1 && v !~ / (to|a) /) bad(1, "Trajectory is not \"[start] to [end]\"")
			}
		}

		# 2. Board
		if (!nb) bad(2, "no Beat Board table")
		else if (!mode) bad(2, "no pacing mode line")
		for (i = 1; i <= nb; i++) {
			if (blank(beat[i])) bad(2, "beat " id[i] " says nothing happens")
			if (blank(head[i])) bad(2, "beat " id[i] " has no head at")
			if (i == 1) { if (link[i] !~ /^(start|inicio)$/) bad(2, "beat " id[i] " should link as \"start\"") }
			else if (link[i] !~ /^(therefore|but|por lo tanto|pero)$/) bad(2, "beat " id[i] " links with \"" link[i] "\", not therefore/but")
		}

		# 3. Corners
		for (i = 1; i <= nb; i++) {
			s = tolower(notes[i])
			if (s !~ /(corner|esquina):/) continue
			corners++
			if (s !~ /(corner|esquina): *[^ \/].*\/ *(escape|salida): *[^ \/].*\/ *(cost|costo|coste): *l[0-9]/) {
				bad(3, "beat " id[i] " is not \"Corner: ... / Escape: ... / Cost: L#\""); continue
			}
			cost = s; sub(/.*(cost|costo|coste): */, "", cost); match(cost, /^l[0-9]+[a-z]?/)
			cost = toupper(substr(cost, 1, RLENGTH))
			if (!(cost in seen)) bad(3, "beat " id[i] " costs " cost ", which is not on the ledger")
			esc = s; sub(/.*(escape|salida):/, "", esc); sub(/\/ *(cost|costo|coste):.*/, "", esc)
			if (match(esc, /(^|[^a-z])(luck|lucky|luckily|by chance|happens to|happened to|coincidence|out of nowhere|suerte|casualidad|coincidencia|azar|de la nada)([^a-z]|$)/))
				bad(3, "beat " id[i] " escapes by luck (\"" trim(substr(esc, RSTART, RLENGTH)) "\")")
			if (!match(s, /[^ (]+ (planted in|plantad[oa]s? en el) beat [0-9]+[a-z]?/)) {
				bad(3, "beat " id[i] " escapes with nothing marked \"<item> planted in beat N\""); continue
			}
			p = substr(s, RSTART, RLENGTH); item = p; sub(/ .*/, "", item)
			sub(/.* /, "", p); p = toupper(p)
			if (!(p in at) || at[p] >= i) bad(3, "beat " id[i] " says \"" item "\" was planted in beat " p ", which is not an earlier beat")
			else if (!index(tolower(beat[at[p]] " " notes[at[p]]), item)) bad(3, "beat " id[i] " says \"" item "\" was planted in beat " p ", but that beat never shows it")
		}
		if (!corners) bad(3, "no Corner / Escape / Cost note on the board")

		# 4. Ledger
		if (!nl) bad(4, "no Consequence Ledger table")
		for (i = 1; i <= nl; i++) {
			l = lid[i]
			if (l !~ /^L[0-9]+[A-Z]?$/) bad(4, "\"" l "\" is not a ledger ID")
			if (seen[l] > 1) { bad(4, l " appears more than once"); seen[l] = 1 }
			if (!(from[i] in at)) bad(4, l " was created in beat \"" from[i] "\", which is not on the board")
			if (blank(debt[i])) bad(4, l " has no debt")
			if (blank(who[i])) bad(4, l " does not say who knows")
			if (status[i] ~ /^(absence|ausencia): *[^ \[]/) continue
			if (status[i] !~ /^(open|paid|abierta|pagada)$/) bad(4, l " has status \"" status[i] "\", not open, paid or absence: [reason]")
			b = back[i]; sub(/^[Bb]eat /, "", b)
			if (!match(b, /^[0-9]+[A-Z]?/)) bad(4, l " has no payoff beat")
			else {
				b = substr(b, 1, RLENGTH)
				if (!(b in at)) bad(4, l " comes back in beat " b ", which is not on the board")
				else if ((from[i] in at) && at[b] < at[from[i]]) bad(4, l " comes back before it was created")
			}
		}
		for (i = 1; nl && i <= nb; i++) {
			n = split(refs[i], r, /[^A-Z0-9]+/)
			for (j = 1; j <= n; j++) if (r[j] ~ /^L[0-9]/ && !(r[j] in seen)) bad(4, "beat " id[i] " lists " r[j] ", which is not on the ledger")
		}
	}' "$1"
}

if [ $# -gt 1 ]; then echo "usage: $0 [worksheet.md]" >&2; exit 2; fi

if [ $# -eq 1 ]; then
	[ -f "$1" ] && [ -r "$1" ] || { echo "golden: cannot read $1" >&2; exit 2; }
	out=$(check "$1") || exit 2
	if [ -n "$out" ]; then
		echo "$out" | sed 's/^1/& (riddle):/; s/^2/& (board):/; s/^3/& (corner):/; s/^4/& (ledger):/; s/^/golden: stage /' >&2
		exit 1
	fi
	echo "golden: ok"
	exit 0
fi

cd "$(dirname "$0")/.." || exit 2
total=0
fails=0
for f in tests/golden/pass/*.md tests/golden/fail/*.md; do
	total=$((total + 1))
	if [ ! -f "$f" ]; then echo "FAIL $f: no such case"; fails=$((fails + 1)); continue; fi
	case $f in
	*/pass/*) want= ;;
	*) want=${f##*/}; want=${want%%-*} ;;
	esac
	out=$(check "$f") || out="0 awk error"
	got=$(echo "$out" | sed 's/ .*//' | sort -u | tr -d '\n')
	if [ "$got" = "$want" ]; then
		echo "ok   $f${out:+: stage $out}"
	else
		echo "FAIL $f: expected failing stage '${want:-none}', got '${got:-none}'"
		[ -z "$out" ] || echo "$out" | sed 's/^/     stage /'
		fails=$((fails + 1))
	fi
done

if [ "$fails" -gt 0 ]; then
	echo "golden: $fails of $total case(s) wrong" >&2
	exit 1
fi
echo "golden: ok ($total cases)"
