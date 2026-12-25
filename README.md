<p align="center">
  <img src="logo.webp" alt="bravo logo" width="140">
</p>

# bravo

A storytelling skill for Claude and other AI agents that breaks and writes stories with Vince Gilligan's character-first corkboard methods: character riddles, therefore/but beat boards, writing into corners, a ledger of consequences, cold opens and visual-first drafting.

It covers feature screenplays, episodic series, novels, short stories, game narratives and video scripts, in English or Spanish.

## Install

Pick one, then invoke it with `/bravo` or `@bravo`, or just ask for help breaking a story.

- **Claude apps:** download [`bravo.skill`](https://github.com/LuckyToShine/bravo/releases/latest/download/bravo.skill) from the latest release and upload it as a skill, if your organization allows it. To build it from a clone, run `sh scripts/package.sh`, which writes `dist/bravo.skill`.
- **Claude Code:** clone into the skills folder:
  ```sh
  git clone https://github.com/LuckyToShine/bravo ~/.claude/skills/bravo
  ```
  For one project, use that project's `.claude/skills/bravo` instead. You can also symlink an existing clone there.
- **npx (`skills` CLI):**
  ```sh
  npx skills add LuckyToShine/bravo
  ```
  This installs into the current project. Add `-g` to install for your user, and `-a claude-code` to target only Claude Code.
- **Nix (one-shot install):** copies the skill to `~/.claude/skills/bravo`, or to the directory you pass after `--`:
  ```sh
  nix run github:LuckyToShine/bravo
  nix run github:LuckyToShine/bravo -- .claude/skills/bravo
  ```
- **Nix (Home Manager):** add `bravo.url = "github:LuckyToShine/bravo";` to your flake inputs, import `inputs.bravo.homeManagerModules.default`, and enable it:
  ```nix
  programs.bravo.enable = true;
  # Optional, defaults to [ ".claude/skills/bravo" ]. This also links it for Antigravity:
  # programs.bravo.targetDirs = [ ".claude/skills/bravo" ".gemini/config/skills/bravo" ];
  ```

## Layout

```
bravo/
├── SKILL.md                     workflow, persona and reference map
├── logo.webp                    project mark
├── references/
│   ├── templates.md             worksheet, cast table, beat board, ledger, scheme card, A/V script, stress-test report
│   ├── corner-drill.md          writing into corners, escaping in character, mining old details
│   ├── consequence-ledger.md    tracking every lie and crime until it comes back
│   ├── scheme-builder.md        plans that fail because of the planner's flaw
│   ├── supporting-cast.md       cast riddles, moral foils, complicity and the series test
│   ├── slow-burn-pacing.md      Pressure Cooker and Slow Burn modes
│   ├── dark-comedy.md           character-rooted humor rules and the swap test
│   ├── dialogue-and-turns.md    pitches, mundane deflection, silence and scene power shifts
│   ├── cold-open-toolkit.md     teaser types and payoffs, per format
│   ├── visual-grammar.md        POV shots, color, wide frames, process montages
│   ├── video-scripts.md         A/V layout, length targets, hosts and brands as characters, story-driven CTAs
│   ├── examples.md              an original worked example, weak and strong
│   └── espanol.md               Spanish template terms, AI tells, dialogue punctuation and register
├── evals/                       22 test cases with graders
├── tests/golden/                sample outputs that pass or fail the offline checks
├── scripts/                     lint, golden checks, packaging and release
└── trigger-queries.json         20 prompts for checking when the skill loads
```

SKILL.md loads every time the skill runs. An agent opens a reference only when the reference map says it applies, which keeps token use low.

## Tests

**Offline, no model calls.** `sh scripts/lint.sh` checks that SKILL.md, this README, `references/`, `evals/` and `flake.nix` agree. `sh scripts/golden.sh` checks the samples in `tests/golden/` for the structure of four pieces: the riddle worksheet, the beat board, the corner notes and the consequence ledger. Pass it a file to check a complete story plan of your own. It does not judge story quality.

**With a model, billed.** From this folder, with Claude Code installed:

```
claude plugin eval .
```

It runs each case in `evals/` with and without the skill so you can compare. Most cases start with `/bravo`; `novel-midpoint-sag` and `spanish-contrived-ending` check loading from a plain request in English and Spanish. The four `no-trigger-` cases pass when bravo stays out of the way, so they pass without the skill too.

`trigger-queries.json` holds 20 prompts, half that should load bravo and half that shouldn't, in the format skill-creator uses to tune a description. Run it after changing the `description` in SKILL.md.

## Note

This skill teaches methods Gilligan and his writers have described in interviews. It contains no scenes, characters or dialogue from his shows, and it instructs the model never to reproduce them. It is not affiliated with or endorsed by Vince Gilligan, AMC, Sony Pictures Television or Apple TV+.
