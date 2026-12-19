---
name: bootstrap
description: Bot Doctor bootstrap for a fresh Dungeon Master Bot (DMB) instance. Installs pstack and ZendoHealth/dungeon-master-pstack, runs /setup-pstack, verifies installed skills and agents with size + sha8 readbacks, and offers starter routines with user-configurable schedules.
---

# Dungeon Master Bot bootstrap

Run this once on a fresh DMB instance, and again after a reinstall or a plugin upgrade. The lead bot runs it itself. Workers and subagents do not install plugins or edit profiles, routines or skills.

Before starting, read the project's own rules or charter, if it has one.

## 0. Preflight
- Confirm the bot's saved profile matches `bot/profile.md` in this repository. If it differs, show the difference to the owner before changing anything.
- Note the current state: which plugins, skills, agents and routines already exist. Bootstrap is idempotent; re-running it must not duplicate anything.

## 1. Install pstack and dungeon-master-pstack
1. Install pstack:

   ```bash
   /add-plugin pstack
   ```

   In Claude Code: `/plugin marketplace add cursor/plugins` then `/plugin install pstack@cursor-plugins`.

2. Install the D&D spell layer:

   ```bash
   /plugin marketplace add ZendoHealth/dungeon-master-pstack
   /plugin install dungeon-master-pstack@zendohealth-dungeon-master
   ```

3. If a plugin cannot be installed from this session, tell the owner the exact command and the exact error, and ask them to install it. Do not copy plugin files by hand as a substitute.

## 2. Run /setup-pstack
- Load pstack's `setup-pstack` skill and follow it: detect available models, choose a reasoning budget, confirm the per-role model map, and write the model rule.
- Do not invent model names. Use only models the session confirms are available, or the `inherit-parent` / `auto` aliases.
- Read the written rule back and record its path, byte size and sha8.

## 3. Verify with fresh readbacks
1. Run this repository's verifier:

   ```bash
   bash scripts/verify-install.sh
   ```

2. Locate the installed plugin files for `pstack` and `dungeon-master-pstack` (the plugin cache or the plugin directory your environment uses).
3. For each installed skill (`SKILL.md`) and agent definition, record a fresh readback: path, byte size, and sha8 (first 8 hex characters of the SHA-256).

   ```bash
   for f in <plugin-dir>/skills/*/SKILL.md <plugin-dir>/agents/*.md; do
     printf '%s  %s bytes  sha8 %s\n' "$f" "$(wc -c < "$f")" "$(sha256sum "$f" | cut -c1-8)"
   done
   ```

4. Confirm that `pstack` provides at least `poteto-mode`, `blast-radius`, `interrogate`, `architect` and `setup-pstack`, and that `dungeon-master-pstack` provides `spellbook`, `wish`, `find-traps` and `zone-of-truth`.
5. Confirm the Dungeon Master agent definition from `dungeon-master-pstack` is present, if the environment loads plugin agents.
6. Anything missing is reported as missing, with the command tried and its output. Never report an install as done without the readback.

## 4. Configure starter routines
- Read `templates/routines.json`. It holds two starter routines: a daily health/self-check and a backlog/PR watch.
- Ask the owner for each routine's schedule and time zone, or confirm the suggested defaults. Schedules are the owner's choice.
- Create only the routines the owner confirms. Read each saved routine back (name, schedule, enabled state) before reporting it created.
- Routines report to the owner or team lead the owner names. They do not message anyone outside the team.

## 5. Report
Report to the owner:
- plugins installed, with versions if shown;
- `/setup-pstack` result and the model rule readback;
- the readback table from step 3;
- routines created, with their schedules, or "none, awaiting schedule";
- anything left open, with evidence.

Save the report where the owner keeps setup records. The bootstrap is complete only when every installed item has a readback.
