#!/bin/bash
# PreToolUse hook: Confirm local TTP execution
# Prompts for confirmation when running ttpforge run locally (not dry-run, not mcp)

COMMAND="$1"

# Check if this is a ttpforge run command using word boundary matching
# This prevents false positives like: echo "ttpforge run is dangerous"
if [[ "$COMMAND" =~ (^|[[:space:]])ttpforge[[:space:]]+run([[:space:]]|$) ]]; then

  # Allow dry-run without confirmation (safe, no actual execution)
  if [[ "$COMMAND" == *"--dry-run"* ]]; then
    echo '{"decision": "approve"}'
    exit 0
  fi

  # MCP commands execute on remote systems via MCP server, not locally.
  # Remote execution has its own authorization context (MCP server permissions)
  # and doesn't need local machine confirmation.
  if [[ "$COMMAND" == *"mcp"* ]]; then
    echo '{"decision": "approve"}'
    exit 0
  fi

  # Local execution - prompt for confirmation
  echo '{"decision": "ask", "message": "This will execute a TTP on your local machine. Are you sure you want to proceed?"}'
  exit 0
fi

# Not a ttpforge run command
echo '{"decision": "approve"}'
