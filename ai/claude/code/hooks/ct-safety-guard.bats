#!/usr/bin/env bats

# ct-safety-guard reads a PreToolUse payload on stdin and prints a deny decision, or nothing to allow the call.

guard() {
	jq -n --arg cmd "$1" '{tool_input: {command: $cmd}}' | "$BATS_TEST_DIRNAME/ct-safety-guard.sh"
}

@test "allows skip flags on an s-cds-collin cell" {
	run guard "ct ocld test dc cell patch -c s-cds-collin-261116 --skip-approval --skip-confirmation"
	[ "$status" -eq 0 ]
	[ -z "$output" ]
}

@test "allows skip flags on an s-collin- cell" {
	run guard "ct ocld test dc cell patch -c s-collin-261118-gcp --skip-approval --skip-confirmation"
	[ "$status" -eq 0 ]
	[ -z "$output" ]
}

@test "denies skip flags on a cell that only shares the s-collin prefix" {
	run guard "ct ocld test dc cell patch -c s-collins-261118 --skip-approval"
	[[ "$output" == *'"deny"'* ]]
}

@test "denies skip flags when any named cell isn't mine" {
	run guard "ct ocld test dc cell patch -c s-collin-261118-aws -c s-other-1 --skip-approval"
	[[ "$output" == *'"deny"'* ]]
}

@test "denies skip flags with no cell" {
	run guard "ct ocld test dc cell patch --skip-approval"
	[[ "$output" == *'"deny"'* ]]
}

@test "denies a glob cell even with my prefix" {
	run guard "ct ocld test dc cell patch -c 's-collin-*' --skip-approval"
	[[ "$output" == *'"deny"'* ]]
}

@test "allows SkipApprovals in a workflow input for an s-collin- cell" {
	run guard 'temporal workflow start --input '"'"'{"Cell": {"ID": "s-collin-261118-aws"}, "SkipApprovals": true}'"'"
	[ -z "$output" ]
}

@test "denies SkipApprovals in a workflow input for another cell" {
	run guard 'temporal workflow start --input '"'"'{"Cell": {"ID": "s-other-1"}, "SkipApprovals": true}'"'"
	[[ "$output" == *'"deny"'* ]]
}

@test "denies prod outright" {
	run guard "ct ocld prod cell db get -c s-collin-261118-aws"
	[[ "$output" == *'"deny"'* ]]
}

@test "allows a read-only prod lookup run through oncall q" {
	run guard 'oncall q 3 --why "dc overrides on s-a6016" -- ct ocld prod dc cell gwa -c s-a6016'
	[ "$status" -eq 0 ]
	[ -z "$output" ]
}

@test "allows an oncall q lookup with a single-quoted why" {
	run guard "oncall q 12 --why 'global dc history' -- ct ocld prod dynamic-config global history"
	[ "$status" -eq 0 ]
	[ -z "$output" ]
}

@test "allows an oncall q lookup with --why=" {
	run guard 'oncall q 12 --why="who set it" -- ct ocld prod cell db get-history -c s-a6016'
	[ "$status" -eq 0 ]
	[ -z "$output" ]
}

@test "allows an oncall q lookup with its output redirected to a file" {
	run guard 'oncall q 3 --why "dc" -- ct ocld prod dc cell get -c s-a6016 > /tmp/dc.txt'
	[ "$status" -eq 0 ]
	[ -z "$output" ]
}

@test "denies a prod dc patch run through oncall q" {
	run guard 'oncall q 3 --why "x" -- ct ocld prod dc cell patch -c s-a6016'
	[[ "$output" == *'"deny"'* ]]
}

@test "denies a prod rollout start run through oncall q" {
	run guard 'oncall q 3 --why "x" -- ct ocld prod rollout start'
	[[ "$output" == *'"deny"'* ]]
}

@test "denies a command that only starts like a read-only one" {
	run guard 'oncall q 3 --why "x" -- ct ocld prod dc cell getaway -c s-a6016'
	[[ "$output" == *'"deny"'* ]]
}

@test "denies an oncall q lookup chained with another command" {
	for sep in ';' '&&' '||' '|' '&'; do
		run guard "oncall q 3 --why \"x\" -- ct ocld prod dc cell get -c s-a6016 $sep ct ocld test dc cell patch -c s-x --skip-approval"
		[[ "$output" == *'"deny"'* ]] || return 1
	done
}

@test "denies an oncall q lookup with a \$( ) substitution" {
	run guard 'oncall q 3 --why "x" -- ct ocld prod dc cell get -c $(echo s-a6016)'
	[[ "$output" == *'"deny"'* ]]
}

@test "denies an oncall q lookup with a backtick substitution" {
	run guard 'oncall q 3 --why "x" -- ct ocld prod dc cell get -c `echo s-a6016`'
	[[ "$output" == *'"deny"'* ]]
}

@test "denies an oncall q lookup followed by a second line" {
	run guard 'oncall q 3 --why "x" -- ct ocld prod dc cell get -c s-a6016
ct ocld test dc cell patch -c s-x --skip-approval'
	[[ "$output" == *'"deny"'* ]]
}

@test "denies an oncall q lookup with a second prod command in its why" {
	run guard 'oncall q 3 --why "ct ocld prod dc cell patch" -- ct ocld prod dc cell get -c s-a6016'
	[[ "$output" == *'"deny"'* ]]
}

@test "denies an oncall q lookup with --auto-confirm" {
	run guard 'oncall q 3 --why "x" -- ct ocld prod dc cell get -c s-a6016 --auto-confirm'
	[[ "$output" == *'"deny"'* ]]
}

@test "denies a prod lookup that oncall q doesn't run" {
	run guard 'echo oncall q 3 -- ct ocld prod dc cell get -c s-a6016'
	[[ "$output" == *'"deny"'* ]]
}
