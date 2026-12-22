class Imgbuild < Formula
  desc "Customize flashable Linux disk images on macOS and Linux"
  homepage "https://github.com/bcomnes/imgbuild"
  version "0.2.1"
  license "MIT"

  head do
    url "https://github.com/bcomnes/imgbuild.git", branch: "master"
    depends_on "go" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.2.1/imgbuild_0.2.1_darwin_arm64.tar.gz"
      sha256 "b1e5fca45a9cdb258b0f5f43ba39da355118e07e2a3623e362bb290a0a37faa3"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.2.1/imgbuild_0.2.1_darwin_amd64.tar.gz"
      sha256 "d730476ee303e056cbc6c71f68a05d6b8f1d585ff99c96aa7c99c7b7257676cd"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.2.1/imgbuild_0.2.1_linux_arm64.tar.gz"
      sha256 "180c9d414def948c1c02be608dcb3ec58481cab417e79651337a25eccb6b5301"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.2.1/imgbuild_0.2.1_linux_amd64.tar.gz"
      sha256 "77e1105fe5d3fb31f619bfa1f9a4c147c8e0d69b6c8dce0fb8539fbdc7a7219a"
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
