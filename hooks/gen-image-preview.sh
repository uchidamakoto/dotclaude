#!/bin/bash
# PostToolUse hook for Write/Bash: auto-generate preview when image is created in output/
# Also generates a 512px version for Veo API
jq -r '.tool_response.filePath // .tool_input.file_path // empty' 2>/dev/null | {
  read -r f
  [ -z "$f" ] && exit 0

  # Check if it's an image in output/
  if echo "$f" | grep -qiE '\.(png|jpg|jpeg)$'; then
    if echo "$f" | grep -q 'output/'; then
      # Skip if already a preview or small version
      echo "$f" | grep -q '_preview\|_small' && exit 0

      dir=$(dirname "$f")
      base=$(basename "$f")
      name="${base%.*}"

      # Generate 384px preview for Thea to Read
      preview="${dir}/${name}_preview.jpg"
      if [ ! -f "$preview" ]; then
        /opt/homebrew/bin/ffmpeg -y -i "$f" -vf scale=384:-1 -q:v 5 "$preview" 2>/dev/null
        if [ -f "$preview" ]; then
          size=$(du -k "$preview" | cut -f1)
          echo "{\"systemMessage\":\"Preview generated: ${preview} (${size}KB)\"}"
        fi
      fi

      # Generate 512px version for Veo API
      small="${dir}/${name}_small.jpg"
      if [ ! -f "$small" ]; then
        /opt/homebrew/bin/ffmpeg -y -i "$f" -vf scale=512:-1 -q:v 3 "$small" 2>/dev/null
      fi
    fi
  fi
}
