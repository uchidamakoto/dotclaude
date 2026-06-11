#!/bin/bash
# PreCompact hook: suggest memory cleanup when context is getting long
echo '{"systemMessage":"Context is getting long. Consider: clean stale MEMORY.md entries, consolidate SKILL.md duplicates, remove completed project memories."}'
