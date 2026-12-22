#!/usr/bin/env bash
# Update one formula, or all formulae, from the latest GitHub releases.
set -euo pipefail

cd "$(dirname "$0")/.."

usage() {
  echo "Usage: $0 [all|gogogo|gostgrator|goversion|imgbuild]" >&2
}

case "${1:-all}" in
  all) formulae=(gogogo gostgrator goversion imgbuild) ;;
  gogogo|gostgrator|goversion|imgbuild) formulae=("$1") ;;
  *) usage; exit 1 ;;
esac
if (( $# > 1 )); then
  usage
  exit 1
fi

for formula in "${formulae[@]}"; do
  if [[ "${formula}" != imgbuild ]]; then
    tap_dir="$(brew --repository bcomnes/tap)"
    if [[ ! -d "${tap_dir}" ]] || [[ "$(cd "${tap_dir}" && pwd -P)" != "$(pwd -P)" ]]; then
      echo "error: Homebrew's bcomnes/tap checkout is not this directory: ${tap_dir}" >&2
      echo "Run this script from the Homebrew tap checkout to avoid updating a different copy." >&2
      exit 1
    fi
    break
  fi
done

for formula in "${formulae[@]}"; do
  tag="$(gh api "repos/bcomnes/${formula}/releases/latest" --jq .tag_name)"
  version="${tag#v}"
  if [[ -z "${tag}" || "${tag}" == null || -z "${version}" ]]; then
    echo "error: no release tag found for ${formula}" >&2
    exit 1
  fi
  if [[ "${formula}" != imgbuild ]]; then
    current="$(brew info --json=v2 "bcomnes/tap/${formula}" | jq -r '.formulae[0].versions.stable')"
    if [[ "${current}" == "${version}" ]]; then
      echo "${formula} is already at ${version}; skipping."
      continue
    fi
  fi
  echo "Updating ${formula} to ${tag}..."
  if [[ "${formula}" == imgbuild ]]; then
    TAG="${tag}" VERSION="${version}" ./scripts/update-imgbuild-formula.sh
  else
    brew bump-formula-pr --version="${version}" --write-only "bcomnes/tap/${formula}"
  fi
done

echo "Done. Review the changes with: git diff -- Formula/"
