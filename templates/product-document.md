# Living Product Document: {{PRODUCT_NAME}}

This is the canonical product baseline for the Dungeon Master Bot. SWE, ARCH and QA compare proposed work against the PM-approved Ready Lock **and** this document. Product questions are answered from this document by the Product Manager (the Dungeon Master Bot in its PM role by default, or the configured dedicated PM bot override).

Fill every section. A missing required section means the document is incomplete.

## CRUD rules
- **Writes:** only the Product Manager writes this document. SWE, ARCH and QA workers read it; they do not edit it.
- **Create:** the PM creates one Living Product Document per owned product. Do not create a second document for the same product.
- **Read:** workers and DMB read the current document before build, review or verification, and record the id or path plus version or last-edited timestamp checked.
- **Update:** the PM updates sections in place. Each update appends a Decisions log entry and a Changelog entry.
- **Delete:** delete means **archive**. Never hard-delete this document or a required section. Archived material stays readable and is marked archived, with the date and the PM who archived it.
- **Readback:** every write ends with a mandatory readback: path or id, size or version, or hash. Do not report a write as done without that readback.

## 1. Identity & repos
- Product name: {{PRODUCT_NAME}}
- Short name: {{PRODUCT_SHORT_NAME}}
- Repositories owned: {{REPO_LIST}}
- Default branch: {{BASE_BRANCH}}
- Document id or URL: {{DOCUMENT_ID_OR_URL}}
- Version or last-edited timestamp: {{VERSION_OR_TIMESTAMP}}

## 2. Purpose & users
- Purpose: {{what this product is for}}
- Users: {{who it is for}}
- Owner / Product Manager: {{Dungeon Master Bot PM role | configured PM bot override}}

## 3. Current behavior & features
Describe how the product behaves today. Keep statements observable.
- {{feature or behavior 1}}
- {{feature or behavior 2}}

## 4. Scope (in / out)
### In scope
- {{what this product includes}}

### Out of scope
- {{what this product deliberately does not include}}

## 5. Decisions log
Each entry cites its owner: date, time, and message or source id.
| Date | Time | Source id | Owner | Decision |
| --- | --- | --- | --- | --- |
| {{YYYY-MM-DD}} | {{HH:MM TZ}} | {{message or source id}} | {{owner}} | {{decision}} |

## 6. Known bugs & limits
- {{known bug or limit, with ticket id if any}}

## 7. Acceptance baselines
Standing checks that remain true unless a PM-approved Ready Lock changes them.
- [ ] {{baseline 1}}
- [ ] {{baseline 2}}

## 8. Open questions
- {{question}} — owner: {{PM or named owner}} — status: {{open / answered}}

## 9. Changelog
| Date | Time | Version | Author | Change | Readback |
| --- | --- | --- | --- | --- | --- |
| {{YYYY-MM-DD}} | {{HH:MM TZ}} | {{version}} | {{PM}} | {{what changed}} | {{path/id, size/version, or hash}} |
