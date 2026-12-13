<p align="center">
  <img src="logo.webp" alt="bravo logo" width="140">
</p>

# bravo

A storytelling skill for Claude and other AI agents that breaks and writes prestige stories using Vince Gilligan's character-first, corkboard-breaking methods: character riddles, therefore/but beat boards, writing into corners, a ledger of consequences, cold opens and visual-first drafting.

It works for feature screenplays, episodic series, novels, short stories, game narratives and video scripts, in English or Spanish.

## Install

- **Claude apps:** download [`bravo.skill`](https://github.com/LuckyToShine/bravo/releases/latest/download/bravo.skill) from the latest release and upload it as a skill, if your organization allows it. To build it yourself from a clone, run `sh scripts/package.sh`; it writes `dist/bravo.skill`.
- **Claude Code:** clone this repository straight into the skills folder:
  ```sh
  git clone https://github.com/LuckyToShine/bravo ~/.claude/skills/bravo
  ```
  For one project, clone it into that project's `.claude/skills/bravo` instead. An existing clone such as `~/bravo` also works if you copy or symlink it to `~/.claude/skills/bravo`.
- **npx (`skills` CLI):**
  ```sh
  npx skills add LuckyToShine/bravo
  ```
- **Nix (one-shot install):**
  ```sh
  nix run github:LuckyToShine/bravo
  ```
  Pass a custom directory as an argument to install elsewhere (defaults to `~/.claude/skills/bravo`):
  ```sh
  nix run github:LuckyToShine/bravo -- .claude/skills/bravo
  ```
- **Nix (Home Manager):**
  Add `bravo.url = "github:LuckyToShine/bravo";` to your flake inputs, import `inputs.bravo.homeManagerModules.default`, and enable it:
  ```nix
  programs.bravo.enable = true;
  # Optional (defaults to [ ".claude/skills/bravo" ]):
  # programs.bravo.targetDirs = [ ".claude/skills/bravo" ".gemini/config/skills/bravo" ];
  ```
- Invoke it with `/bravo` or `@bravo`, or just ask for help breaking a story.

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
└── trigger-queries.json         20 prompts for checking when the skill loads
```

SKILL.md stays short and loads every time. An agent opens a reference only when the reference map says it applies, which keeps token use low.

## Tests

The `evals/` folder uses the case layout read by `claude plugin eval`. With Claude Code installed, run from this folder:

```
claude plugin eval .
```

It runs each case with and without the skill so you can compare. These are real, billed model runs.

Most cases start with `/bravo`. Three of them (`novel-midpoint-sag`, `spanish-contrived-ending`, `series-season-ledger`) check work the others don't: loading from a plain request in English or Spanish, and a season-long ledger. The four `no-trigger-` cases pass when bravo stays out of the way, such as for a book summary, a proofreading pass, marketing copy or a question about the shows, so the run without the skill passes them too. They catch a description change that makes bravo load where it shouldn't.

`trigger-queries.json` holds 20 prompts, half that should load bravo and half near-misses that shouldn't, in the format skill-creator uses to tune a description. Run it after any change to the `description` line in SKILL.md.

## Note

This skill teaches methods Gilligan and his writers have described in interviews. It contains no scenes, characters or dialogue from his shows, and it instructs the model never to reproduce them. It is not affiliated with or endorsed by Vince Gilligan, AMC, Sony Pictures Television or Apple TV+.
