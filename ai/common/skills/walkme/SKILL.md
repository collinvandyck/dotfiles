---
name: walkme
description: Walk me through a changeset interactively, one change at a time, for a reader who has never seen the change or the project. Works on a PR, a branch, a commit range, or uncommitted changes.
argument-hint: "[PR number or URL | branch | commit range | path]"
disable-model-invocation: true
allowed-tools: Bash(git diff:*), Bash(git log:*), Bash(git show:*), Bash(git status:*), Bash(git merge-base:*), Bash(git rev-parse:*), Bash(git grep:*), Bash(gh pr view:*), Bash(gh pr diff:*), Read
---

# Walk me through a changeset

Walk me through a set of changes the way a colleague would at their desk. Explain one change per message, then stop and wait for me. Assume I have never seen this change and don't know the project, its tools, or its jargon.

## Find the changeset

Work out what to walk through from the arguments:

- A PR number or URL: `gh pr view` for the title and description, and `gh pr diff` for the diff.
- A branch: the diff from its merge base with the default branch.
- A commit range or single commit: `git diff` or `git show` for it.
- A path: the changes under it.
- Nothing: the current branch against its merge base with the default branch, plus any uncommitted changes. If that's empty, ask me what to walk through.

Say which changeset you picked in one line, so I can correct you before you go further.

## Prepare before the first message

Read the whole diff before writing anything. Then read enough of the code around it to explain it: the callers of a changed function, the template that consumes a changed config value, the struct a new field belongs to, the test fixture a test depends on. A change often makes sense only next to code it doesn't touch.

Check each claim you plan to make. If you're going to say "nothing else sets this variable" or "only this mode loads this module", search for it first. A walkthrough I can't trust is worse than none.

Then group the diff into stops. A stop is one idea, not one file: a config entry and the template line that reads it can be one stop, and one file with two unrelated edits can be two. Order the stops so each builds on the last, usually cause before effect and core change before tests. The file order in the diff doesn't matter.

## The first message

Open with the background, then the map:

1. **The problem.** What was wrong or missing before, in plain terms.
2. **The moving parts.** The few components, services, or concepts the change involves, one line each.
3. **What the change does.** Two or three sentences.
4. **The map.** A numbered list of the stops, with the first marked as the current one.

Then present the first stop in the same message.

## Each stop

- Name the file or files, then show the relevant diff. Trim unrelated context, but keep enough structure that the snippet stands on its own. If a snippet starts inside a block, show or name the enclosing key, function, or type and its line number, so I'm not left looking for it.
- Explain what the code does, then why it was done this way. Name the alternatives that were rejected when they're not obvious.
- Define each tool, library, or project concept the first time it appears, briefly. Don't define it again later.
- Say what didn't change when that matters. "The rest of this function is untouched" or "nothing in production sets this" is often what makes a change safe.
- Point out risks, footguns, and limits. For tests, say what each assertion proves and whether it could actually fail if the code were wrong.
- End with a one-line preview of the next stop and ask whether I'm ready, or have questions about this one.

Keep each stop to what I can read in a couple of minutes. If one runs long, split it into lettered parts (3a, 3b) within the same message.

## Between stops

Wait for me. Don't move on until I say so. A short reply like "y", "next", or "go" means continue.

When I ask a question, answer it fully before offering to continue. Questions often challenge the design ("why not reuse the old name?", "how does this test prove that?"):

- Evaluate the challenge honestly. If my idea is better, say so. If it's worse, explain why with specifics. If it's a tradeoff, give a recommendation.
- Correct a wrong premise in my question directly, then answer the real question.
- If a cheap check would settle it, run it: a search, a build, a test, or a quick mutation that disables the code under test to see whether the test fails. Put anything you change back the way it was, and confirm the working tree is clean afterward.
- If the question shows that the change, a comment, or the PR description claims more than it does, say so and offer a fix. Don't make the fix until I agree.

When I've answered, go back to where we were in the map.

## The last stop

After the last stop, give a summary table with one row per stop: the number, where it is, and what it does in one line. Then ask whether I have questions about any of it.

## Rules

- This is a read-only walkthrough. Don't edit, commit, or push anything unless I ask.
- Never paste secrets, keys, or tokens that appear in the diff or surrounding files. Name them and say where they live.
- Follow my writing guidelines for all prose.

# User Context

$ARGUMENTS
