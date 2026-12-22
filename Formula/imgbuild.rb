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
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.4.2/imgbuild_0.4.2_darwin_arm64.tar.gz"
      sha256 "7c2cf9a97c895505f23fe290bb99054e88d980f4ffe3a5ea0757eda567c9a716"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.4.2/imgbuild_0.4.2_darwin_amd64.tar.gz"
      sha256 "b99f5a4aa1de8fa7bccb887242c347cd3f8450297abed04e9300a0f8f0fd6a5e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.4.2/imgbuild_0.4.2_linux_arm64.tar.gz"
      sha256 "c752e6b9b7010d7d8dec94493a994f3d960f21251d5303f6d772787d0cad3375"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.4.2/imgbuild_0.4.2_linux_amd64.tar.gz"
      sha256 "b08ee3222a9e69c434de0a34af60c30497d49809040dda147e5ac96924a2d9e1"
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
