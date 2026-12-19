class Minicap < Formula
  desc "Queue and merge clipboard items from the macOS menu bar"
  homepage "https://github.com/naoonaoon/minicap"
  url "https://github.com/naoonaoon/minicap/releases/download/v0.3.0/MiniCap-v0.3.0-source.tar.gz"
  version "0.3.0"
  sha256 "8d0d990e4e9e8147041837ccaec076c7d4bdf0aa8faf983d5d1463c3089e0de7"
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
