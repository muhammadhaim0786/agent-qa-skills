# AgentQASkills

Your coding agent says "done." These skills make it prove it.

AgentQASkills is a bundle of practical QA skills for AI coding agents. It teaches Claude Code, Codex, Cursor, and similar tools to verify work the way a senior QA engineer would: reproduce the problem, run the real flow, inspect evidence, name gaps, and avoid calling a guess a fix.

## Why this exists

Coding agents are fast, but speed creates a specific failure mode: the agent writes code, skims the diff, and reports success without exercising the behavior it changed. Human teams pay for that later as flaky tests, silent API drift, broken edge cases, and pull requests that look clean until production traffic arrives.

This project closes that gap with small, direct skill files. Each skill gives the agent a repeatable protocol for one QA job: verification, Playwright test generation, flaky test diagnosis, API contract checks, self review, regression triage, CI failure analysis, PR risk scanning, test case design, and bug report writing.

The content is written from hands-on QA automation practice: Playwright, TypeScript, Page Object Model design, API testing, CI failures, and the daily discipline of proving that software works before anyone merges it.

## Why now

Agent skills are the most-starred format on GitHub right now. Checked 2026-12-01: mattpocock/skills holds about 334K stars, obra/superpowers about 328K, affaan-m/ECC about 312K, and the official anthropics/skills about 201K, with a Hacker News thread the same week noting five of the top ten trending AI repos are skills repos. The gap this pack fills is specific: the big packs cover planning, debugging, and design, while almost none teach an agent to verify its own work like a QA engineer. That is the exact complaint developers keep raising about coding agents, that they report "done" without exercising what they changed.

## Skills included

| Skill | What it teaches the agent |
| --- | --- |
| `prove-it-works` | Run a strict verification protocol before claiming any task is complete. |
| `playwright-test-gen` | Generate maintainable Playwright tests with POM, resilient locators, and real assertions. |
| `flaky-test-diagnosis` | Classify flaky tests by root cause and fix the cause instead of retrying blindly. |
| `api-contract-check` | Compare API behavior against a spec or documented contract and flag drift. |
| `self-review-checklist` | Review an agent-written diff like a careful human reviewer before opening a PR. |
| `regression-triage` | Reproduce, bisect, and scope a regression, then choose fix-forward or revert. |
| `ci-failure-explainer` | Read CI logs, separate signal from noise, and state the one next action. |
| `pr-risk-scan` | Rank risky parts of a pull request and name the tests required before merge. |
| `test-case-design` | Design focused test cases from requirements using proven test design techniques. |
| `bug-report-writing` | Turn vague failures into reproducible bug reports with evidence and severity reasoning. |

## 30-second quickstart

1. Clone or download this repository.
2. Run `./install.sh` to copy the skills into `~/.claude/skills/`.
3. Start your coding agent in any project.
4. Ask it to use a skill, for example: "Use prove-it-works before you tell me this is done."
5. Require evidence in the final answer: commands run, outputs seen, tests passed, and anything not verified.

That is the core habit: no evidence, no done.

## Install for Claude Code

Global install for all projects:

```bash
./install.sh
```

Manual global install:

```bash
mkdir -p ~/.claude/skills
cp -R skills/* ~/.claude/skills/
```

Project install, useful when a team wants the same QA rules in one repo:

```bash
mkdir -p .claude/skills
cp -R /path/to/agent-qa-skills/skills/* .claude/skills/
```

After copying, each folder should sit directly inside the skills directory, like this:

```text
~/.claude/skills/
  prove-it-works/
    SKILL.md
  playwright-test-gen/
    SKILL.md
  flaky-test-diagnosis/
    SKILL.md
```

## Use with Codex or Cursor

Codex and Cursor can use the same material even when their skill loading differs. Point the agent at the relevant `SKILL.md` file and tell it to follow that protocol for the current task.

Examples:

```text
Read skills/prove-it-works/SKILL.md and follow it before marking this task complete.
```

```text
Use skills/playwright-test-gen/SKILL.md to write Playwright coverage for the checkout flow.
```

```text
Use skills/ci-failure-explainer/SKILL.md on this CI log and give me the one next action.
```

You can also copy a single skill folder into a project and reference it from your agent instructions. Start with `prove-it-works` if you only install one.

## Recommended workflow

Use the skills as gates, not decoration:

1. Before implementation, use `test-case-design` when the requirement is fuzzy.
2. During implementation, use `playwright-test-gen` or `api-contract-check` for coverage.
3. Before a PR, use `self-review-checklist` and `pr-risk-scan`.
4. When CI fails, use `ci-failure-explainer` first, then `flaky-test-diagnosis` or `regression-triage` if needed.
5. Before saying done, use `prove-it-works`.
6. When something is broken, use `bug-report-writing` so the next person can reproduce it fast.

## Design principles

- Evidence beats confidence.
- A passing test is useful only when the assertion proves behavior.
- A retry is not a diagnosis.
- A smaller repro is better than a long theory.
- Risk decides test depth: auth, payments, data writes, and migrations need stronger proof.
- If something was not verified, say so plainly.

## Who this is for

- Developers using AI coding agents who want fewer false "done" reports.
- QA engineers who want their review habits encoded into agent workflows.
- Small teams that need practical verification discipline without adding a heavy process.
- Anyone tired of agents fixing symptoms while the root cause stays hidden.

## Contributing

Improvements are welcome. Keep each skill focused on one job, write in direct imperative style, and include concrete checks or examples. Avoid vague advice such as "test carefully" unless it is paired with an exact action.

Good contributions usually do one of these:

- Add a sharper checklist item based on a real failure.
- Add a small example that shows the expected agent behavior.
- Tighten a rule so an agent cannot satisfy it with hand-waving.
- Remove filler that does not change what the agent does.

## License

MIT. See `LICENSE`.

Copyright (c) 2026 Muhammad Haim.
