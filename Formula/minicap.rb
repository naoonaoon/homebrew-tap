class Minicap < Formula
  desc "Queue and merge clipboard items from the macOS menu bar"
  homepage "https://github.com/naoonaoon/minicap"
  url "https://github.com/naoonaoon/minicap/releases/download/v0.2.0/MiniCap-v0.2.0-source.tar.gz"
  version "0.2.0"
  sha256 "d91e60af67c96fcb7b0ba27a10fac2db2a9002d7cc2dca4ef27c5abc9c469b62"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  resource "odin" do
    url "https://github.com/odin-lang/Odin/releases/download/dev-2026-12/odin-macos-arm64-dev-2026-12.tar.gz"
    sha256 "bb143e9cfcab34212fe431d40d8b728d75e6d1fd6491d7c0fa91cf97e07ec1fe"
  end

  def install
    source = buildpath
    resource("odin").stage do
      ENV["ODIN"] = (Pathname.pwd/"odin").to_s
      cd source do
        system "./build.sh", "release"
        libexec.install "build/MiniCap.app"
      end
    end
  end

  def caveats
    <<~EOS
      Open MiniCap with:
        open "#{opt_libexec}/MiniCap.app"
      Quit MiniCap before upgrading. You may need to grant paste access again.
    EOS
  end

  test do
    app = libexec/"MiniCap.app"
    system "/usr/bin/codesign", "--verify", "--strict", app
    assert_equal version.to_s, shell_output("/usr/bin/plutil -extract CFBundleShortVersionString raw '#{app}/Contents/Info.plist'").strip
  end
end
