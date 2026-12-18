# my-skills

Personal Claude Code skills by Hristo Zahariev.

## Skills

| Skill | Description |
|-------|-------------|
| [api-doc-writer](skills/api-doc-writer/SKILL.md) | Turn a cubby PR that adds/changes Operator API fields or endpoints into a standalone, shareable "advance copy" API doc for an external integrator (SM2), in the "Upcoming Operator API — <feature>" house format — grounded in the PR's external_api.md diff; drafted locally, copy/paste on request, nothing posted without a GO. |
| [api-spec](skills/api-spec/SKILL.md) | Turn an API enrichment request into a researched, scoped Linear ticket — researches the current API + data model, identifies the gap, drafts the ticket with variable tables, and preps tracker rows. |
| [cs-requests-triage](skills/cs-requests-triage/SKILL.md) | Batch-groom the CS Request backlog from Linear — fetch, analyze, label, size, and organize tickets with automated triage comments. |
| [cs-requests-update](skills/cs-requests-update/SKILL.md) | Draft a CS-leadership status update on the 🔝 CS Top Request backlog — pull statuses across teams, group by lifecycle, highlight what moved, and format it as a ready-to-send Slack message. |
| [cubby-product-newsletter](skills/cubby-product-newsletter/SKILL.md) | Answer the monthly product-newsletter ask for Core FMS: sweep what shipped (Notion changelog, Linear Released) and what is about to (PR in Review, Merged), hand over a ranked 3-to-10-word shortlist, draft the thread reply in the thread's register on the picks, itso-score it, post on go-ahead, and calibrate from the version actually posted. |
| [doc-writer](skills/doc-writer/SKILL.md) | Turn scattered multi-source context (meetings, Slack, Linear, code, BigQuery, screenshots) into a grounded concept / discovery / alignment doc in Linear, in the "Open questions for All Aboard" house style — drafted locally, published on GO. |
| [itso-score](skills/itso-score/SKILL.md) | Score a draft the way its author would have said it, and rewrite it in his voice. Three questions: does it sound like him, is it to the point, and does it say so what. Six dimensions (Length, Lead, So what, Wording, Specifics, Shape), a verdict (SEND / TRIM / REWRITE), quoted evidence, and the rewritten draft. The wording rules come from the NFX "Magic Words" talk. His real message samples stay in a local-only folder. |
| [north-star-write](skills/north-star-write/SKILL.md) | Write, rework or defend a product-area North Star (direction doc) in a Tesla-Master-Plan shape: one statement on top, last year's plan in four lines, the skeptic's question, moves that each open on their reason with the foundation first, "So, in short", and evidence in an appendix. Drafted from the author's own words, checked against code and data, published to Notion on a go, plus a one-slide branded story image. Also covers the rounds after the first draft: reviewers' comments, moving a theme to an appendix, and reading a review session against the page. |
| [product-doc-writer](skills/product-doc-writer/SKILL.md) | Write a code-grounded internal product-documentation article in Notion for a Cubby feature — narrative from the feature's Linear projects, mechanics verified against the codebase (code is canonical), plus a hand-authored SVG lifecycle diagram uploaded into the page. |
| [release-changelog](skills/release-changelog/SKILL.md) | Assemble a release's Notion changelog entry — pull changelog summaries from the QA comments on the release's PRs, classify items as public vs internal, and update the Notion changelog page. |
| [release-grouping](skills/release-grouping/SKILL.md) | Group a release candidate's PR list under team leads (standalone grouping logic) — resolve each PR's author and map them to their Linear team. |
| [release-rc-watcher](skills/release-rc-watcher/SKILL.md) | Canonical source for the Mon–Fri RC watcher run by BOTH the cloud-primary routine (09:00) and local-fallback scheduled task (09:30): detect the RC (incl. PRs added in-thread), create the Notion changelog shell + draft the Core FMS blurbs into it, and post the two-part threaded breakdown to #release-notes-coordination. |
| [test-feature](skills/test-feature/SKILL.md) | QA-test feature/RC PRs in per-PR preview environments against their acceptance criteria, then post the consolidated results to the Linear ticket (+ a pointer line on the GitHub PR). Formerly `release-testing`. |
| [ticket-writer](skills/ticket-writer/SKILL.md) | Write well-defined Linear engineering issues in a structured spec format — create, spec (structure an existing ticket), or refine. |

## Usage

Install a skill into your Claude Code project:

```bash
claude install-skill https://github.com/hzahariev/my-skills/tree/main/skills/<skill-name>
```

For example, to install `cs-requests-triage`:

```bash
claude install-skill https://github.com/hzahariev/my-skills/tree/main/skills/cs-requests-triage
```

Or copy the `SKILL.md` file into your project's `.claude/skills/<skill-name>/` directory.
