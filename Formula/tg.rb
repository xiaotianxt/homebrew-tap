class Tg < Formula
  desc "本地 Telegram 桌面聊天记录读取 CLI 工具"
  homepage "https://github.com/xiaotianxt/tg"
  version "3.5.1"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.5.1/tg-v3.5.1-darwin-arm64.tar.gz"
      sha256 "ceec9cce1ee556e4f6d455f142614de471fc9aec9c9b8a51e36f54e00153bc42"
    else
      odie "tg provides prebuilt macOS releases for Apple Silicon only"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.5.1/tg-v3.5.1-linux-arm64.tar.gz"
      sha256 "20a59b58778b1b1582c2efb4d712cae4a5bfeed3a39e095f64aea141c6922d4d"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.5.1/tg-v3.5.1-linux-x86_64.tar.gz"
      sha256 "5a23b86415f23354807775f4828ced5d094f082bcd41182607afa5b222107665"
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
