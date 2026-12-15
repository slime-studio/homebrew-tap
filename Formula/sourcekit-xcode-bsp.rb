class SourcekitXcodeBsp < Formula
  desc "Build Server Protocol server for Xcode projects"
  homepage "https://github.com/slime-studio/sourcekit-xcode-bsp"
  url "https://github.com/slime-studio/sourcekit-xcode-bsp/releases/download/0.1.0/sourcekit-xcode-bsp-0.1.0-macos.tar.gz"
  sha256 "7f8ef7a64ef1118ff55d8ca705a9cfc0cd945335a37cae3fb4c5dac28d42b7a0"
  license "Apache-2.0"

  head do
    url "https://github.com/slime-studio/sourcekit-xcode-bsp.git", branch: "main"
    depends_on xcode: ["26.0", :build]
  end

  option "with-experimental",
         "Use the experimental track: a newer, less-proven swift-build pin than " \
         "the default build. Requires Xcode 27+."

  depends_on xcode: ["27.0", :build] if build.with?("experimental")
  depends_on macos: :sequoia

  # Filled in by this repo's release workflow whenever an `X.Y.Z-experimental` tag
  # is cut from the `experimental` branch (a more aggressively-updated swift-build
  # pin than `main`'s — see that repo's README).
  resource "experimental-asset" do
    url "https://github.com/slime-studio/sourcekit-xcode-bsp/releases/download/0.0.0-experimental/sourcekit-xcode-bsp-0.0.0-experimental-macos.tar.gz"
    sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  end

  def install
    if build.with?("experimental")
      resource("experimental-asset").stage { libexec.install Dir["*"] }
    elsif build.head?
      system "swift", "build", "--configuration", "release", "--disable-sandbox"
      libexec.install ".build/release/sourcekit-xcode-bsp"
      libexec.install ".build/release/SWBBuildServiceBundle"
      Dir.glob(".build/release/*.bundle").each { |b| cp_r b, libexec }
    else
      libexec.install Dir["*"]
    end
    bin.write_exec_script libexec/"sourcekit-xcode-bsp"
  end

  def caveats
    return if build.without?("experimental")

    "Installed the experimental track: a newer, less-proven swift-build pin than " \
      "the default build. If you hit issues, reinstall without --with-experimental."
  end

  test do
    assert_match "xcode-bsp", shell_output("#{bin}/sourcekit-xcode-bsp --help 2>&1")
  end
end
