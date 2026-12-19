#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 1 || ! $1 =~ ^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-((alpha|beta|rc)\.[1-9][0-9]*))?$ ]]; then
  echo "Pass one release tag, such as v1.2.3 or v1.2.3-rc.1." >&2
  exit 1
fi

cd "$(dirname "$0")/.."
version="${1#v}"
helm lint charts/modelfs
helm lint charts/modelfs --set ui.enabled=true
helm package charts/modelfs --version "$version" --app-version "$1" --destination dist
chart="dist/modelfs-$version.tgz"
helm template modelfs "$chart" --include-crds > /dev/null
helm template modelfs "$chart" --include-crds --set ui.enabled=true > /dev/null
