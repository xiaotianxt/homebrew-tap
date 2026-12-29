class Tg < Formula
  desc "本地 Telegram 桌面聊天记录读取 CLI 工具"
  homepage "https://github.com/xiaotianxt/tg"
  version "3.5.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.5.0/tg-v3.5.0-darwin-arm64.tar.gz"
      sha256 "3bd2d1a2c144305e9a07f1819804f4aee922cb81590f67c710fef3fb258a3757"
    else
      odie "tg provides prebuilt macOS releases for Apple Silicon only"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.5.0/tg-v3.5.0-linux-arm64.tar.gz"
      sha256 "6b2a2986a09980286f9e78d6ac1cfb3db49a0c00681f85c2cd96561cf0489c1c"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.5.0/tg-v3.5.0-linux-x86_64.tar.gz"
      sha256 "2a89651162abad5190f670832caea4275950492245e0f68d0277af6cba567457"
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
