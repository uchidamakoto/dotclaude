#!/bin/bash
# PreToolUse hook for Read: block if preview version exists
# Checks both _preview/ subdirectory and _preview.jpg suffix
jq -r '.tool_input.file_path' | {
  read -r f
  if echo "$f" | grep -qiE '\.(png|jpg|jpeg|webp)$'; then
    # Skip if already a preview
    echo "$f" | grep -q '_preview' && exit 0

    dir=$(dirname "$f")
    base=$(basename "$f")
    name="${base%.*}"

    # Check 1: _preview/ subdirectory (for character ref images)
    preview_subdir="${dir}/_preview/$(echo "$base" | sed 's/\.[^.]*$/.jpg/')"
    if [ -f "$preview_subdir" ]; then
      printf '{"decision":"block","reason":"Preview exists: %s Use the preview version to save tokens."}' "$preview_subdir"
      exit 0
    fi

    # Check 2: _preview.jpg suffix (for scene images in output/)
    preview_suffix="${dir}/${name}_preview.jpg"
    if [ -f "$preview_suffix" ]; then
      printf '{"decision":"block","reason":"Preview exists: %s Use the preview version to save tokens."}' "$preview_suffix"
      exit 0
    fi
  fi
}
