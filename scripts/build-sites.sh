#!/usr/bin/env bash
set -euo pipefail

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
build_dir="$project_dir/dist"

mkdir -p "$build_dir/server" "$build_dir/client"
cp "$project_dir/sites-worker.js" "$build_dir/server/index.js"
cp "$project_dir/index.html" "$build_dir/client/index.html"
cp "$project_dir/og-image.png" "$build_dir/client/og-image.png"
