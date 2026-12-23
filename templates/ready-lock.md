# Ready Lock: {{TICKET_ID}} {{TITLE}}

A ticket is **Ready** only when every required field below is filled. No builder starts before the Ready Lock is written and locked by the Project Manager role, and before the owning Product Manager sets the PM Approval Gate to `APPROVED`.

Product ownership: `DMP` owns the DM Products (`DMS` = `ZendoFlow/dungeon-master-pstack`, `DMB` = `ZendoFlow/dungeon-master-bot`). `PMB` owns all other ZendoFlow products. All product decisions must be approved by the owning Product Manager.

| Field | Value |
| --- | --- |
| Ticket | {{TICKET_ID}} |
| Title | {{TITLE}} |
| Repository | {{REPO}} |
| Base branch | {{BASE_BRANCH}} |
| Priority | {{P0 / P1 / P2 / P3}} |
| Size (story points) | {{SIZE}} |
| Risk tier | {{L0 / L1 / L2 / L3 / L4}} |
| Locked by | {{PROJECT_MANAGER}} |
| Locked at | {{DATE_TIME_ZONE}} |
| Owning PM | {{DMP for DMS/DMB \| PMB for all other products}} |
| PM Approval Gate | {{PENDING / APPROVED}} {{DATE}} {{APPROVER}} |

## Goal
What outcome this ticket delivers, in one or two sentences, and who it is for.

## Acceptance criteria
Observable, testable statements. Each one must be checkable by QA.
- [ ] {{criterion 1}}
- [ ] {{criterion 2}}
- [ ] {{criterion 3}}

## Out of scope
- {{what this ticket deliberately does not change}}

## Verification plan
- Automated: {{tests / lint / build commands to run}}
- CI: required checks that must be green at the exact head SHA: {{check names}}
- Behavior checks: {{manual or end-to-end checks, if any}}
- Deploy check: {{how the production deploy is confirmed green}}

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
- Owning PM: {{DMP / PMB}}
- PM Approval Gate: {{PENDING / APPROVED}} {{date}} {{approver}}
- SWE head SHA: {{filled after build}}
- ARCH: {{PASS / FAIL}} at {{head SHA}}
- QA: {{PASS / FAIL}} at {{head SHA}}, CI {{green / failing / pending}} at {{head SHA}}
- Owning PM product-behavior sign-off: {{PENDING / APPROVED}} {{date}} {{approver}} (required before release-ready)
- Any new push voids every earlier gate; re-run ARCH and QA at the new head.

## Done
Done = merged **and** production deploy green, confirmed by a fresh readback.
- Merge commit: {{SHA}}
- Deploy run: {{link or id}} and result {{green / failed}}
- Readback: {{what was checked, when}}
