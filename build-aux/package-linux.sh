#!/usr/bin/env bash
# Produce the per-user OBS layout without changing the host installation.
set -euo pipefail
build_dir="${1:-build_linux}"
package_dir="$build_dir/user-plugin/obs-timelapse"
mkdir -p "$package_dir/bin/64bit" "$package_dir/data" release
cp "$build_dir/obs-timelapse.so" "$package_dir/bin/64bit/"
cp -R data/. "$package_dir/data/"
tar -czf release/obs-timelapse-linux-$(uname -m).tar.gz -C "$build_dir/user-plugin" obs-timelapse
