# ne toggles dropping stderr for the shell and everything it runs. While it's
# on, the prompt is prefixed with [ne].
ne() {
	local tag="%F{yellow}[ne]%f "
	if [[ -n $_ne_fd ]]; then
		exec 2>&$_ne_fd {_ne_fd}>&-
		unset _ne_fd
		PROMPT=${PROMPT#$tag}
	else
		exec {_ne_fd}>&2 2>/dev/null
		PROMPT="$tag$PROMPT"
	fi
}
