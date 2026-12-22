class Imgbuild < Formula
  desc "Customize flashable Linux disk images on macOS and Linux"
  homepage "https://github.com/bcomnes/imgbuild"
  url "https://github.com/bcomnes/imgbuild/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "fe9308b0923883a3f246b688d53e3c17b882f9a08179cfa91b0bdd3eec2b3079"
  license "MIT"
  head "https://github.com/bcomnes/imgbuild.git", branch: "master"

  depends_on "go" => :build

  def install
    arch = Hardware::CPU.arm? ? "arm64" : "amd64"
    if OS.mac?
      system "go", "run", "./vm/buildassets",
             "-target", "vm",
             "-arch", arch,
             "-out", "pkg/vmassets/assets/#{arch}"
    else
      system "go", "run", "./vm/buildassets",
             "-target", "qemu",
             "-arch", arch,
             "-out", "pkg/qemuassets/assets/linux-#{arch}"
    end

    ldflags = "-s -w -X main.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "-tags", "embedassets", "."

    return unless OS.mac?

    system "/usr/bin/codesign", "--entitlements", "entitlements.plist",
           "--force", "-s", "-", bin/"imgbuild"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/imgbuild version")
  end
end
