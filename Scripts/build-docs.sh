#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
npm --prefix docs ci
npm --prefix docs run build
