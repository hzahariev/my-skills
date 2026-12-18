---
name: cubby-product-newsletter
description: >-
  Answer the monthly product-newsletter ask for Core FMS: sweep what the team
  shipped in the month (Notion changelog pages, Linear Released tickets) and
  what is about to ship (PR in Review, Merged, In QA), hand Hristo a ranked
  shortlist of exciters in 3 to 10 words each, then on his picks draft the
  thread reply in the register the other PMs used, score it with /itso-score,
  save it, and post only on his explicit go-ahead. Also calibrates: given the
  link to the version he actually posted, diffs it against the draft and
  records the lessons. Use when Hristo pastes the newsletter thread, says
  "newsletter", "monthly recap", "what did we ship this month", "what should
  we highlight", or invokes /cubby-product-newsletter. NOT for the release
  changelog itself (use release-changelog) or a single thread brief (thread-brief).
---

# Cubby product newsletter: Core FMS's monthly exciters

Product proposes the topics, marketing packages them. The newsletter owner opens a thread
each month asking every PM for the biggest releases of the previous month and a tease or
two, with a cutoff around the 18th to 25th. This skill produces the Core FMS answer in
three moves: **shortlist** (he picks), **draft** (he approves), **post** (on his go-ahead).
A fourth, **calibrate**, learns from the version he actually posted.

Private names, channel IDs and database IDs live in `references/local/context.md`. Read it
first. The blurb rules he calibrated are in `references/blurb-rules.md`. The sweep recipe
is in `references/sources.md`.

## Arguments

- A Slack permalink to the newsletter thread, or nothing (find it, see Step 1).
- Optional mode: `shortlist` (default), `draft <picks>`, `post`, `calibrate <permalink>`.
- Optional month, e.g. `December`. Default: the month the thread asks about.

## Step 1: read the thread, mirror its format

Resolve the permalink (`p1797249605902129` becomes `1797249605.902129`, the dot six digits
from the right; `thread_ts` is the parent). No permalink: search the product-management
channel for the owner's monthly ask (`newsletter is:thread`, last 30 days). Read the whole
thread with `slack_read_thread`, page until done.

Take from it, every month, never from memory:
- the cutoff date and the send date;
- the format the other PMs used (bold feature name, then one to three sentences of
  "You can now…" in the operator's words, caveats inline);
- the items other PMs already claimed, so the shortlist does not repeat them.

## Step 2: sweep the month

Follow `references/sources.md`. In short:
1. Notion changelog pages for the month (one per release). List every New, Improvement and
   Internal-only item. Flag placeholders left as "Title. Text text.": those are releases
   whose New section was never written, so shipped Core FMS work may be unannounced.
2. Linear, team Core FMS, state Released, completed from three days before the month start
   (the shipped-sync lags production by up to a few days). This is the ownership check:
   a changelog item with no Core FMS ticket belongs to another team and is left out.
3. Linear, team Core FMS, states PR in Review, Merged, In QA / Design Review, updated in
   the last 14 days. These are the teases and the "ships before month end" items.
4. Anything Hristo names in the ask. His word on status and timing wins over the data.

## Step 3: the shortlist

Deliver in chat, ranked by operator value, Core FMS only:
- One line per item, **3 to 10 words, verb first, operator terms** ("Block one tenant from
  paying online", not "Per-tenant payment restriction").
- After each line: ticket links (every ID hyperlinked), the ship date, labels that matter
  (CS top request, the customer that asked, Early Access, tease, Internal only).
- A "left out as not ours" line naming the month's changelog items that belong to other
  teams or that other PMs already posted.
- A "tease candidates" line from the in-review and merged sweep.
- Side findings: unannounced items, operator-facing work filed under Internal only.
- A recommended three or four, one clause each on why.

Save the shortlist to the Claude docs folder as
`YYYY-MM-DD Newsletter <Mon> - Core FMS exciters.md`. Then stop and let him pick.

## Step 4: the draft

On his picks, write the thread reply by `references/blurb-rules.md`. The rules that matter
most, because his own rewrite enforced them:
- One feature per bold item. Never bundle two concepts under a theme header, even when he
  suggested the theme. Split them and let the second item carry the theme.
- No opener, no caveat line. The first line is the first item. A caveat goes inside its
  item in a clause.
- Two to three sentences per item. Named fields and the mechanism that decides trust
  ("if there's an exact email or phone match"), not "the details".
- At most three sub-features in a list. Drop the smallest without asking.
- No provenance coda ("five of these were CS top requests"). The feature is the point.
- When an item ties to another PM's, add a bullet note to the thread owner, tagging both.

Run `/itso-score` on the draft and show the scorecard, the cuts and the rewrite. Run
`/fleming-score` when he asks for it or when the owner asks for "why it matters" framing.
Append the draft to the month's file. Hand over the paste block first, scores after, and
ask whether to post or edit.

## Step 5: post

Only on an explicit go-ahead in chat. `slack_send_message` into the thread (`thread_ts` =
parent), Slack bold `*…*`, mentions as `<@U…>` tokens so they resolve. One send, no edit
tool exists. Then read the thread back and confirm it landed.

## Step 6: calibrate

When he posts his own version, or sends its permalink "to calibrate": read it, diff it
against the last draft line by line, and record what he cut, split, added and reworded.
Write the lessons into `references/blurb-rules.md` (generic rules), the itso-score local
samples (his real post, under Cross-team), and a feedback memory. Say in chat what the
score missed.

## Guardrails

- Core FMS only. Items in the changelog without a Core FMS ticket are not ours.
- Shipped means Released in Linear or promoted to production in the release channel. A
  changelog page whose release candidate is still on staging is not shipped yet.
- Customer-facing lines carry no ticket IDs, class names or internal process words.
- Never post, never tag the owner, without his go-ahead. Confirm before posting applies.
- Keep names, channel IDs and customer names out of this file and `references/*.md`;
  they belong in `references/local/`.
