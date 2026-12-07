---
name: local-pr-review
description: Perform a local review of a PR
allowed-tools: Bash, Read, Write, WebFetch, Skill(writing-mermaid-diagrams), mcp__claude-artifacts__guide, mcp__claude-artifacts__describe_capabilities, mcp__claude-artifacts__list_artifacts, mcp__claude-artifacts__read_artifact, mcp__claude-artifacts__get_artifact, mcp__claude-artifacts__publish_files, mcp__claude-artifacts__read_declaration, mcp__claude-artifacts__declare_capabilities
disable-model-invocation: true
argument-hint: "<PR number or url>"
---

# Overview

Review the supplied PR locally and publish the result as an interactive Artifact. The page has two parts: a code walkthrough that explains what the PR does, and a review that lists findings Collin can triage, discuss, and turn into PR comments. The page replaces the old Notion row, so it also tracks his review status.

If you need additional information from the user, ask before you start.

# Branch

Exploring the code locally is fine, but do it against the merge base of that branch. The current branch in this repo may have code that's not relevant to the PR. If you need to check out the code, check it out in a temporary directory. Avoid making local changes.

# Walkthrough

Every review starts with a code walkthrough, placed before the findings. Open it with one line saying it's a tour of what the code does and what the PR changed, for someone picking up the review cold, and that the findings aren't repeated.

The walkthrough explains the mechanism, not the verdict. Build it from the code you read at the PR head, not from the PR description. Scale it to the PR: a one-file fix gets a few paragraphs, a cross-layer change gets the full treatment. Cover, in roughly this order:

- **The problem.** What the system couldn't do, or did wrong, before this PR, in terms a reader outside the team can follow. An analogy helps here.
- **Where the code sits.** A mermaid flowchart of the call path from real callers down to the code the PR touches, followed by a short paragraph on the layers and which ones the PR changes.
- **One section per change** ("Change N: what it does"). Show the before and after with real code from the PR, then explain why the new shape is correct. Point out load-bearing details: struct tags, zero values, ordering, fallbacks.
- **Behavior tables** where inputs map to outcomes (flag combinations, fallback rules, case analysis). Name who actually sends each input when you can.
- **Scope and invariants.** Why the change applies where it does and not elsewhere, and any invariant that bounds what the code can be handed.
- **Compatibility**, when relevant: replay/determinism, wire formats, existing state (Terraform, schemas), mixed-version rollout. Keep it to the mechanism, since the findings give the verdict.
- **Test coverage map.** A table of test files and what each pins, then a sentence on what no test exercises.

Don't restate findings in the walkthrough. When the walkthrough touches something a finding covers, link to that finding's card instead of repeating it.

# Review

- First read the PR description and any existing comments.
- Then read the changes.
- Focus on correctness and code style, in that order.
- For each potential issue:
    - Make sure it's a real issue. Think hard if you need to.
    - Don't report correctness issues that are actually safe.
    - Use analogies and diagrams when they help. Diagrams are mermaid, never ASCII art. Read the `writing-mermaid-diagrams` skill before the first diagram line.
    - Show the relevant code so the reader doesn't have to open the file.
    - Keep explanations conversational. For complex concepts, use more than one analogy.

Give every finding these fields, since the page renders and filters on them:

| Field | Values |
|---|---|
| ID | `F1`, `F2`, ... in the order they appear. Keep an ID stable across re-reviews of the same PR, because triage state is keyed on it. |
| Severity | `bug` (wrong behavior), `risk` (correct today but fragile, or a rollout or compatibility hazard), `style`, `nit`, `question` |
| Confidence | `verified` (you ran a build or test, or read the code at a pinned ref) or `unverified`, with what it rests on |
| Location | `path:line` at the PR head, linked to `https://github.com/<owner>/<repo>/blob/<head-sha>/<path>#L<line>` |
| Title | One line that states the defect, not the topic |
| Body | The explanation, code, diagrams, and a suggested fix as a `diff` block when there is one |
| Verified against | The ref, deployed version, or command you checked, per "Verifying claims" below |
| Draft comment | A PR comment in Collin's voice, ready to paste: short, specific, no preamble, suggests the fix |

# Verifying claims

You are empowered to check out throwaway git worktrees to verify a claim: build the package, run the affected tests, read the real code at a specific ref. You **must** delete any worktree you create when you're done (`git worktree remove --force`, and delete the temp branch).

When a finding depends on code in another repo or service, be careful where you read that code from:

- **Go module dependencies are a good signal, but only for what they actually pin.** A repo usually depends on another service's *API/contract* module (proto types, generated clients), not the service's *implementation*. The runtime behavior you care about (validation, business logic) often lives in an implementation module the PR's repo never imports, so no version string in the changeset tells you which behavior is live.
- **Don't trust `~/go/pkg/mod` for that implementation behavior.** The cached versions may be stale or come from an unrelated build. It's fast and looks authoritative, but it is neither for this purpose.
- **Read the service's code at latest `origin/main`** (fetch first), or, better, the version actually deployed to the target environment or cell. That is the source of truth for cross-service runtime behavior. The merge-base and go.mod discipline that governs the PR's own repo doesn't apply to an independently deployed service.

Before you report a cross-repo finding, state which source you verified against (a specific ref, deployed version, or a build or test you actually ran) rather than "the code says." If you can't pin it down, mark the finding `unverified` and say so.

# The Artifact

## Before writing

1. Call `guide` with `intent: "other"`, then read its `pages`, `design`, and `diagrams` topics, and follow what they say. The artifact rules in CLAUDE.md override its layout advice: full-width page, one column unless content belongs side by side, and never a grid or flex container on running text.
2. Call `describe_capabilities` with `types: true` for `db`, `user`, and `comments` before writing any `claude.use(...)` code.
3. Check for an earlier review of this PR. In this conversation, reuse the same file path and slug. Otherwise call `list_artifacts` with `query: "<repo>#<num> review"`. If it exists, `read_artifact` it, carry its finding IDs forward, and republish to its slug so the link and Collin's triage state survive.

## Page structure

1. **Header.** `<repo>#<num> review` as the title, then the PR's own title, the author's GitHub handle, a link to the PR, base branch, the head SHA you reviewed (short, linked to the commit), the diff stat, and "as of <today>".
2. **Verdict strip.** Your recommendation (approve, comment, or request changes) with a one-sentence reason, finding counts by severity, and Collin's review status control (see below).
3. **Section nav.** A sticky nav linking Summary, Walkthrough, its Change sections, Findings, and Changed files. Highlight the section in view. This replaces the old TOC and cross-links.
4. **Summary.** Three to five sentences: what the PR does, whether it's correct, and the findings that matter most, each linked to its card.
5. **Since last review**, only on a re-review: each earlier finding marked fixed, still present, or withdrawn, plus the new ones. Link each to its card.
6. **Walkthrough**, as described above.
7. **Findings**, as cards, ordered by severity, then by position in the diff.
8. **Changed files.** Every file in the diff with its +/- counts, linked to GitHub at the head SHA and to the Change section or findings that cover it.

## Interactivity

Add interaction where it helps Collin understand the change or act on the review. Don't add widgets for decoration. The content must read correctly before scripts run and when every capability resolves `null`: `<details>` for disclosure, real tables, and code rendered in the HTML.

Findings:

- Each card shows ID, severity, confidence, title, and location while collapsed. The body expands with `<details>`. `bug` and `risk` cards start open.
- Filter chips by severity and by triage status, with counts. Filters don't hide the walkthrough.
- A triage control on each card: `open`, `will comment`, `dismissed`, `resolved`. A private note field under it.
- The draft comment in a box with a Copy button. Copy with `navigator.clipboard.writeText` and fall back to selecting the text when that throws. Put `path:line` above it so Collin knows where to paste.
- A "Discuss" button that opens the artifact's comment composer anchored to the card (`comments` with `composer_only`), so Collin can send a finding to Claude from the page.

Walkthrough:

- Before and after side by side for each change, stacking at phone width. When a snippet runs past about 30 lines, use Before / After / Diff tabs instead.
- When a behavior table has three or more inputs, or more than about eight rows, add a small picker (one control per input) that highlights the matching row and states the outcome. Keep the full table below it.
- Clicking a row in the test coverage map scrolls to the Change section it covers.

Review status and triage state:

- Review status (`not started`, `in progress`, `commented`, `approved`, `changes requested`) replaces the Notion `Status` field. Collin owns it and the triage state. Never set either yourself, and start every new page at `not started` with every finding `open`.
- Store both per viewer with `db` under `data/users/<id>/` (one doc for this review, with the status and a map of finding ID to triage state and note), where `<id>` comes from `user.id()`. When `db` resolves `null`, fall back to `localStorage` in try/catch. When both fail, the controls still work for the page load.
- Declare `{db: {}, user: {}, comments: {composer_only: true}}` with `declare_capabilities` (see Publish).

## Code and diagrams

- Use highlight.js from cdnjs, pinned to an exact version, with the `go`, `diff`, `yaml`, `json`, `bash`, `sql`, and `protobuf` languages loaded. Every snippet has a language.
- HTML-escape every snippet. Go generics, channel arrows, and comparisons break the page otherwise.
- Render diagrams as `<pre class="mermaid">`, with `&`, `<`, and `>` in the mermaid source written as `&amp;`, `&lt;`, and `&gt;`. Mermaid renders natively, so don't load a library.
- Use inline `code` for identifiers (methods, types, flags, files). Use bold sparingly, as an inline label (**Before:**, **Why this is safe:**), never as scattered emphasis.

## Publish

1. Write the page to `<scratchpad>/pr-review-<repo>-<num>.html`.
2. Publish it with `publish_files`, serving the file as `index.html`, with the title `<repo>#<num> review` and `icon: "review"`. On a re-review, pass the existing slug and its live version as `base_version`, plus `shared_live` when its `read` value isn't `owner`.
3. Call `read_declaration`, then `declare_capabilities` with the declaration from Interactivity and the version it returns as `base_version`.
4. Don't open the page yourself. The client opens a new artifact in the browser on its own, and an extra `open` gives Collin a second tab.
5. In chat, reply with the link, your recommendation, and the finding counts by severity. Don't repeat the findings.

# User Context

$ARGUMENTS
