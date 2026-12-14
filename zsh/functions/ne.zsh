# ne toggles dropping stderr for every command the shell runs. While it's on,
# the prompt is prefixed with [ne].
#
# stderr is redirected only while a command runs and restored before each
# prompt, because line-editor widgets such as atuin's search draw their UI on
# fd 2.
ne() {
	local tag="%F{yellow}[ne]%f "
	if [[ -n $_ne_on ]]; then
		unset _ne_on
		PROMPT=${PROMPT#$tag}
	else
		_ne_on=1
		PROMPT="$tag$PROMPT"
	fi
}

_ne_preexec() {
	if [[ -n $_ne_on && -z $_ne_fd ]]; then
		exec {_ne_fd}>&2 2>/dev/null
	fi
}

_ne_precmd() {
	if [[ -n $_ne_fd ]]; then
		exec 2>&$_ne_fd {_ne_fd}>&-
		unset _ne_fd
	fi
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec _ne_preexec
add-zsh-hook precmd _ne_precmd
