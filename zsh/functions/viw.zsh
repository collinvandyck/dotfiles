# Edits a file on the PATH, or opens a shell function at the line where it's defined.
viw() {
	local name=$1 src line
	if (( ! $+functions[$name] )); then
		nvim $(which "$@")
		return
	fi

	src=${functions_source[$name]}
	if [[ ! -f $src ]]; then
		echo "viw: no source file recorded for function $name" >&2
		return 1
	fi
	line=$(grep -nE "^[[:space:]]*(function[[:space:]]+${name}([[:space:]({]|\$)|${name}[[:space:]]*\(\))" "$src" | head -1 | cut -d: -f1)
	nvim +${line:-1} "$src"
}
