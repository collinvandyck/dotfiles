#!/usr/bin/env bash
# Collect every kind of feedback on a PR as one JSON document: inline review threads, PR-level
# (issue) comments, and review bodies.
#
# Usage: fetch-feedback.sh [--all] [--since ISO8601] [PR]
#   PR        number or URL. Defaults to the PR for the current branch.
#   --all     include resolved review threads (default: unresolved only).
#   --since   only PR-level comments and review bodies created after this time. Review threads are
#             filtered by resolution instead, so unresolved threads are always included.
set -euo pipefail

all=false
since=""
pr=""
while [ $# -gt 0 ]; do
  case "$1" in
    --all) all=true; shift ;;
    --since) since="$2"; shift 2 ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) pr="$1"; shift ;;
  esac
done

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

gh pr view ${pr:+"$pr"} --json number,url,title,state,isDraft,author,headRefName,headRefOid,baseRefName \
  > "$tmp/pr.json"
owner=$(jq -r '.url | split("/")[3]' "$tmp/pr.json")
repo=$(jq -r '.url | split("/")[4]' "$tmp/pr.json")
number=$(jq -r '.number' "$tmp/pr.json")

gh api graphql --paginate -F owner="$owner" -F repo="$repo" -F number="$number" -f query='
query($owner: String!, $repo: String!, $number: Int!, $endCursor: String) {
  repository(owner: $owner, name: $repo) {
    pullRequest(number: $number) {
      reviewThreads(first: 50, after: $endCursor) {
        pageInfo { hasNextPage endCursor }
        nodes {
          id isResolved isOutdated path line
          comments(first: 50) {
            nodes { databaseId author { login } body createdAt url }
          }
        }
      }
    }
  }
}' --jq '.data.repository.pullRequest.reviewThreads.nodes[]' | jq -s '.' > "$tmp/threads.json"

gh api "repos/$owner/$repo/issues/$number/comments" --paginate \
  --jq '.[] | {id, author: .user.login, createdAt: .created_at, url: .html_url, body}' \
  | jq -s '.' > "$tmp/issue.json"

gh api "repos/$owner/$repo/pulls/$number/reviews" --paginate \
  --jq '.[] | select(.body != "") | {id, author: .user.login, state, createdAt: .submitted_at, commit: .commit_id[0:10], url: .html_url, body}' \
  | jq -s '.' > "$tmp/reviews.json"

jq -n --argjson all "$all" --arg since "$since" \
  --slurpfile pr "$tmp/pr.json" --slurpfile threads "$tmp/threads.json" \
  --slurpfile issue "$tmp/issue.json" --slurpfile reviews "$tmp/reviews.json" '
  def after: if $since == "" then . else map(select(.createdAt > $since)) end;
  ($pr[0]) as $p
  | {
      fetchedAt: (now | todate),
      pr: {
        repo: ($p.url | split("/")[3:5] | join("/")),
        number: $p.number, url: $p.url, title: $p.title, state: $p.state, isDraft: $p.isDraft,
        author: $p.author.login, head: $p.headRefName, headSha: $p.headRefOid[0:10], base: $p.baseRefName
      },
      reviewThreads: [
        $threads[0][]
        | select($all or (.isResolved | not))
        | {
            threadId: .id, isResolved, isOutdated, path, line,
            replyTo: .comments.nodes[0].databaseId,
            url: .comments.nodes[0].url,
            lastAuthor: .comments.nodes[-1].author.login,
            comments: [.comments.nodes[] | {author: .author.login, createdAt, body}]
          }
      ],
      prComments: ($issue[0] | after),
      reviewBodies: ($reviews[0] | after)
    }
  | .counts = {reviewThreads: (.reviewThreads | length), prComments: (.prComments | length), reviewBodies: (.reviewBodies | length)}'
