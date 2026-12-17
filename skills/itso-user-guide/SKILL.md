---
name: itso-user-guide
description: >-
  Turn Hristo's step list and screenshots (Cubby web app + a device such as a
  card reader) into an operator-facing, picture-led setup guide PDF in Cubby
  brand style: Letter pages, numbered steps with full screenshots, device
  screens in phone frames, "In Cubby" / "On the reader" chips, "You're all set"
  bands and a help box. Renders with headless Chrome, checks every page, and can
  embed or replace the PDF on a Notion page. Use when Hristo says "make a user
  guide", "setup guide", "step-by-step guide for operators", "how-to PDF from
  these screenshots", "early access guide", or invokes /itso-user-guide.
  NOT for internal product docs (product-doc-writer), concept docs
  (doc-writer) or decks (cubby-deck).
---

# Itso User Guide: picture-led operator guides

The output is a short PDF that an operator can follow with no help. Each step is one action and one picture. The first one was the card-reader setup guide (2026-12-16). Its layout and the rules below come from Hristo's review of that guide.

## Files in this skill

| File | What it is |
|---|---|
| `assets/template.html` | The full stylesheet plus one example of each component. Start every guide from it. |
| `assets/cubby-logo-full-color.png` | The logo for the page bar. Never change it. |
| `scripts/render.sh` | `render.sh guide.html out.pdf thumbs_dir`: makes the PDF and one PNG per page, and prints the page count. |
| `scripts/thumbs.swift` | Used by render.sh (PDFKit). No poppler or PIL on this Mac. |

For the full brand rules, load `/cubby-brand:cubby-brand` (read `design.md` and `voice.md`). This guide uses one colour family: Royal.

## Inputs

1. **The step list**: Hristo's own words, grouped by where each step happens (on the device / in Cubby).
2. **Screenshots**: pasted images are saved at `/private/tmp/claude-501/<project>/<session>/images/<n>.png|webp`. List that folder and match each file to a step. Sometimes a pasted image is not saved to disk. If a screenshot is missing, put a `.ph-slot` placeholder in its place and ask Hristo to paste it again. Never guess what the screenshot shows.

## Workflow

1. **Folder.** Create `~/Documents/Clude code desktop/YYYY-MM-DD <topic> source/` with `guide.html` (copied from the template), the logo and a `shots/` folder. The PDF goes in `~/Documents/Clude code desktop/YYYY-MM-DD Cubby <Feature> - <Guide name>.pdf`.
2. **Shots.** Convert each image to PNG and name it by its kind:
   - `f-<name>.png`: a full Cubby screenshot. **This is the default for every Cubby step.**
   - `c-<name>.png`: a crop. Use it only for a small dialog. Show it in a narrow frame (`style="width:3in"`).
   - `d<n>-<name>.png`: a device screen, shown in a phone frame.
   - Converting: `sips -s format png in.webp --out shots/f-x.png`. Cropping: `sips -s format png -c H W --cropOffset Y X in --out out`. **Gotcha:** `--cropOffset 0 0` is ignored and gives a centred crop. Use at least `1 1`.
3. **Privacy.** Crop out real people's names, emails and customer columns. That includes Hristo's own name in test data. Test facility and test reader names are fine.
4. **Write the pages** (structure below). About 3 step rows fit on a page. Phone rows take 3 or 4 phones.
5. **Render and check:** `~/.claude/skills/itso-user-guide/scripts/render.sh <guide.html> <out.pdf> <scratchpad>`. Then Read **every** page PNG. A `.page` is fixed at 11in with `overflow:hidden`, so content that does not fit is cut off with no error. Fix that by moving content to the next page. Look for:
   - Content cut off at the bottom of a page.
   - Pages that are mostly empty. Repack them.
   - A phone frame that cuts off key text. The frame keeps the top of the image (aspect 96/150). If the important text is at the bottom, crop empty space off the top of the source image.
   - Screenshots from different accounts or facilities. Mention any mismatch to Hristo.
6. **Deliver.** Send the PDF with SendUserFile, then make the changes Hristo asks for one round at a time. Send the PDF again after each round.
7. **Notion** (only when asked):
   - **Embed:** call `notion-create-file-upload`. Then `curl -X POST <upload_url> -H "authorization: <header>" -F "file=@<pdf>;type=application/pdf;filename=<name>.pdf"`. Then add `<pdf source="file-upload://<id>" />` with `update_content` within 1 hour.
   - **Replace:** fetch the page first to get the current `<pdf source="notion-file-block://…" />`. Upload the new file and swap that tag for the new `file-upload://` tag.

## Page structure

- **Page bar** on every page: the logo, plus a tag on the right. Page 1 says `Early access program · <Feature>`. The other pages say `<Guide type> · <Feature>`.
- **Page 1:**
  - Hero: eyebrow, then H1 with one Royal word (`Set up your <span>card reader</span>`), then a lead of 1–2 short sentences.
  - **Before you start** box with up to 4 bullets. Include who to ask when the feature is not turned on ("your Cubby CS representative").
  - The first section.
- **Section heading** (`.part`):
  - No numbers. Write "Pair the reader", not "3 · Pair the reader".
  - One Royal word, the same style as "Take your first *payment*".
  - Chips show where the steps **on that page** happen: `In Cubby` (light) and/or `On the reader` (solid). When a section continues on the next page, repeat the heading there with only the chips that apply to that page.
- **Step row** (`.step`):
  - Left: number badge, a bold title, and short paragraphs. UI labels go in `<em>`, which shows as bold black, never italic.
  - Right: the screenshot in a `.shot` frame (Royal -3, 10px radius).
- **Several device screens in one step:** put them side by side in a `.vis.row` of `.ph.mini` phones, up to 3. Example: Pair Reader → Success → Ready all in the "Type it on the reader" step.
- **Device-only sections:** use `.phones.c4` or `.phones.c3`, with the caption and number under each phone.
- **Milestone band** (`.done`) after setup is finished: "You're all set." plus one line.
- **Final page:** "That's it." band, then **If something doesn't work** (`.help`, symptom → what to do, 2–4 rows).

## Copy rules

- Keep Hristo's step wording and facts. Make each step one action, in simple words (ASD-STE style), present tense.
- Use UI labels exactly as they appear on screen: *+ Add reader*, *Manual methods*, *Pair reader*.
- No "e.g." sample values in a step. Example: "a name your staff will recognize", not "e.g. Draper POS 1".
- Say what the user sees next ("shows **Success**, then **Ready** with the facility and reader name"), so they know the step worked.
- No fees, prices or internal ticket IDs in an operator guide.
- Number the steps in one sequence across the whole guide. Steps can point back to each other ("the 3-word code from step 4").

## Guardrails

- Deliverables go in `~/Documents/Clude code desktop/`. Temporary renders go in the scratchpad.
- Do not post to Slack, Linear or email without Hristo's explicit go-ahead. A Notion page edit happens only when he names the page.
- If a screenshot is missing or unclear, ask. Do not invent UI text.
