# frozen_string_literal: true

# Homebrew formula for finchscan.
#
# finchscan is a read-only, offline scanner for Claude Desktop device-check traces
# (Umber Finch, Glistening Summit, Sift, browser bridge manifests).
#
# This formula installs the prebuilt v0.1.0 release binary for:
#   - macOS arm64
#   - Linux x86-64
#   - Linux arm64
# There is no macOS Intel binary and Homebrew does not support native Windows.
# Install with: brew install willcraig/tap/finchscan
#
# STATUS: syntax verified with `ruby -c`; a live `brew install` was not
# end-to-end tested on the build host (Homebrew is not installed there).
class Finchscan < Formula
  desc "Read-only offline scanner for Claude Desktop device-check traces"
  homepage "https://github.com/WillCraig/finchscan"
  version "0.1.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/WillCraig/finchscan/releases/download/v0.1.0/finchscan-macos-arm64"
      sha256 "5fca43ae53ad3fc971df6900200246da8d05a1d643d62e6b50d6304dae0af62d"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/WillCraig/finchscan/releases/download/v0.1.0/finchscan-linux-x64"
      sha256 "91dba505783154c67c0b057355f9610c7be57af5e97ca02336e5e112b99ad9f2"
    end
    on_arm do
      url "https://github.com/WillCraig/finchscan/releases/download/v0.1.0/finchscan-linux-arm64"
      sha256 "18f1f1cc1cb71794e39c8dd687a5924ef8534a35dfd6f5a102fd3d6c9c663302"
    end
  end

  def install
    binary = Dir["finchscan-*"].find { |f| File.file?(f) } || Dir["*"].find { |f| File.file?(f) }
    odie "finchscan binary not found in download" if binary.nil?
    chmod 0755, binary
    bin.install binary => "finchscan"
  end

  def caveats
    <<~EOS
      finchscan is read-only and makes no network calls. It never prints marker file
      contents, Local Storage values, cache URLs or chat titles. Finding
      umber-finch.bin or umber-finch.json alone does not prove collection.
      Run `finchscan --help` for flags and exit codes.
    EOS
  end

  test do
    assert_match "finchscan #{version}", shell_output("#{bin}/finchscan --version")
    assert_match "USAGE:", shell_output("#{bin}/finchscan --help")
    (testpath/"empty").mkpath
    assert_match "INCONCLUSIVE", shell_output("#{bin}/finchscan --root #{testpath}/empty", 2)
  end
end
