# Changelog

## Unreleased

## v1.0.0 (2026-12-20)

- First stable release. The workflow in SKILL.md, the 13 references and the install paths are the same as in 0.3.0; this release adds tests and a direct download of `bravo.skill`.
- Add seven eval cases: loading from a plain English or Spanish request with no `/bravo`, a season-long ledger for a limited series, and four near-miss cases where the skill should not load (book summary, copyedit, brand copy, trivia about the shows). The suite now has 22 cases.
- Add `trigger-queries.json`, 20 prompts for tuning the skill description with skill-creator.
- Link the Claude apps install step in the README to the `bravo.skill` download from the latest release, and have `scripts/release.sh` remind you to upload that file with every release.
- Bump `actions/checkout` to v5 in CI.

## v0.3.0 (2026-12-08)

- Add `scripts/package.sh`, which builds `dist/bravo.skill` for upload to the Claude apps, and correct the install steps in the README.
- Add `scripts/lint.sh` and a CI workflow that runs it and `nix flake check` on pushes and pull requests. The lint also rejects SKILL.md frontmatter that would not parse as YAML.
- Add Spanish support: `references/espanol.md` and an output rule to reply in the user's language.
- Add a video script format (short-form, YouTube, ads, documentaries) with an A/V Script template and `references/video-scripts.md`.
- Add eight eval cases covering outlining, quick scenes, Slow Burn novels, the dark comedy swap test, dialogue power shifts, Spanish short stories and both video formats. The suite now has 15 cases.
- Add `scripts/release.sh` and this changelog.
- Cut the persona section of SKILL.md to under half its length, keeping the five working rules and the three influences.
- Rewrite the skill description so video scripts, Spanish requests, single scenes and dark comedy trigger the skill, and list what should not trigger it.
- Plain prose pass on the English references: no bold labels, fewer staged contrasts and closers. No rule changed.

## v0.2.0 (2026-12-06)

- Add workflow gates to SKILL.md so outlining, full drafts, diagnosis and quick scenes each run the right stages.
- Add `references/dialogue-and-turns.md` and extend the corner drill, supporting cast, Slow Burn pacing, cold open and template references.
- Harden the eval graders and add three cases (anti-clone guardrail, locked-room corner, revising an existing board), for seven in total.
- Add a Nix flake with `nix run` and a Home Manager module, whose `programs.bravo.targetDirs` takes several install targets.
- Add `npx skills` install instructions, the MIT license and a WebP logo.

## v0.1.0 (2026-12-05)

- First release: SKILL.md with the four-stage workflow (character riddle, corkboard, writers' room stress-test, visual-first drafting) and format adaptations, ten reference files and four eval cases.
