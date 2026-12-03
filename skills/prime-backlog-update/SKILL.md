---
name: prime-backlog-update
description: Draft a weekly status update on the Prime go-live backlog (the Linear "Prime Backlog" view: every issue carrying the PRIME label, across all squads, minus items shipped or closed more than 30 days ago) — pull current statuses, group by lifecycle, highlight what moved, and format it as a ready-to-send Slack message for #c_prime-storage. Use when the user says "prime backlog update", "prime status update", "where does prime's backlog stand", or invokes /prime-backlog-update.
disable-model-invocation: true
---

# Prime Backlog — Weekly Slack Update

Produce a short, leadership-friendly Slack message on where Prime's go-live feedback stands: what shipped, what's in QA/review, what's committed for dev, what's being scoped, and recent backlog cleanup. Plain-English status (no eng jargon), one ticket per bullet, each bullet leading with its `[TICKET-ID]` and ending with the owning squad.

Scope = the Linear view **Prime Backlog** (https://linear.app/cubbystorage/view/prime-backlog-7e9e48ebdec5): **every issue carrying the workspace label `PRIME`** (label id `9cedd0aa-1a69-49f9-9ecf-b92b993a9b58`), whatever its team or project, **minus issues shipped or closed more than 30 days ago** (`statusType` completed with `completedAt`, or canceled/duplicate with `canceledAt`, before 00:00 UTC of today − 30 days — they stay in the Linear view but are out of the post). On 03 Dec 2026 the view held 478 issues across nine squads (Core FMS 175, Product 116, Communications 89, Onboarding 51, Storefront 16, Revenue Management 15, Reporting 14, AI 1, Design System 1); dropping the 135 shipped and the 48 closed before 03 Nov left **N = 295**. Do **not** filter by team or project.

Scope decision (Hristo, 03 Dec 2026): the post covers whatever is in the view — the whole `PRIME` label — not only the issues inside the projects labelled `Prime Go Live Feedback` (~60 issues), which is what this skill rebuilt before. Same-day refinement: shipped and closed items older than 30 days are excluded, so N stops growing with every old shipment or clean-up.

---

## Step 1 — Find the cutoff and pull the view

### 1a. Cutoff

The cutoff is the `ts` of the most recent prior `Prime backlog — status update` parent message in `#c_prime-storage` (channel `C08RLE6HBQS`): `slack_read_channel` with `oldest` = unix timestamp of today − 14 days, `limit` 100, `response_format` concise, matching the parent on that exact title text. Note its date for the header (`(DD Mon)`) and convert the `ts` to an ISO-8601 UTC timestamp (e.g. `2026-12-02T09:06:27Z`) for the pulls below. If there is no prior post (first run), the cutoff is **00:00 UTC of today − 7 days**; write the header as `new since DD Mon` with that date.

### 1b. Census — one query, no titles

`list_issues` with `label`: `9cedd0aa-1a69-49f9-9ecf-b92b993a9b58` (filter by ID — the name `PRIME` is not unique across teams), **no `team`, no `project`, no `customView`**, `limit`: `250`, `fields`: `id, status, statusType, team, completedAt, canceledAt` — **no titles, no descriptions**. Follow `cursor` until `hasNextPage` is false (two pages at today's size). Dedupe by id — this is the whole view. Then apply the **30-day window** locally: drop every row with `statusType` completed and `completedAt` earlier than 00:00 UTC of today − 30 days, and every row with `statusType` canceled or duplicate and `canceledAt` earlier than that same moment (the label query cannot express "open, or shipped/closed recently", so the census is pulled in full and trimmed here). What remains is **N**: it gives the 📊 counts, the bucket membership for Step 2 and the ids that moved since the cutoff for Step 3. Keep sub-issues (the view shows them).

Never use `customView`: the MCP applies the view's owning team (Product) on top of the saved filter and returns only that team's share — 116 of 478 on 03 Dec 2026 — with `hasNextPage` false, so nothing looks wrong.

Without titles the census is ~480 compact rows and fits inline. If context is tight, delegate it to a subagent that returns only the counts per bucket and per squad plus the id lists per bucket; never pull titles or descriptions for the whole view.

### 1c. Details — titles only for what becomes a bullet

Three filtered pulls, same `label` id, no `team`, `fields`: `id, title, status, team, priority` (add `completedAt` on the third):

1. `state`: `started` → feeds 🧪 (14 issues on 03 Dec 2026).
2. `state`: `unstarted` → feeds 🛠️ and ✍️ (34 issues on 03 Dec 2026).
3. `completedAt`: the cutoff as ISO-8601 → feeds 🚢 (the filter means "completed after" and excludes anything not completed).

Each is a strict subset of the census: every id returned must appear in the census with the same `statusType`. If one doesn't, the filters have drifted — stop and say so.

For closures since the cutoff (🧹), take the census ids with `statusType` canceled or duplicate and `canceledAt` ≥ cutoff, then `get_issue` with `includeRelations: true` for each (there are few) so the cleanup bullet can name the canonical ticket (`duplicateOf`); if that fails, report the closure without a reason.

### Sanity

On 03 Dec 2026 the full census was 478 and N (after the 30-day window) was 295. The full census only grows — shipped and closed items stay in the view — while N breathes with the window (it will dip when the bulk clean-up of 19 Nov 2026 ages out; open items alone were 156). **A full census below 300, or an N below 150, means the pull was team-scoped or dropped a page** (a single-team pull looks like ~116 or ~175 before the window); stop and say so rather than report on a partial set. A census far above the previous post's is not an error — a squad may have bulk-labelled issues — but mention it in the run report.

---

## Step 2 — Group by lifecycle

Squads name their states differently, so bucket by `statusType` first and by name only where one type splits:

| Group | Maps from |
|---|---|
| 🚢 Shipped | `statusType` completed (Released, Done / Shipped) **and** `completedAt` within the 30-day window — older shipments were dropped in Step 1b |
| 🧪 Built — in QA / review | `statusType` started (In Progress, PR in Review, Merged, In QA / Design Review) |
| 🛠️ Committed for dev | `statusType` unstarted **and** state named Ready for Dev / To Do Now |
| ✍️ Being scoped next | `statusType` unstarted **and** state named In Refinement / In Design |
| 📋 Backlog / triage | `statusType` backlog or triage |
| 🧹 Closed | `statusType` canceled or duplicate (Cancelled, Won't Fix / Can't repro, Duplicate) **and** `canceledAt` within the 30-day window — older closures were dropped in Step 1b |

Any other `unstarted` state a squad uses (e.g. a plain Todo) counts as 🛠️ Committed for dev, so the 📊 counts always reconcile to N.

Count every bucket per squad as well as in total — the 📊 and 📋 lines in Step 4 need both.

---

## Step 3 — Identify what moved

The update is about **change**, not a full dump. Surface:
- Issues whose **status changed** since the cutoff (entered QA/review, became committed, got closed) and their current status.
- Grooming you can see in the data: duplicates merged or closed, cancellations, items promoted to dev. If the user has context on recent changes, weave it in.

Evidence rule: only `status`, `completedAt` and `canceledAt` count as movement. `updatedAt` alone is **not** evidence — bulk label or project edits touch it — so never infer a re-spec or a promotion from `updatedAt`.

### 🚢 Shipped is newly-shipped-only (do NOT re-list past shipments)

The `🚢 Shipped` **bullet list** contains **only tickets that reached a completed state _since the previous update_** — never the full set of shipped items (that set only grows and re-announces things the channel already saw).

Compute it from each issue's **`completedAt`**, not from the text of the last Slack post:
1. The cutoff is the one found in Step 1a.
2. `🚢 Shipped` bullets = issues in a completed state whose **`completedAt` ≥ cutoff** (timestamps are UTC) — the third pull in Step 1c, cross-checked against the census.
3. If none, keep the section and write `Nothing new shipped since <DD Mon>.` under the header.

This is the one section that is a **delta**, not a census. Everything else (QA/review, committed, scoping, backlog, cleanup) reflects current state.

---

## Step 4 — Draft the Slack message

Slack mrkdwn (single `*` for bold). Keep it short. Translate eng statuses to plain English ("Merged" / "PR in Review" → "built, in QA"; "Ready for Dev" → "committed for dev"; "In Refinement" → "being scoped"). Write outcomes the way Prime's operations team would describe them, not as ticket titles.

```
*🏷️ Prime go-live backlog — where things stand (DD Mon)*

Quick status on Prime's go-live feedback — *N tracked across squads* (shipped or closed more than 30 days ago not counted). What's moved:

🚢 *Shipped — new since last update (DD Mon)*
• [TICKET-ID] Plain-English outcome — Squad
_(only tickets that newly reached a completed state since the previous update — see Step 3; if none, write "Nothing new shipped since DD Mon.")_

🧪 *Built — in QA / review (shipping soon)*
• [TICKET-ID] ... — Squad

🛠️ *Committed for dev (next up)*
• [TICKET-ID] ... — Squad

✍️ *Being scoped next*
• [TICKET-ID] ... — Squad

🧹 *Backlog cleanup*
• [TICKET-ID] ... — Squad

📊 *Of N:* a shipped in the last 30 days · b in QA/review · c committed · d scoping · e backlog/triage · f closed in the last 30 days _(duplicates of other tickets or cancelled/won't do)_
📋 *Backlog / triage by squad:* Squad e1 · Squad e2 · Squad e3 · …
_Counts leave out issues shipped or cancelled more than 30 days ago; the board below still lists them._

Board: https://linear.app/cubbystorage/view/prime-backlog-7e9e48ebdec5
```

**Format rules**
- Every bullet **starts with `[TICKET-ID]`**, then a plain-English description, then `— Squad`. Squad names: Core FMS, Comms, Storefront, Onboarding, RevMan, Reporting, Product (the parent team — `ENG-` tickets), AI, Design System.
- 🧪 bullets carry the real sub-status in parentheses before the squad: `(built, in QA)` for Merged / PR in Review / In QA, `(in development)` for In Progress — never call an In Progress item built.
- Keep it short: 🧪 lists **at most 8 bullets**, 🛠️ and ✍️ **at most 6 each** — items that entered the group since the cutoff first, then by priority — and close a truncated section with `_+N more in Linear_`. 🚢 lists the full delta (it is a handful per week).
- One ticket per bullet — no `·`-joined multi-item lines.
- The 📊 snapshot counts must sum to the total N. The `a shipped` count is every issue that reached a completed state **in the last 30 days**, and `f closed` every issue cancelled or marked duplicate in the same window (Step 1b), so `a` is normally **larger** than the number of bullets in `🚢 Shipped` (delta since the previous post only, per Step 3). That difference is expected; keep the 30-day counts so the row still sums to N.
- The 📋 line breaks the `e backlog/triage` count down by squad, descending, omitting squads at 0 — this is where the Core FMS share stands out. Its numbers must sum to `e`.
- Keep the italic note under 📋 saying the counts leave out issues shipped or cancelled more than 30 days ago — readers compare week to week and must know that old items roll off rather than get done.
- **First post under this scope** (the first one after 03 Dec 2026): add one sentence under the header saying the update now covers the whole Prime Backlog board across all squads, with shipped or cancelled items older than 30 days left out, so the numbers are not comparable with earlier posts.
- Always gloss the "closed" count in plain English.
- Lead with what *moved*; don't list every backlog/triage item — the 📊 and 📋 lines are the summary.
- In the cleanup section, only claim reasons for closures you can verify (e.g. a duplicate's canonical ticket); otherwise report counts.
- Never @-mention people or groups.

---

## Step 5 — Send

The channel is `#c_prime-storage` (ID `C08RLE6HBQS`).

Posting pattern (two messages):
1. Parent message to the channel: just the short bold title — `Prime backlog — status update (DD Mon)`.
2. The full update from Step 4 as the **first thread reply** on that parent (`thread_ts` = parent's ts).

**Interactive runs** (Hristo invoked the skill in a conversation): present the draft for review first and do not post without an explicit go-ahead.

**Scheduled/unattended runs** (weekly routine): publish automatically — no review step. Before posting, check the channel's recent messages; if a `Prime backlog — status update` parent was already posted within the last 6 days, exit without posting (double-run guard). After posting, report the parent message link and the snapshot line.
