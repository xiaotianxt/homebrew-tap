class Tg < Formula
  desc "本地 Telegram 桌面聊天记录读取 CLI 工具"
  homepage "https://github.com/xiaotianxt/tg"
  version "3.3.1"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.3.1/tg-v3.3.1-darwin-arm64.tar.gz"
      sha256 "6f0d803828ea0342881235d2dcf7c7fdfe0abcd2c66eb2396f6f0c2ac2acbc67"
    else
      odie "tg provides prebuilt macOS releases for Apple Silicon only"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.3.1/tg-v3.3.1-linux-arm64.tar.gz"
      sha256 "66ffb1adbdf7deae84a759311eb81fd51b34af51ab008074423cd58410e5b008"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.3.1/tg-v3.3.1-linux-x86_64.tar.gz"
      sha256 "7d9f6b53c6cdd67ece8e42faf099f8b412c81c8e073ccec6eda2cd1c2bdc2663"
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
