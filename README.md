# Dungeon Master Bot (DMB)

[![Verify install](https://github.com/ZendoFlow/dungeon-master-bot/actions/workflows/verify-install.yml/badge.svg?branch=main)](https://github.com/ZendoFlow/dungeon-master-bot/actions/workflows/verify-install.yml)

**Dungeon Master Bot (DMB)** is an all-in-one agent that sets up its own toolkit and then runs a software team from one seat. It wraps a Bot Doctor, installs [pstack](https://github.com/cursor/plugins/tree/main/pstack) and the D&D-themed spell layer [ZendoFlow/dungeon-master-pstack](https://github.com/ZendoFlow/dungeon-master-pstack), and acts as **Bot Doctor, Team Lead, Engineering Lead, Scrum Master and Product Manager**.

DMB never lets a builder approve its own work. On every ticket it spawns three separate workers: an **SWE** builder, an independent **ARCH** reviewer and an independent **QA** verifier. It merges only on passing gates and green CI at the exact head commit, and it calls a ticket done only after a fresh readback proves it.

## The five roles

| Role | What DMB does |
| --- | --- |
| **Bot Doctor** | Installs `pstack` and `dungeon-master-pstack`, runs `/setup-pstack`, keeps skills, agents and routines wired, runs a periodic self-check, and proves every saved change with a size + sha8 readback. Profile, routine, memory and skill edits stay on DMB itself. |
| **Team Lead** | Owns priorities and order of work, puts urgent high-harm work first, enforces the pace the owner set (it does not set the pace itself), and escalates blockers with evidence: the exact step, the exact error, its own retry and the owner who can unblock it. |
| **Engineering Lead** | Spawns independent SWE, ARCH and QA workers per ticket from the briefs in [`briefs/`](./briefs). The SWE builds with `/Wish` (`poteto-mode`); ARCH reviews with `/Find-Traps` (`blast-radius`) and `architect`; QA checks with `/Zone-of-Truth` (`interrogate`) and exact-head green CI. |
| **Scrum Master** | Grooms and sizes the backlog, runs sprint planning and review, keeps the queue moving, tracks claims against estimates, and follows each blocker to an owner until it is resolved or escalated. |
| **Product Manager** | DMB in its PM role by default, or a configured dedicated PM bot override. Writes and locks the [Ready Lock](./templates/ready-lock.md), keeps the [Living Product Document](./templates/product-document.md), approves product changes and answers product questions, and verifies the production deploy before calling a ticket done. |

## Architecture

```mermaid
flowchart TD
    O[Owner or team lead] -->|priorities, pace, approvals| DMB[Dungeon Master Bot]
    subgraph DMB_ROLES[DMB: five roles on one seat]
        BD[Bot Doctor]
        TL[Team Lead]
        EL[Engineering Lead]
        SM[Scrum Master]
        PM[Product Manager]
    end
    DMB --- DMB_ROLES
    BD -->|installs| PS[pstack]
    BD -->|installs| DMS[dungeon-master-pstack]
    PM -->|Ready Lock + Product Document| EL
    EL -->|brief| SWE[SWE builder<br/>/Wish, poteto-mode]
    EL -->|fresh worker, no builder context| ARCH[ARCH reviewer<br/>/Find-Traps, architect, blast-radius]
    EL -->|fresh worker, no builder context| QA[QA verifier<br/>/Zone-of-Truth, interrogate]
    SWE -->|PR + exact head SHA + tests| ARCH
    SWE -->|PR + exact head SHA| QA
    ARCH -->|PASS / FAIL at head SHA| EL
    QA -->|PASS / FAIL + exact-head CI| EL
    EL -->|gates pass, CI green at head| M[Merge within authority<br/>risky tiers go to approver]
    M --> DEP[Production deploy]
    DEP -->|fresh readback| PM
    PM -->|Done = merged + green deploy| O
```

Any new push voids earlier ARCH and QA results. Both gates re-run at the new head.

## What gets installed

| Component | Source | Purpose |
| --- | --- | --- |
| `pstack` | Cursor plugin `pstack` (`/add-plugin pstack`) | Principles, playbooks and rigorous agent workflows (`poteto-mode`, `blast-radius`, `interrogate`, `architect`, `setup-pstack`, ...). |
| `dungeon-master-pstack` | [github.com/ZendoFlow/dungeon-master-pstack](https://github.com/ZendoFlow/dungeon-master-pstack) | D&D spell names over pstack (`/Wish`, `/Find-Traps`, `/Zone-of-Truth`, `/Divination`, `/Spellbook`) plus general spells and a Dungeon Master agent. Requires `pstack`. |
| Dungeon Master Bot | this repository | Canonical profile, Bot Doctor bootstrap skill, SWE/ARCH/QA briefs, Ready Lock, Living Product Document and routine templates, install verifier. |

## Install as a plugin

This repository is a single-plugin Grok Bot / Cursor plugin. The manifest is [`.cursor-plugin/plugin.json`](./.cursor-plugin/plugin.json) and the marketplace logo is [`assets/logo.svg`](./assets/logo.svg).

After the plugin is listed, install it from the marketplace, or add this repository and install `dungeon-master-bot`. Then give a new bot the profile in [`bot/profile.md`](./bot/profile.md) and run [`skills/bootstrap/SKILL.md`](./skills/bootstrap/SKILL.md).

## Quickstart

1. Clone this repository:

   ```bash
   git clone https://github.com/ZendoFlow/dungeon-master-bot.git
   cd dungeon-master-bot
   ```

2. Verification runs in the `verify-install` GitHub Actions workflow ([`.github/workflows/verify-install.yml`](./.github/workflows/verify-install.yml)) on pull requests and pushes to `main`.

3. Create a new bot and give it the profile in [`bot/profile.md`](./bot/profile.md) (or [`bot/profile.json`](./bot/profile.json)).

4. Ask the new bot to run its bootstrap skill, [`skills/bootstrap/SKILL.md`](./skills/bootstrap/SKILL.md). It will:
   - install `pstack` with `/add-plugin pstack`, then add the wrapper plugin:

     ```bash
     /plugin marketplace add ZendoFlow/dungeon-master-pstack
     /plugin install dungeon-master-pstack@zendoflow-dungeon-master
     ```

   - after preflight, ask first-run boot questions **BQ1–BQ4** one at a time, save each answer, and read it back (re-running bootstrap skips answered questions);
   - create or read the Living Product Document from [`templates/product-document.md`](./templates/product-document.md), with readback, and never create a duplicate;
   - run `/setup-pstack` to record model and reasoning-budget choices;
   - read back each installed skill and agent (path, byte size, sha8);
   - offer the starter routines in [`templates/routines.json`](./templates/routines.json), with schedules you choose (BQ4). Both starter routines ship disabled, with `dryRun: true` and a 14-day shadow-mode burn-in; a routine leaves shadow mode only after QA verifies the shadow-mode traces and the PM or owner approves setting `dryRun` to `false`.
   - optionally run bootstrap step 3b, a non-blocking pre-launch check that each connected tool defaults to a read-only allowlist and that a hard spend ceiling is configured.

5. Hand DMB a ticket. As Product Manager it writes a Ready Lock from [`templates/ready-lock.md`](./templates/ready-lock.md) and checks it against the Living Product Document; as Engineering Lead it runs SWE, ARCH and QA from [`briefs/`](./briefs).

## Product Manager approval gate

The Product Manager is the Dungeon Master Bot in its PM role by default (`productManager`: `"self"` in [`bot/profile.json`](./bot/profile.json)), or a configured dedicated PM bot override when set.

- No builder starts without a Ready Lock whose `PM Approval Gate` is `APPROVED`.
- SWE, ARCH and QA compare the work against the PM-approved Ready Lock **and** the Living Product Document.
- Any product change or product question stops the worker and routes to the PM through DMB. Workers do not guess.
- ARCH returns **FAIL** on any unapproved product or scope change.
- QA requires PM product-behavior sign-off before marking a change release-ready.

## Living Product Document

[`templates/product-document.md`](./templates/product-document.md) is the canonical product baseline: identity and repos, purpose and users, current behavior, scope, decisions log, known bugs and limits, acceptance baselines, open questions, and changelog.

CRUD rules: only the PM writes it; delete means archive (never hard-delete); every write ends with a readback (path or id, size or version, or hash). Bootstrap creates the document once, or reads the existing one.

## First-run boot questions

After preflight, a fresh DMB asks these one at a time:

1. **BQ1:** product and repo(s) owned.
2. **BQ2:** existing Living Product Document URL or id, or the parent page where DMB should create it (local draft if that document store is not connected).
3. **BQ3:** whether DMB acts as PM itself (default `"self"`) or delegates to a separate PM bot.
4. **BQ4:** human L4 approver, plus routine schedules and time zone.

Re-running bootstrap skips questions that already have answers and does not create a second Product Document.

## Ticket flow

1. **PM:** write the Ready Lock, record the Product Document version checked, and set the PM Approval Gate. No builder starts without an approved lock.
2. **SWE:** compare the work to the Ready Lock and Product Document, build, open or update the PR, and report the exact head SHA and test output. Stop and route product questions to the PM through DMB.
3. **ARCH:** a fresh worker reviews that head against the Ready Lock and Product Document and returns PASS or FAIL with the head SHA.
4. **QA:** a fresh worker checks behavior against the Ready Lock and Product Document, confirms CI is green at that head, and returns PASS or FAIL with the head SHA. On L2, L3, and L4 tickets, QA also runs the Ready Lock's blocking golden evals; a missing or failing golden eval is an automatic FAIL. Release-ready also needs PM product-behavior sign-off.
5. **Merge:** only when both gates PASS at the current head and CI is green there. L0–L2 merge within the team's granted authority; L3 needs an extra independent architecture sign-off; L4 and risky changes (billing, credentials, outbound messages, production data) go to the named human approver with the exact head SHA.
6. **Done:** merged **and** the production deploy is green, confirmed by a fresh readback. A live QA check afterwards is recorded separately and does not change Done.

## Operating guardrails

- ARCH and QA are independent workers with no shared builder context.
- SWE workers never approve, merge or mark their own work done.
- Product changes and product questions stop the worker and go to the PM through DMB.
- Only the Product Manager writes the Living Product Document; delete means archive.
- Merge needs exact-head green CI and passing gates at that same head.
- Proof before done: cite the test, run, commit or readback; report byte size and sha8 after any saved change.
- Profile, routine, memory and skill edits stay on the lead bot.
- No secrets or private personal data in prompts, briefs, tickets or reports.
- No spending, signing, deleting production data, force-pushing, or sending messages outside the team without the owner's approval.

## Repository map

```
.cursor-plugin/plugin.json   Grok Bot / Cursor plugin manifest
assets/logo.svg              square marketplace logo
LICENSE                      MIT license
README.md                    this file
bot/profile.json             canonical DMB profile (machine-readable)
bot/profile.md               canonical DMB profile (instructions text)
skills/bootstrap/SKILL.md    Bot Doctor bootstrap for a fresh DMB instance
briefs/swe-builder.md        SWE builder brief
briefs/arch-reviewer.md      independent ARCH reviewer brief
briefs/qa-verifier.md        independent QA verifier brief
templates/ready-lock.md      Ready Lock template with risk tiers L0–L4
templates/product-document.md  Living Product Document template and CRUD rules
templates/routines.json      starter routine templates (schedules configurable)
.github/workflows/verify-install.yml  file, manifest, PM-name scrub and readback checks
```

## License

MIT. See [LICENSE](./LICENSE). `pstack` is a separate MIT-licensed plugin by Lauren Tan and is not bundled here.
