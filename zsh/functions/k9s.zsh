# k9s's tcell fork doesn't enable truecolor for TERM=xterm-rex and falls back
# to the 256-color palette, which washes out its colors. xterm-256color gets
# the truecolor path.
k9s() {
	if [[ "$TERM" == "xterm-rex" ]]; then
		TERM=xterm-256color command k9s "$@"
	else
		command k9s "$@"
	fi
}
