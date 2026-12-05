# bravo

A storytelling skill for Claude and other AI agents that breaks and writes prestige stories using Vince Gilligan's character-first, corkboard-breaking methods: character riddles, therefore/but beat boards, writing into corners, a ledger of consequences, cold opens and visual-first drafting.

It works for feature screenplays, episodic series, novels, short stories and game narratives.

## Install

- **Claude apps:** upload `bravo.skill` as a skill, if your organization allows it.
- **Claude Code:** copy the `bravo/` folder into `~/.claude/skills/` (or a project's `.claude/skills/`).
- Invoke it with `/bravo` or `@bravo`, or just ask for help breaking a story.

## Layout

```
bravo/
├── SKILL.md                     workflow, persona and reference map
├── references/
│   ├── templates.md             worksheet, cast table, beat board, ledger, scheme card, stress-test report
│   ├── corner-drill.md          writing into corners and escaping in character
│   ├── consequence-ledger.md    tracking every lie and crime until it comes back
│   ├── scheme-builder.md        plans that fail because of the planner's flaw
│   ├── supporting-cast.md       riddles for side characters and the series test
│   ├── slow-burn-pacing.md      Pressure Cooker and Slow Burn modes
│   ├── dark-comedy.md           character-rooted humor rules and the swap test
│   ├── cold-open-toolkit.md     teaser types and payoffs, per format
│   ├── visual-grammar.md        POV shots, color, wide frames, process montages
│   └── examples.md              an original worked example, weak and strong
└── evals/                       four test cases with graders
```

SKILL.md stays short and loads every time. An agent opens a reference only when the reference map says it applies, which keeps token use low.

## Tests

The `evals/` folder uses the case layout read by `claude plugin eval`. With Claude Code installed, run from this folder:

```
claude plugin eval . --allow-tools Write
```

It runs each case with and without the skill so you can compare. These are real, billed model runs.

## Note

This skill teaches methods Gilligan and his writers have described in interviews. It contains no scenes, characters or dialogue from his shows, and it instructs the model never to reproduce them. It is not affiliated with or endorsed by Vince Gilligan, AMC, Sony Pictures Television or Apple TV+.
