# frozen_string_literal: true

# Homebrew formula for finchscan.
#
# finchscan is a read-only, offline scanner for Claude Desktop device-check traces
# (Umber Finch, Glistening Summit, Sift, browser bridge manifests).
#
# This formula installs the prebuilt v0.1.1 release binary for:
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
  version "0.1.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/WillCraig/finchscan/releases/download/v0.1.1/finchscan-macos-arm64"
      sha256 "b823ac1a3a9826fddc932f79adf15d4dd2fad17d9be208289bd277d35763f5d0"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/WillCraig/finchscan/releases/download/v0.1.1/finchscan-linux-x64"
      sha256 "fef1d73f5d9cc0bc5cb8b53c005c4ea229cc68e38de48030c12f78a2bf64ccb4"
    end
    on_arm do
      url "https://github.com/WillCraig/finchscan/releases/download/v0.1.1/finchscan-linux-arm64"
      sha256 "1c1780f73cf0d62734e50defdadb6c2f2779ad5aa056ddf22b837bb091971244"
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
