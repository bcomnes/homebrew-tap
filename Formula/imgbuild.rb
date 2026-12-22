class Imgbuild < Formula
  desc "Customize flashable Linux disk images on macOS and Linux"
  homepage "https://github.com/bcomnes/imgbuild"
  license "MIT"

  head do
    url "https://github.com/bcomnes/imgbuild.git", branch: "master"
    depends_on "go" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.2.2/imgbuild_0.2.2_darwin_arm64.tar.gz"
      sha256 "94f6a2267a75cf744df62874c4599b9d1968523916214223746666e0a466559d"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.2.2/imgbuild_0.2.2_darwin_amd64.tar.gz"
      sha256 "25388d1b4f5419c0605bfaea30aedc4cda4ee39d73dd181713859aaa19290949"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.2.2/imgbuild_0.2.2_linux_arm64.tar.gz"
      sha256 "902d0ae1bcbafc93f7a08fbf496d7716302d68fcff2f96102eced643ab58bdaa"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.2.2/imgbuild_0.2.2_linux_amd64.tar.gz"
      sha256 "c2358c64f2009e43968cb12d34a187a0c0455816a8ac682d2a5560410c92a7f5"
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
