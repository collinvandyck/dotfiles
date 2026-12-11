#!/bin/sh
# Deny ct/ocld commands that skip a safety check unless they target only my test cells, and deny prod except for one
# read-only lookup run through oncall q.
#
# CLAUDE.md already says this, but it only works when the agent remembers it. Flags such as --skip-approval and
# --skip-confirmation remove the last human check before a rollout, so a slip reaches real cells. This hook checks every
# Bash call, including the ones made after compaction or by a subagent.
#
# The hook sees the command before the shell expands it, so it fails closed. A cell given as a variable, a glob, a ring
# flag, or no cell at all is denied whenever a skip flag is present. Write the s-cds-collin or s-collin- cell names out
# literally.

set -u

command -v jq >/dev/null 2>&1 || exit 0

input=$(cat 2>/dev/null || true)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null || true)
[ -n "$cmd" ] || exit 0

deny() {
	jq -n --arg reason "$1" '{
		hookSpecificOutput: {
			hookEventName: "PreToolUse",
			permissionDecision: "deny",
			permissionDecisionReason: $reason
		}
	}'
	exit 0
}

# A DestroyVisibilityStore-style workflow input that skips approvals must name one of my cells.
if printf '%s' "$cmd" | grep -qiE '"SkipApprovals"[[:space:]]*:[[:space:]]*true'; then
	if ! printf '%s' "$cmd" | grep -qE '"ID"[[:space:]]*:[[:space:]]*"(s-cds-collin|s-collin-)'; then
		deny "ct-safety-guard: SkipApprovals is only allowed when the input's cell ID starts with s-cds-collin or s-collin-."
	fi
fi

# Everything below is about ct and ocld invocations.
printf '%s' "$cmd" | grep -qE '(^|[;&|(`[:space:]])(ct|ocld)[[:space:]]' || exit 0

# oncall q runs only read-only ocld lookups and refuses anything else, and records each in an oncall investigation.
# Allow one such lookup when it's the whole command: a single line, nothing chained, piped, backgrounded, redirected
# with &, or substituted, exactly one prod ocld command, and one of the read-only commands below. Keep this list
# within the one in oncall's q.go.
ONCALL_Q='^[[:space:]]*oncall[[:space:]]+q[[:space:]]+[0-9]+[[:space:]]+((--why(=|[[:space:]]+)("[^"]*"|'"'"'[^'"'"']*'"'"')|--(head|tail)(=|[[:space:]]+)[0-9]+)[[:space:]]+)*--[[:space:]]+ct[[:space:]]+ocld[[:space:]]+prod[[:space:]]+'
ONCALL_READS='((dc|dynamic-config)[[:space:]]+(cell|c)[[:space:]]+(get|g|get-all|ga|get-merged|gm|get-published|gp|get-with-attribution|gwa)''|(dc|dynamic-config)[[:space:]]+(global|g)[[:space:]]+(get|g|history|show-drift|sd|show-redundant|sr)''|(dc|dynamic-config)[[:space:]]+(namespace|n)[[:space:]]+(get|g|get-all|ga|get-merged|gm)''|(dc|dynamic-config)[[:space:]]+(account|a)[[:space:]]+(get|g|get-all|ga)''|(dc|dynamic-config)[[:space:]]+(search|s)''|(cell|c)[[:space:]]+db[[:space:]]+(get|g|get-history|gh|list|l)''|(cell|c)[[:space:]]+(visibility|vis)[[:space:]]+(describe|d|describe-deployment|dd)''|(cell|c)[[:space:]]+list-namespaces''|rollout[[:space:]]+(status|plan)''|(namespace|n)[[:space:]]+(get-rate-limits|grl))([[:space:]]|$)'
case "$cmd" in
*'
'*) ;;
*)
	if printf '%s' "$cmd" | grep -qE "$ONCALL_Q$ONCALL_READS" &&
		! printf '%s' "$cmd" | grep -qE '[;&|`]|\$\(|--auto-confirm' &&
		[ "$(printf '%s' "$cmd" | grep -oE 'ocld[[:space:]]+prod' | wc -l)" -eq 1 ]; then
		exit 0
	fi
	;;
esac

if printf '%s' "$cmd" | grep -qE '(^|[[:space:]])ocld[[:space:]]+prod([[:space:]]|$)'; then
	deny "ct-safety-guard: never run ct/ocld commands against the prod environment."
fi

SKIP_FLAGS='(^|[[:space:]])(--skip-approval|--skip-confirmation|--skip-prompts|--skip|--allow-any-time)([[:space:]=]|$)|--mode([[:space:]]+|=)["'"'"']?(emergency|breakglass)'
printf '%s' "$cmd" | grep -qE "$SKIP_FLAGS" || exit 0

if printf '%s' "$cmd" | grep -qE '(^|[[:space:]])(-r|--ring|--ring-allow)([[:space:]]|=)'; then
	deny "ct-safety-guard: skip flags can't be combined with a ring selector. Name s-cds-collin or s-collin- cells with -c instead."
fi

cells=$(printf '%s\n' "$cmd" |
	grep -oE '(^|[[:space:]])(-c|--cell|--cell-allow|--allow|--cell-id)([[:space:]]+|=)[^[:space:];|&)]+' |
	sed -E 's/^[[:space:]]*(-c|--cell|--cell-allow|--allow|--cell-id)([[:space:]]+|=)//' |
	tr -d "\"'")

if [ -z "$cells" ]; then
	deny "ct-safety-guard: skip flags need an explicit cell. Pass -c with a literal s-cds-collin or s-collin- cell name."
fi

for c in $cells; do
	case "$c" in
	s-cds-collin* | s-collin-*) ;;
	*) deny "ct-safety-guard: skip flags are only allowed on s-cds-collin and s-collin- cells, and $c isn't one." ;;
	esac
	if printf '%s' "$c" | grep -qE '[][*?$`{}]'; then
		deny "ct-safety-guard: skip flags need literal cell names, not a glob or variable ($c)."
	fi
done

exit 0
