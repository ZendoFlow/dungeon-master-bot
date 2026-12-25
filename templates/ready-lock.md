# Ready Lock: {{TICKET_ID}} {{TITLE}}

A ticket is **Ready** only when every required field below is filled. No builder starts before the Ready Lock is written and locked, and before the Product Manager sets the PM Approval Gate to `APPROVED`.

The Product Manager is the Dungeon Master Bot in its PM role by default, or the configured dedicated PM bot override when set. Product decisions are approved by that PM. SWE, ARCH and QA compare the work against this lock **and** the Living Product Document.

| Field | Value |
| --- | --- |
| Ticket | {{TICKET_ID}} |
| Title | {{TITLE}} |
| Repository | {{REPO}} |
| Base branch | {{BASE_BRANCH}} |
| Priority | {{P0 / P1 / P2 / P3}} |
| Size (story points) | {{SIZE}} |
| Risk tier | {{L0 / L1 / L2 / L3 / L4}} |
| Locked by | {{LOCK_AUTHOR}} |
| Locked at | {{DATE_TIME_ZONE}} |
| Product Manager | {{Dungeon Master Bot PM role \| configured PM bot override}} |
| PM Approval Gate | {{PENDING / APPROVED}} {{DATE}} {{APPROVER}} |
| Product Document | {{DOCUMENT_ID_OR_URL}} version {{VERSION}} last-edited {{TIMESTAMP}} checked {{CHECKED_AT}} |

## Goal
What outcome this ticket delivers, in one or two sentences, and who it is for.

## Acceptance criteria
Observable, testable statements. Each one must be checkable by QA.
- [ ] {{criterion 1}}
- [ ] {{criterion 2}}
- [ ] {{criterion 3}}

L2, L3, and L4 tickets must include at least one blocking golden eval acceptance criterion. Each golden eval names a real de-identified edge case or fixture ID, the expected behavior, and the pass bar. A missing or failing golden eval blocks the ticket.
- [ ] Blocking golden eval: fixture `{{FIXTURE_ID}}` (de-identified real edge case). Expected: {{EXPECTED_BEHAVIOR}}. Pass bar: {{PASS_BAR}}.

## Out of scope
- {{what this ticket deliberately does not change}}

## Verification plan
- Automated: {{tests / lint / build commands to run}}
- CI: required checks that must be green at the exact head SHA: {{check names}}
- Behavior checks: {{manual or end-to-end checks, if any}}
- Deploy check: {{how the production deploy is confirmed green}}
- Golden evals (required for L2+): {{fixture IDs or suite names, or N/A for L0/L1}}
- Shadow-mode burn-in (required for new autonomous routines / write-capable agents): {{DRY_RUN=true defaults, 14-day burn-in, QA verification of shadow-mode traces, and PM or owner approval before dryRun is set to false, or N/A}}

## Risk tier
| Tier | Meaning | Merge requirement |
| --- | --- | --- |
| L0 | Docs, comments, formatting | Exact-head green CI, ARCH PASS, QA PASS |
| L1 | Small isolated code change | Exact-head green CI, ARCH PASS, QA PASS |
| L2 | Feature within one module, backward compatible | Exact-head green CI, ARCH PASS, QA PASS |
| L3 | Cross-module or shared-contract change | Above, plus an extra independent architecture sign-off at that head |
| L4 | Risky: billing, credentials, auth, production data, outbound messages | Above, plus the named human approver given the exact head SHA |

Risk tier: **{{tier}}**. Reason: {{why}}

## Dependencies and constraints
- {{dependencies, feature flags, migrations, ordering}}

## Gates
- Product Manager: {{Dungeon Master Bot PM role / configured PM bot override}}
- PM Approval Gate: {{PENDING / APPROVED}} {{date}} {{approver}}
- Product Document checked: {{id or URL}} {{version or last-edited timestamp}}
- SWE head SHA: {{filled after build}}
- ARCH: {{PASS / FAIL}} at {{head SHA}}
- QA: {{PASS / FAIL}} at {{head SHA}}, CI {{green / failing / pending}} at {{head SHA}}
- PM product-behavior sign-off: {{PENDING / APPROVED}} {{date}} {{approver}} (required before release-ready)
- Any new push voids every earlier gate; re-run ARCH and QA at the new head.

## Done
Done = merged **and** production deploy green, confirmed by a fresh readback.
- Merge commit: {{SHA}}
- Deploy run: {{link or id}} and result {{green / failed}}
- Readback: {{what was checked, when}}
