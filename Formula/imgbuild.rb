class Imgbuild < Formula
  desc "Customize flashable Linux disk images on macOS and Linux"
  homepage "https://github.com/bcomnes/imgbuild"
  license "MIT"
  revision 1

  head do
    url "https://github.com/bcomnes/imgbuild.git", branch: "master"
    depends_on "go" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.3.0/imgbuild_0.3.0_darwin_arm64.tar.gz"
      sha256 "0c19730a9a5a915cdaef3fb664af9db0e49c21f7736d4973e57a8bc194f596bd"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.3.0/imgbuild_0.3.0_darwin_amd64.tar.gz"
      sha256 "58fa9764fe47463cec386ffaf5b16fd8e4555d9d42c18508eee7c992556c82da"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.3.0/imgbuild_0.3.0_linux_arm64.tar.gz"
      sha256 "b8b7dea41d00122b7562f71397e25e526a97426f17b62d9ef9636373493c326b"
    end

    on_intel do
      url "https://github.com/bcomnes/imgbuild/releases/download/v0.3.0/imgbuild_0.3.0_linux_amd64.tar.gz"
      sha256 "c5f6033e622959313bf90e2815f6fe6b94e1796f358cf32fa44a40c0926b578e"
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

    if OS.mac?
      system "/usr/bin/codesign", "--entitlements", "entitlements.plist",
             "--force", "-s", "-", bin/"imgbuild"
    end

    generate_completions_from_executable(bin/"imgbuild", "completion", shells: [:bash])

    # The CLI emits a sourceable script; an autoload file must also run the handler on the first Tab.
    zsh_script = Utils.safe_popen_read(bin/"imgbuild", "completion", "zsh")
    zsh_completion.mkpath
    (zsh_completion/"_imgbuild").write("#compdef imgbuild\n#{zsh_script}\n_imgbuild \"$@\"\n")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/imgbuild version")
    assert_path_exists bash_completion/"imgbuild"
    assert_path_exists zsh_completion/"_imgbuild"
  end
end
