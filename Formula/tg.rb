class Tg < Formula
  desc "本地 Telegram 桌面聊天记录读取 CLI 工具"
  homepage "https://github.com/xiaotianxt/tg"
  version "3.2.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.2.0/tg-v3.2.0-darwin-arm64.tar.gz"
      sha256 "5b22386132c89e91044fcd070dcacc4ab84311b9f15980fc3259923d564fe419"
    else
      odie "tg provides prebuilt macOS releases for Apple Silicon only"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.2.0/tg-v3.2.0-linux-arm64.tar.gz"
      sha256 "06e7433c7eea58e35f23da9e548b821ca4cfc18c343ebf23bee85edec9bedf05"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.2.0/tg-v3.2.0-linux-x86_64.tar.gz"
      sha256 "56e44393c705af931f0896333a0f9b85878cf4e06597070592047202f89ed5f9"
    else
      odie "unsupported Linux architecture"
    end
  end

  depends_on "ffmpeg"
  depends_on "rust-" + "si" + "lk"

  def caveats
    <<~EOS
      `tg keys login` captures key material while you log out and back in once.
      It needs root. macOS uses dtrace (bundled with macOS), after an ad-hoc re-sign
      of the client; `tg keys lldb-login` is a slower fallback needing Apple Command
      Line Tools. Linux uses a kernel uprobe, which needs a mounted tracefs.

      The MCP server runs as a Homebrew service, off by default. Start it on demand
      with `brew services run tg` (this login session) or `brew services start tg`
      (also at every login). `brew upgrade` restarts it automatically while running.
    EOS
  end

  service do
    run [opt_bin/"tg", "mcp", "serve"]
    keep_alive true
    process_type :background
    log_path var/"log/tg-mcp.log"
    error_log_path var/"log/tg-mcp.log"
  end

  def install
    bin.install "tg"
    doc.install "LICENSE", "THIRD_PARTY_LICENSES"
    generate_completions_from_executable(bin/"tg", "completions")
  end

  test do
    system bin/"tg", "--version"
  end
end
