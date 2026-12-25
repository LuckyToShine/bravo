# bravo v1.0.0

Released 2026-12-20: https://github.com/LuckyToShine/bravo/releases/tag/v1.0.0

Status below is as of 2026-12-25.

## What it contains

- `SKILL.md`: the four-stage workflow (character riddle, corkboard, stress-test, drafting) and the reference map.
- `references/`: 13 files, opened only when needed.
- `evals/`: 22 cases with graders, and `trigger-queries.json` with 20 prompts for tuning the description.
- `flake.nix`: package, `nix run` installer, overlay and Home Manager module.
- Release assets: `bravo.skill` and `bravo-1.0.0.skill` (the same file under two names).

The workflow, references and install paths match 0.3.0. Version 1.0.0 added seven eval cases, the trigger queries and the direct download. See `CHANGELOG.md`.

Added after the tag, so not in v1.0.0: `.github/workflows/release.yml`, `scripts/golden.sh` and `tests/golden/`.

## Install

| Where | Command |
|---|---|
| Claude apps | Upload [`bravo.skill`](https://github.com/LuckyToShine/bravo/releases/latest/download/bravo.skill) as a skill |
| Claude Code | `git clone https://github.com/LuckyToShine/bravo ~/.claude/skills/bravo` |
| npx | `npx skills add LuckyToShine/bravo` |
| Nix | `nix run github:LuckyToShine/bravo` |
| Home Manager | import `homeManagerModules.default`, set `programs.bravo.enable = true;` |

The clone and Nix commands follow `main`, not the tag. To pin this release, use `git clone --branch v1.0.0 ...` or `github:LuckyToShine/bravo/v1.0.0`. Details are in `README.md`.

## Verify

```sh
sh scripts/lint.sh      # files, counts and versions agree
sh scripts/golden.sh    # structure of the samples in tests/golden/
claude plugin eval .    # billed: runs every case with and without the skill
```

The first two are offline and call no model. `golden.sh` checks structure, not story quality; only the evals test what the skill makes a model write.

## Milestone checklist

Done:

- [x] Tag and GitHub release v1.0.0, with `bravo.skill` attached. The README's download link works, and the files inside match the tag.
- [x] `scripts/lint.sh` passes locally, and in CI on the tag and on `4ead7cb`.
- [x] `nix flake check` passes in CI on the tag and on `4ead7cb`. This does not run the installer.
- [x] `scripts/golden.sh` passes locally (12 cases). CI does not run it yet.

Open:

- [ ] Run `claude plugin eval .` and record the scores. No results are recorded in this repo.
- [ ] Settle the README. Edits made after the tag are not committed.
- [ ] Run `nix run github:LuckyToShine/bravo` and check the installed files.
- [ ] Do a real Home Manager install with the module.
- [ ] Run `npx skills add LuckyToShine/bravo` from a clean shell and check the installed files.

## Next release

`.github/workflows/release.yml` runs on every push to `main`. It reads the subject of every commit since the latest tag and picks the version itself:

| Subjects since the tag | Bump | From 1.0.0 |
|---|---|---|
| any `feat:` | major | 2.0.0 |
| no `feat:`, any `fix:` | minor | 1.1.0 |
| only others (`docs:`, `test:`, `ci:`, `chore:`) | none | no release |

This is not standard semver. One small `feat:` commit is enough to publish 2.0.0, whatever else is in the push. A scope or `!` changes nothing: `fix!:` is still a minor bump. The workflow never makes a patch release.

Before pushing a `feat:` or `fix:` commit:

1. Write the notes under `## Unreleased` in `CHANGELOG.md`. The workflow uses that section as the release notes, and falls back to GitHub's generated notes if it is empty.
2. Run `sh scripts/lint.sh` and `sh scripts/golden.sh`.
3. Push to `main`. The workflow lints, runs `scripts/release.sh`, pushes the version commit and tag, builds the package and publishes the release with both `.skill` files.
4. Run `git pull` to get the version commit and tag.

To choose the version yourself, commit the work locally without pushing it, then release by hand. The tree must be clean. X.Y.Z is the version and NOTES.md is your notes file, kept outside the repo:

```sh
sh scripts/release.sh --dry-run X.Y.Z
sh scripts/release.sh X.Y.Z
sh scripts/package.sh
git push --follow-tags
gh release create vX.Y.Z --title "bravo X.Y.Z" --notes-file ../NOTES.md dist/bravo.skill
```

The new tag then sits on the last commit, so the workflow should find nothing left to release. This is read from the workflow, not tested.

Push the version commit and its tag together. If the commit arrives alone, lint fails because `flake.nix` no longer matches the latest tag, and the release workflow may pick its own version. Always attach `bravo.skill`, because the README links to it in the latest release.

The automatic path has not published a release yet. Its only run so far, on `4ead7cb`, correctly made none.
