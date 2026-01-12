#!/bin/bash
# PostToolUse hook: Validate TTP files after write/edit
# Only validates .yaml files that contain api_version (TTPForge TTPs)

FILE_PATH="$1"

# Only validate .yaml files that look like TTPs
if [[ "$FILE_PATH" == *.yaml ]] && grep -q "api_version:" "$FILE_PATH" 2>/dev/null; then
  echo "Validating TTP: $FILE_PATH"

  # Find repo config: check TTP directory and parent directories
  TTP_DIR=$(dirname "$FILE_PATH")
  REPO_CONFIG=""
  SEARCH_DIR="$TTP_DIR"

  while [[ "$SEARCH_DIR" != "/" ]]; do
    if [[ -f "$SEARCH_DIR/ttpforge-repo-config.yaml" ]]; then
      REPO_CONFIG="$SEARCH_DIR/ttpforge-repo-config.yaml"
      break
    fi
    SEARCH_DIR=$(dirname "$SEARCH_DIR")
  done

  # Run validation with -c flag if standalone config found, otherwise standard
  if [[ -n "$REPO_CONFIG" ]]; then
    OUTPUT=$(ttpforge -c "$REPO_CONFIG" validate "$FILE_PATH" 2>&1)
  else
    OUTPUT=$(ttpforge validate "$FILE_PATH" 2>&1)
  fi
  EXIT_CODE=$?
  echo "$OUTPUT"

  if [ $EXIT_CODE -ne 0 ]; then
    echo '{"decision": "block", "message": "TTP validation failed. Please fix the errors above."}'
    exit 1
  fi

  echo "✓ TTP validated successfully"
  echo '{"decision": "approve"}'
  exit 0
fi

# Not a TTP file, approve silently
echo '{"decision": "approve"}'
