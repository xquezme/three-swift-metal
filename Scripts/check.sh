#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -Xswiftc -warnings-as-errors
if command -v xcbeautify >/dev/null 2>&1; then
    swift test 2>&1 | xcbeautify
else
    swift test
fi
Scripts/format-check.sh
swift Scripts/check-package.swift
swift Scripts/check-public-text.swift
swift Scripts/check-docs.swift
swift Scripts/check-skill-coverage.swift
swift Scripts/check-api-parity.swift
swift Scripts/check-third-party.swift
echo "ALL CHECKS PASSED"
