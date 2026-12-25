#!/usr/bin/env bash
# Update one formula, or all formulae, from the latest GitHub releases.
set -euo pipefail

cd "$(dirname "$0")/.."

usage()
{
  echo "Usage: $0 [all|gogogo|gostgrator|goversion|imgbuild]" >&2
}

case "${1:-all}" in
  all) formulae=(gogogo gostgrator goversion imgbuild) ;;
  gogogo | gostgrator | goversion | imgbuild) formulae=("$1") ;;
  *)
    usage; exit 1
    ;;
esac
if (($# > 1))
then
  usage
  exit 1
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

update_source_formula()
{
  local formula="$1" tag="$2" path="Formula/$1.rb"
  local prefix="https://github.com/bcomnes/$1/archive/refs/tags/"
  local old_url url checksum

  old_url="$(awk -F '"' '/^  url "/ { print $2 }' "${path}")"
  if [[ "${old_url}" != "${prefix}"*.tar.gz && "${old_url}" != "${prefix}"*.tar.gz\?download=1 ]]
  then
    echo "error: unexpected source URL in ${path}" >&2
    return 1
  fi
  url="${prefix}${tag}.tar.gz"
  if [[ "${old_url}" == *\?download=1 ]]
  then
    url+="?download=1"
  fi
  if [[ "${old_url}" == "${url}" ]]
  then
    echo "${formula} is already at ${tag}; skipping."
    return
  fi

  echo "Updating ${formula} to ${tag}..."
  curl --fail --silent --show-error --location --output "${tmpdir}/source.tar.gz" "${url}"
  checksum="$(shasum -a 256 "${tmpdir}/source.tar.gz")"
  checksum="${checksum%% *}"
  if ! awk -v url="${url}" -v sha="${checksum}" '
    /^  url "[^"]+"$/ { $0 = "  url \"" url "\""; urls++ }
    /^  sha256 "[0-9a-f]+"$/ { $0 = "  sha256 \"" sha "\""; sums++ }
    { print }
    END { if (urls != 1 || sums != 1) exit 1 }
  ' "${path}" >"${tmpdir}/formula.rb"
  then
    echo "error: expected one stable URL and SHA-256 in ${path}" >&2
    return 1
  fi
  cat "${tmpdir}/formula.rb" >"${path}"
}

for formula in "${formulae[@]}"
do
  tag="$(gh api "repos/bcomnes/${formula}/releases/latest" --jq .tag_name)"
  version="${tag#v}"
  if [[ ! "${tag}" =~ ^v?[0-9][a-zA-Z0-9._+-]*$ ]]
  then
    echo "error: unexpected release tag for ${formula}: ${tag}" >&2
    exit 1
  fi
  if [[ "${formula}" == imgbuild ]]
  then
    echo "Updating ${formula} to ${tag}..."
    TAG="${tag}" VERSION="${version}" ./scripts/update-imgbuild-formula.sh
  else
    update_source_formula "${formula}" "${tag}"
  fi
done

echo "Done. Review the changes with: git diff -- Formula/"
