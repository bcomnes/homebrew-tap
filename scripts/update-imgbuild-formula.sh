#!/usr/bin/env bash
# Updates Formula/imgbuild.rb to a published bcomnes/imgbuild release using its
# SHA256SUMS.txt asset (since brew bump-formula-pr does not handle multi-arch
# binary formulae).
#
# Required env vars:
#   TAG      Release tag (e.g. v0.2.1)
#   VERSION  Release version without leading v (e.g. 0.2.1)
# Optional env vars:
#   GH_TOKEN GitHub token for gh CLI
set -euo pipefail

: "${TAG:?TAG is required}"
: "${VERSION:?VERSION is required}"

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

gh release download "$TAG" \
  --repo bcomnes/imgbuild \
  --pattern SHA256SUMS.txt \
  --dir "$tmpdir"

checksum_for() {
  local archive="imgbuild_${VERSION}_${1}.tar.gz"
  local sum
  sum="$(awk -v target="$archive" '$2 == target { print $1 }' "${tmpdir}/SHA256SUMS.txt")"
  if [[ ! "$sum" =~ ^[0-9a-f]{64}$ ]]; then
    echo "error: failed to find valid sha256 for ${archive} in ${TAG} SHA256SUMS.txt" >&2
    exit 1
  fi
  printf '%s' "$sum"
}

darwin_arm64_sha="$(checksum_for darwin_arm64)"
darwin_amd64_sha="$(checksum_for darwin_amd64)"
linux_arm64_sha="$(checksum_for linux_arm64)"
linux_amd64_sha="$(checksum_for linux_amd64)"

cat > Formula/imgbuild.rb <<EOF
class Imgbuild < Formula
  desc "Customize flashable Linux disk images on macOS and Linux"
  homepage "https://github.com/bcomnes/imgbuild"
  version "${VERSION}"
  license "MIT"

  head do
    url "https://github.com/bcomnes/imgbuild.git", branch: "master"
    depends_on "go" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/bcomnes/imgbuild/releases/download/${TAG}/imgbuild_${VERSION}_darwin_arm64.tar.gz"
      sha256 "${darwin_arm64_sha}"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/${TAG}/imgbuild_${VERSION}_darwin_amd64.tar.gz"
      sha256 "${darwin_amd64_sha}"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bcomnes/imgbuild/releases/download/${TAG}/imgbuild_${VERSION}_linux_arm64.tar.gz"
      sha256 "${linux_arm64_sha}"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/${TAG}/imgbuild_${VERSION}_linux_amd64.tar.gz"
      sha256 "${linux_amd64_sha}"
    end
  end

  def install
    if build.head?
      system "go", "generate", "-tags", "embedassets", "./..."
      ldflags = "-s -w -X main.Version=#{version}"
      system "go", "build", *std_go_args(ldflags:), "-tags", "embedassets", "."
    else
      bin.install "imgbuild"
    end

    return unless OS.mac?

    system "/usr/bin/codesign", "--entitlements", "entitlements.plist",
           "--force", "-s", "-", bin/"imgbuild"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/imgbuild version")
  end
end
EOF
