# Sweep recipe

IDs, channel names and people are in `local/context.md`.

## 1. Notion changelog pages

- One page per release in the Changelog archive database, titled `Changelog: <Month> <D>, <Year>`,
  with a Release Date property, an RC link to the release channel, and sections New ✨,
  Improvements 🔨, Fixes 🦂, Internal only.
- `notion-search` for `Changelog: <Month> <Year>`, then `notion-fetch` each page of the month.
  Also fetch the last page of the previous month: its production promotion often lands in
  the first days of the month in question.
- The newest page may describe a release candidate still on staging. Treat it as shipped
  only if the Linear Released check (below) agrees or the release channel shows the
  production promotion.
- Placeholders `Title. Text text.` mean the section was never written. Shipped work can be
  missing from the changelog entirely; the Linear check catches it.
- Internal only holds flag-gated or enterprise work. Operator-facing items filed there are
  worth flagging to Hristo as a side finding.

## 2. Linear, shipped

`list_issues` with team `Core FMS`, state `Released`, `completedAt` three days before the
month start, fields `id, title, status, completedAt, project, labels, assignee`, limit 150.
The shipped-sync routine moves tickets to Released after each production deployment, so a
ticket Released on the 1st to 3rd may belong to the previous month's last release; judge by
the changelog page it appears in.

Labels that matter for ranking: the CS top request label, the customer labels, `Bug`
(exclude unless the fix is a story), `Theme: …`.

## 3. Linear, upcoming

Same team, states `PR in Review`, `Merged`, `In QA / Design Review`, `updatedAt` -P14D.
These are tease candidates and "ships before month end" items. Hristo decides which ones
are safe to promise; the thread's other PMs post such items with an inline caveat.

## 4. Ownership check

An item in the changelog with no Core FMS ticket in the Released list belongs to another
team (Revenue Management, Storefront, Onboarding, AI, Reporting, Platform). Leave it out
and name it in the "left out as not ours" line so he does not claim it.

## 5. Release channel (optional)

The release channel's "deployed on production and pilot" posts are the ground truth when
Linear and Notion disagree. Search `release has been deployed in:<release channel>`.
