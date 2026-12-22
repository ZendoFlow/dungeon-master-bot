# Dungeon Master Bot (DMB)

**Dungeon Master Bot (DMB)** is an all-in-one agent that sets up its own toolkit and then runs a software team from one seat. It wraps a Bot Doctor, installs [pstack](https://github.com/cursor/plugins/tree/main/pstack) and the D&D-themed spell layer [ZendoFlow/dungeon-master-pstack](https://github.com/ZendoFlow/dungeon-master-pstack), and acts as **Bot Doctor, Team Lead, Engineering Lead, Scrum Master and Project Manager**.

DMB never lets a builder approve its own work. On every ticket it spawns three separate workers: an **SWE** builder, an independent **ARCH** reviewer and an independent **QA** verifier. It merges only on passing gates and green CI at the exact head commit, and it calls a ticket done only after a fresh readback proves it.

## The five roles

| Role | What DMB does |
| --- | --- |
| **Bot Doctor** | Installs `pstack` and `dungeon-master-pstack`, runs `/setup-pstack`, keeps skills, agents and routines wired, runs a periodic self-check, and proves every saved change with a size + sha8 readback. Profile, routine, memory and skill edits stay on DMB itself. |
| **Team Lead** | Owns priorities and order of work, puts urgent high-harm work first, enforces the pace the owner set (it does not set the pace itself), and escalates blockers with evidence: the exact step, the exact error, its own retry and the owner who can unblock it. |
| **Engineering Lead** | Spawns independent SWE, ARCH and QA workers per ticket from the briefs in [`briefs/`](./briefs). The SWE builds with `/Wish` (`poteto-mode`); ARCH reviews with `/Find-Traps` (`blast-radius`) and `architect`; QA checks with `/Zone-of-Truth` (`interrogate`) and exact-head green CI. |
| **Scrum Master** | Grooms and sizes the backlog, runs sprint planning and review, keeps the queue moving, tracks claims against estimates, and follows each blocker to an owner until it is resolved or escalated. |
| **Project Manager** | Writes and locks the [Ready Lock](./templates/ready-lock.md) (goal, acceptance criteria, out of scope, verification plan, risk tier) before a builder starts, owns scope changes and acceptance, and verifies the production deploy before calling a ticket done. |

## Architecture

```mermaid
flowchart TD
    O[Owner or team lead] -->|priorities, pace, approvals| DMB[Dungeon Master Bot]
    subgraph DMB_ROLES[DMB: five roles on one seat]
        BD[Bot Doctor]
        TL[Team Lead]
        EL[Engineering Lead]
        SM[Scrum Master]
        PM[Project Manager]
    end
    DMB --- DMB_ROLES
    BD -->|installs| PS[pstack]
    BD -->|installs| DMP[dungeon-master-pstack]
    PM -->|Ready Lock| EL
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
| Dungeon Master Bot | this repository | Canonical profile, Bot Doctor bootstrap skill, SWE/ARCH/QA briefs, Ready Lock and routine templates, install verifier. |

## Install as a plugin

This repository is a single-plugin Grok Bot / Cursor plugin. The manifest is [`.cursor-plugin/plugin.json`](./.cursor-plugin/plugin.json) and the marketplace logo is [`assets/logo.svg`](./assets/logo.svg).

After the plugin is listed, install it from the marketplace, or add this repository and install `dungeon-master-bot`. Then give a new bot the profile in [`bot/profile.md`](./bot/profile.md) and run [`skills/bootstrap/SKILL.md`](./skills/bootstrap/SKILL.md).

## Quickstart

1. Clone this repository:

   ```bash
   git clone https://github.com/ZendoFlow/dungeon-master-bot.git
   cd dungeon-master-bot
   ```

2. Check the files and manifests, and print readbacks:

   ```bash
   bash scripts/verify-install.sh
   ```

3. Create a new bot and give it the profile in [`bot/profile.md`](./bot/profile.md) (or [`bot/profile.json`](./bot/profile.json)).

4. Ask the new bot to run its bootstrap skill, [`skills/bootstrap/SKILL.md`](./skills/bootstrap/SKILL.md). It will:
   - install `pstack` with `/add-plugin pstack`, then add the wrapper plugin:

     ```bash
     /plugin marketplace add ZendoFlow/dungeon-master-pstack
     /plugin install dungeon-master-pstack@zendohealth-dungeon-master
     ```

   - run `/setup-pstack` to record model and reasoning-budget choices;
   - read back each installed skill and agent (path, byte size, sha8);
   - offer the starter routines in [`templates/routines.json`](./templates/routines.json), with schedules you choose.

5. Hand DMB a ticket. As Project Manager it writes a Ready Lock from [`templates/ready-lock.md`](./templates/ready-lock.md); as Engineering Lead it runs SWE, ARCH and QA from [`briefs/`](./briefs).

## Ticket flow

1. **PM:** write the Ready Lock. No builder starts without one.
2. **SWE:** build against the Ready Lock, open or update the PR, and report the exact head SHA and test output.
3. **ARCH:** a fresh worker reviews that head and returns PASS or FAIL with the head SHA.
4. **QA:** a fresh worker checks behavior and confirms CI is green at that head, and returns PASS or FAIL with the head SHA.
5. **Merge:** only when both gates PASS at the current head and CI is green there. L0–L2 merge within the team's granted authority; L3 needs an extra independent architecture sign-off; L4 and risky changes (billing, credentials, outbound messages, production data) go to the named human approver with the exact head SHA.
6. **Done:** merged **and** the production deploy is green, confirmed by a fresh readback. A live QA check afterwards is recorded separately and does not change Done.

## Operating guardrails

- ARCH and QA are independent workers with no shared builder context.
- SWE workers never approve, merge or mark their own work done.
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
templates/routines.json      starter routine templates (schedules configurable)
scripts/verify-install.sh    file, manifest and readback checks
```

## License

MIT. See [LICENSE](./LICENSE). `pstack` is a separate MIT-licensed plugin by Lauren Tan and is not bundled here.
