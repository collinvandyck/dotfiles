#!/usr/bin/env bash
# Reply to a review thread and resolve it.
#
# Usage: reply-resolve.sh OWNER/REPO PR REPLY_TO THREAD_ID BODY
#   REPLY_TO   the thread's first comment databaseId (replyTo in fetch-feedback.sh output).
#   THREAD_ID  the thread's node id (threadId). Pass - to reply without resolving.
set -euo pipefail

if [ $# -ne 5 ]; then
  sed -n '2,7p' "$0" >&2
  exit 2
fi
repo=$1 pr=$2 reply_to=$3 thread=$4 body=$5

gh api "repos/$repo/pulls/$pr/comments/$reply_to/replies" -f body="$body" --jq .html_url
if [ "$thread" != "-" ]; then
  gh api graphql -f id="$thread" \
    -f query='mutation($id: ID!) { resolveReviewThread(input: {threadId: $id}) { thread { isResolved } } }' \
    --jq '"resolved: \(.data.resolveReviewThread.thread.isResolved)"'
fi
