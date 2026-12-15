#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
SWIFT_FORMAT="${SWIFT_FORMAT:-swift-format}"
format=()
if [ "$SWIFT_FORMAT" = "swift-format" ] && ! command -v swift-format >/dev/null 2>&1 && xcrun --find swift-format >/dev/null 2>&1; then
    format=(xcrun swift-format)
else
    read -r -a format <<< "$SWIFT_FORMAT"
fi
status=0
output="$("${format[@]}" lint --strict --recursive --parallel --configuration .swift-format Package.swift Sources Tests Examples Scripts 2>&1)" || status=$?
if [ "$status" -eq 0 ]; then
    exit 0
fi
layout="$(printf '%s\n' "$output" | grep -E '\[(AddLines|Indentation|LineLength|RemoveLine|Spacing|SpacingCharacter|TrailingComma|TrailingWhitespace)\]' || true)"
if [ -n "$layout" ]; then
    printf '%s\n' "$layout" >&2
    exit 1
fi
unexpected="$(printf '%s\n' "$output" | grep -Ev '^.+:[0-9]+:[0-9]+: (error|warning): \[[A-Za-z0-9]+\]' | grep -v '^$' || true)"
if [ -n "$unexpected" ]; then
    printf '%s\n' "$unexpected" >&2
    exit 1
fi
exit 0
