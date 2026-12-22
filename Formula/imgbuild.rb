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
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.5.0/imgbuild_0.5.0_darwin_arm64.tar.gz"
      sha256 "46e38e688794f2d7c5d4b5a418d83beebba3ae54fee9f34efbd68a6a6c9cc7fc"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.5.0/imgbuild_0.5.0_darwin_amd64.tar.gz"
      sha256 "96bba91af63182ed1c2b3f9b438e4bc6c7c81cd66a0e9c3a1bc35fc486dfaae3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.5.0/imgbuild_0.5.0_linux_arm64.tar.gz"
      sha256 "9951351daeb291e511fb124c2ad781c95ec5fbeeecf9c27bbaa02d9a49272df2"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.5.0/imgbuild_0.5.0_linux_amd64.tar.gz"
      sha256 "6dc6a47d24ef7b2b7537a5cad583522c2534f9f882ad23743a51c208621824f5"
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
