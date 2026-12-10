#!/usr/bin/env bash
# Publish what is on main: bump the patch version and start the Release workflow.
set -euo pipefail
OLD="$(awk '/^\[workspace.package\]/{p=1;next} /^\[/{p=0} p && /^version/{gsub(/"/,"",$3); print $3; exit}' Cargo.toml)"
NEW="${OLD%.*}.$(( ${OLD##*.} + 1 ))"
sed -i "/^\[workspace.package\]/,/^version/ s/^version = \"$OLD\"/version = \"$NEW\"/" Cargo.toml
cargo update --workspace
sed -i "/releases\/download/ s/${OLD//./\\.}/$NEW/g" README.md
git commit -am "release: v$NEW (upstream update)"
git push origin HEAD:main
GH_TOKEN="${DISPATCH_TOKEN:-$GH_TOKEN}" gh workflow run release.yml --ref main
