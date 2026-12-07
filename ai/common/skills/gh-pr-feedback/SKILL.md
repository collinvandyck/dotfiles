---
name: gh-pr-feedback
description: Use when asked to look at, review, consider, or address the feedback on one of my own GitHub PRs — review comments from people or bots, nits, "another round landed", "what's worth fixing". Collects every comment, triages it, fixes what I pick one commit at a time, and after I say push, pushes and replies to and resolves each thread. Not for reviewing someone else's PR.
argument-hint: "[PR number or URL]"
allowed-tools: Bash(~/.claude/skills/gh-pr-feedback/scripts/fetch-feedback.sh:*), Bash(gh pr view:*), Bash(gh pr diff:*), Bash(git worktree list:*), Bash(git status:*), Bash(git log:*), Bash(git fetch:*)
---

# Address the feedback on my PR

The loop has two gates. I pick which items to fix after the triage, and I say "push" before anything reaches GitHub. Everything between the gates runs without asking.

```
gather -> triage -> [I pick] -> fix + commit each -> [I say push] -> push, update desc, reply, resolve -> next round
```

The input is a PR number or URL. With neither, use the PR for the current branch.

## 1. Locate the worktree

1. `gh pr view <PR> --json headRefName,url,author` to get the branch. If I'm not the PR author, stop and say so. This skill is for my PRs.
2. Find the repo's main clone and run `git worktree list` there. Use the worktree that has the branch checked out. If none does, create one with the `git-worktrees` skill, checking out the existing branch.
3. `git fetch` and compare with the remote branch.
   - Uncommitted changes: stop and report. Don't touch them.
   - Behind: `git pull --ff-only` and say how many commits came in.
   - Diverged: stop and report.

## 2. Gather

```sh
~/.claude/skills/gh-pr-feedback/scripts/fetch-feedback.sh <PR> > <scratchpad>/pr-<N>-feedback.json
```

The script returns one JSON document with:

- `reviewThreads`: unresolved inline threads (`--all` includes resolved ones). Each has `threadId` and `replyTo`, which `reply-resolve.sh` needs, plus `isOutdated`, `lastAuthor`, and every comment in the thread.
- `prComments`: PR-level comments. Bots often post their whole review here instead of inline, so read these as carefully as the threads.
- `reviewBodies`: the summary text of submitted reviews.
- `fetchedAt`: keep it for the next round.

Skip bookkeeping that isn't feedback: reviewer-assignment notices, issue-tracker linkbacks, CI or coverage summaries, and bot state markers (often an HTML comment such as `<!-- ... -->` at the top). Don't skip a bot's review itself. Also skip my own comments, except a reply of mine that leaves a question open.

An unresolved thread whose `lastAuthor` is me is usually waiting on the reviewer. List it separately as "waiting on reviewer" instead of triaging it again.

## 3. Triage

Before deciding on a comment, read the code it refers to at the PR head. For an outdated thread, check whether the current code still has the problem.

Then post the triage and stop:

- Start with one line, such as "Five of the nine comments are worth fixing. One is a real bug."
- Number every item. Keep the numbers for the whole round, because I'll answer with them ("yes, including 5", "skip 1 and 8").
- For each item give:
  - who left it and whether it's a bot,
  - where it points, as a link to the comment,
  - what it says, in a sentence,
  - a verdict: **bug**, **fix** (cheap and worth doing), **nit**, **skip**, or **disagree**,
  - why, and the change you'd make.
- Put bugs first and skips last.
- **Disagree** covers a reviewer who misread the code, has a comparison backwards, or asks for a change that would make things worse. Flag it and explain it. Never reply to it or resolve it yourself. I'll handle that back and forth by hand.
- If a review bot says how many automated reviews it has left on the PR, include that.

Don't edit anything until I answer. If my answer adds a step, such as "merge main in first", do that step before the fixes.

## 4. Fix

For each item I picked, in the order I gave or in triage order:

1. Make the change. Change only what the comment asks for.
2. A **bug** gets a regression test. Before committing, confirm that the test fails without the fix and passes with it.
3. Run the package's tests, the linter, and the formatter on the changed files.
4. Commit with the `git-create-commit` skill. Use one commit per item unless I say to squash, so that each reply can link its own commit.
5. Report it in one line ("#3 is committed as `abc1234`") and move on to the next item.

Never rebase, amend a pushed commit, or force-push a branch that has review comments, because that breaks the links in the review. If the base branch needs to come in, merge it.

When all the items are done, list the commits and say they aren't pushed. Mention anything that couldn't be verified locally.

## 5. Push and close the threads (after I say "push")

"Push" covers this whole step. Don't ask again for each reply.

1. `git push`. No force.
2. If the changes make the PR description wrong or incomplete, fix only the affected sentences. Save the body to a scratchpad file, edit it, and run `gh pr edit <PR> --body-file <file>`. Tell me what changed.
3. Reply to each inline thread I picked and resolve it:

   ```sh
   ~/.claude/skills/gh-pr-feedback/scripts/reply-resolve.sh <owner/repo> <PR> <replyTo> <threadId> '<body>'
   ```

   For a fix, the body links the commit and adds one short clause:

   ```
   Fixed in [`abc1234`](https://github.com/<owner>/<repo>/commit/<full sha>). Gated the OpenSearch pass on server startup.
   ```

   For a skip I approved, the body is a one-line reason, and the thread is resolved too.

4. Feedback in a PR-level comment or a review body can't be resolved. Post one `gh pr comment` that replies to all of it: link the comment, then give one line per finding in the same format as above.
5. Leave **disagree** items alone.
6. Report the new head SHA, how many threads were replied to and resolved, and whether CI has started on the new head. Offer to watch CI with `gh-watch-prs`.

Write every reply in my voice, following the writing guidance in my CLAUDE.md. Keep it short and don't repeat what the reviewer said.

## 6. Next round

When I say "another round", "another one landed", or similar, rerun the gather step with `--since <fetchedAt from the last round>`. Unresolved threads are always included. Triage only what's new or still open, and number from 1 again. If nothing is new, say so, and mention any checks that are still pending.
