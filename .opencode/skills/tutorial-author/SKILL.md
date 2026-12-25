---
name: tutorial-author
description: Use when adding a Sentinel Aura video tutorial to aura-tutorials, extending or fixing a tutorial script of tutorials/ or a flow of flows/, or when a new feature of Aura needs a video. Guides the choice between a new and an extended script, writing it from Aura's screen documents and end-to-end tests, rendering it, reviewing its frames, and updating catalog/tasks.json and tutorials.lock.json.
---

# Tutorial Author

Write or change a tutorial so that it fits the others: the same format,
style, users, and Tickets. `docs/authoring.md` owns the format and the style;
read it first, completely.

## 1. Understand the request

- Name the task that the video shows, as a user of Aura would say it.
- Find it in `catalog/tasks.json`. If it is missing, propose to add it, with
  its profile and the section of Aura's documents that describes it
  (`aura/docs/screen-map.md`, Users and Frequent Tasks, or the screen
  document), and wait for the user's agreement.
- If the task's status is `not-in-aura`, stop: Aura cannot show it yet. If it
  is `partial`, show only what its notes say is there.

## 2. New or extended

Run `scripts/tutorials.sh coverage` and `scripts/tutorials.sh list`, and read
the scripts that cover the task or its neighbors. Then propose one of:

- **Extend** a script when the new steps continue its workflow, such as a new
  action on a screen that it already walks through; add steps or a chapter.
- **New** script when the steps are another task or another workflow.
- **Flow**: when steps repeat across scripts, such as signing in or opening a
  Ticket, move them to `flows/` and include them.

Length is no limit: a workflow may take several minutes in chapters. Give the
user the choice and its reason before writing; a renamed script breaks the
published link of its video, so never rename one without the user's consent.

## 3. Write the script

- Read the screen document of every screen that the steps visit
  (`aura/docs/screens/<screen>.md`): its content, its actions, and its words.
  Captions and narrations use the words of the UI, but name the systems
  behind Sentinel only as the Style allows: SMELT never, IBS only where the
  step shows what is its own (`docs/authoring.md`, Style, Systems behind
  Sentinel).
- Take the locators and the waits from Aura's end-to-end tests
  (`aura/test/e2e/<screen>.spec.ts` and `fixtures.ts`): they already find
  each element by role and name, and wait for what arrives late, such as the
  counts of the views (`expectViewCounts`) or the overview of a Ticket
  (`expectOverviewShown`).
- Use the profile's user of the catalog, and SNTL-12 unless the task needs
  another Ticket; the e2e tests' comments say which Tickets of the example
  dataset have what.
- A step that changes data needs `"changesData": true` on the script.
- Sign in through the `sign-in` flow: shown when signing in is part of the
  story, in `setup` otherwise. Open a Ticket from the list through the
  `open-ticket` flow, with the variable `ticket`.
- Every shown step has a caption, its title, which the video does not show,
  and a narration (`docs/authoring.md`, Style), which a voice reads: write it
  as it should sound (`docs/authoring.md`, Narration). The narration of a
  click starts with its action, "Select" or "Open", then names what it
  selects or opens: the click lands early in the sentence, and the
  validation fails on another start.

## 4. Render and look

1. `scripts/tutorials.sh validate`.
2. `scripts/tutorials.sh render --strict <id>`. It first makes the clip of
   each new or changed narration, which needs the user's key of the speech
   service (`docs/authoring.md`, Narration, The key): when it fails for lack
   of one, ask the user to put it in its file, and never read or write it
   yourself. When a capture fails, look at
   `out/<id>/capture/failure.png`, fix the locator or the wait, and render
   again. When the checks of the composition report a finding, fix the step
   that it names, with a `zoom`, another `target`, or a shorter
   caption (`docs/authoring.md`, Review), and render again: CI fails on them.
   It also fails on an error of `hyperframes check`, which it runs last
   (`docs/authoring.md`, Check of HyperFrames).
3. Look at the screenshots of `out/<id>/capture/`: each shows its step's
   state, nothing still loading, no pointer hovering over the UI.
4. `scripts/tutorials.sh frames <id>`, then look at the contact sheets of
   `out/<id>/frames/`, one per chapter, and at the frames that they leave in
   doubt: the camera frames the target, the ring surrounds it, nothing
   overlaps. `frames.md` lists them with the times of the steps.
5. Read the warnings of HyperFrames in `out/report/hyperframes.md`, which do
   not fail the render; `out/<id>/hyperframes.json` holds each in full. These
   are expected: `timeline_track_too_dense` and `text_below_floor`;
   `dead_stretch` on a step that shows a screen while the voice reads a long
   sentence; and `line_unread` on a subtitle of about twelve words or more of
   the intro card or of the outro, which shows a little less than HyperFrames
   asks for, and on a keycap, which shows for over a second. Look at any
   other in the frames, and tell the user.
6. Read the subtitles, `out/<id>/<id>.vtt`: each narration at the time of
   its step.

## 5. Review

Run the reviewers that `AGENTS.md` (Reviewers) requires, from your own
session: for a new tutorial `@accuracy-reviewer`, `@consistency-reviewer`, and
`@visual-reviewer`; for a changed script or flow the first two, and
`@visual-reviewer` when its frames change. Give each the ids of the
tutorials, the changed files, and the issue, if any. Verify each finding
against its authority, fix the confirmed ones, render again, and resume the
same reviewer for the follow-up.

## 6. Finish

- Update `catalog/tasks.json` if a task's status changed.
- Show the user the frames, the duration, the coverage, and the verdicts of
  the reviewers with the findings that you discarded, and take their
  feedback.
- Commit the script, its flows, the catalog, `narration/`, and
  `tutorials.lock.json` together, for example `feat(tutorials): add search-for-a-cve`. Do not push
  without the user's consent.
