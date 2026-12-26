---
name: bootstrap
description: Bot Doctor bootstrap for a fresh Dungeon Master Bot (DMB) instance. Installs pstack and ZendoFlow/dungeon-master-pstack, runs /setup-pstack, asks first-run boot questions BQ1–BQ4 one at a time, creates or reads the Living Product Document with readback, verifies installed skills and agents with size + sha8 readbacks, and offers starter routines with user-configurable schedules.
---

# Dungeon Master Bot bootstrap

Run this once on a fresh DMB instance, and again after a reinstall or a plugin upgrade. The lead bot runs it itself. Workers and subagents do not install plugins or edit profiles, routines or skills.

Before starting, read the project's own rules or charter, if it has one.

Bootstrap is idempotent. Re-running it must not duplicate plugins, routines, boot answers, or the Living Product Document. Skip any boot question that already has a saved answer.

## 0. Preflight
- Confirm the bot's saved profile matches `bot/profile.md` in this repository. If it differs, show the difference to the owner before changing anything.
- Note the current state: which plugins, skills, agents and routines already exist; which boot questions in `bot/profile.json` (`bootQuestions`) already have answers; whether `productDocument` already points at a document.
- Load saved boot answers from the bot's stored profile or setup record. Treat a question as answered only when the answer and its readback are both present.

## 0b. First-run boot questions (one at a time)
Ask unanswered questions in order. Ask **one** question, wait for the answer, save it, read it back, then ask the next. Do not batch BQ1–BQ4 into one prompt.

Save each answer into `bootQuestions` (and the matching config keys) and read back the saved record: question id, answer, path, byte size and sha8 of the saved profile or setup record.

### BQ1 — Product and repo(s) owned
- Ask: which product and repo(s) does this Dungeon Master Bot own?
- Save the product name and repository list.
- If BQ1 is already answered, skip it and keep the saved answer.

### BQ2 — Living Product Document
- Ask: what is the existing Living Product Document URL or id, or the parent page where DMB should create it?
- If a document URL or id is given, record it in `productDocument.location`. Do not create another document.
- If only a parent page is given, create **one** Living Product Document from `templates/product-document.md` under that parent, then record the new id or URL.
- If the document store is not connected, create a local draft at `productDocument.location.localFallbackPath` (default `docs/product-document.md`) from `templates/product-document.md`. If that local file already exists, read it; do not overwrite it with a blank template.
- After create or read, record `productDocument.lastChecked` and read back path or id, byte size or version, and sha8 when the document is a local file.
- If BQ2 is already answered and the document still exists, skip creation and read the existing document with a fresh readback.

### BQ3 — Product Manager
- Ask: should DMB act as Product Manager itself, or delegate to a separate PM bot?
- Default: `productManager` = `"self"` (Dungeon Master Bot in its PM role).
- If the owner names a dedicated PM bot, save that override in `productManager`.
- Read back the saved `productManager` value.
- If BQ3 is already answered, skip it.

Continue with install, setup and verify (steps 1–3). Ask BQ4 in step 4.

## 1. Install pstack and dungeon-master-pstack
1. Install pstack:

   ```bash
   /add-plugin pstack
   ```

   In Claude Code: `/plugin marketplace add cursor/plugins` then `/plugin install pstack@cursor-plugins`.

2. Install the D&D spell layer:

   ```bash
   /plugin marketplace add ZendoFlow/dungeon-master-pstack
   /plugin install dungeon-master-pstack@zendoflow-dungeon-master
   ```

3. If a plugin cannot be installed from this session, tell the owner the exact command and the exact error, and ask them to install it. Do not copy plugin files by hand as a substitute.

## 2. Run /setup-pstack
- Load pstack's `setup-pstack` skill and follow it: detect available models, choose a reasoning budget, confirm the per-role model map, and write the model rule.
- Do not invent model names. Use only models the session confirms are available, or the `inherit-parent` / `auto` aliases.
- Read the written rule back and record its path, byte size and sha8.

## 3. Verify with fresh readbacks
1. Confirm this repository's verification passed in the `verify-install` GitHub Actions workflow (`.github/workflows/verify-install.yml`), which runs the install checks inline on pull requests and pushes to `main`. This repository ships no local verifier script, so do not run, create, or download one. Record the workflow result and the commit SHA it ran on. If that result cannot be read from this session, record the check as open, with the reason, and continue with the readbacks below.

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

## 3b. Connector allowlists and spend ceilings (optional pre-launch check)
This step is optional. It does not block bootstrap. Run it after step 3 and before step 4 when the owner wants a pre-launch check. Skip it if the owner declines.

1. List connected MCP servers and other external tools. Do not print secrets, tokens, or credential values.
2. Check that each connected tool defaults to a read-only allowlist. Enabling writes requires a Ready Lock and a PM or owner gate.
3. Check that a hard spend ceiling is configured per project or client before any unattended routine runs.
4. Record the allowlist status and the spend-ceiling status for the step 5 report. If a check cannot run, record that as open, with evidence. Continue bootstrap either way.

## 4. BQ4 and starter routines
BQ4 reuses this routine step. Ask it only if BQ4 is unanswered.

- Ask: who is the human L4 approver, and what schedule and time zone should each starter routine use?
- Read `templates/routines.json`. It holds two starter routines: a daily health/self-check and a backlog/PR watch.
- Ask the owner for each routine's schedule and time zone, or confirm the suggested defaults. Schedules are the owner's choice.
- Create only the routines the owner confirms. Read each saved routine back (name, schedule, enabled state) before reporting it created.
- Routines report to the owner or team lead the owner names. They do not message anyone outside the team.
- Save the L4 approver and the routine choices as the BQ4 answer, then read that answer back.
- If BQ4 is already answered, skip the questions. Confirm the saved L4 approver and existing routines with a readback. Do not create duplicate routines.

## 5. Report
Report to the owner:
- plugins installed, with versions if shown;
- `/setup-pstack` result and the model rule readback;
- the readback table from step 3;
- BQ1–BQ4 answers, each with its readback, or "skipped, already answered";
- Living Product Document path or id, with readback (created or already present);
- `productManager` value (`self` or the dedicated PM bot override);
- routines created, with their schedules, or "none, awaiting schedule";
- connector allowlist and spend-ceiling status from step 3b, or "skipped, optional check not run";
- anything left open, with evidence.

Save the report where the owner keeps setup records. The bootstrap is complete only when every installed item has a readback.
