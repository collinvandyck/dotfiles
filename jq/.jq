# Collapse nested values one level, like fx: objects become "{key1, key2}", arrays "[N items]".
# Usage: jq '.workflowExecutionInfo | peek'
def peek: map_values(if type=="object" then "{\(keys_unsorted|join(", "))}" elif type=="array" then "[\(length) items]" else . end);
