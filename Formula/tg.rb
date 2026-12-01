class Tg < Formula
  desc "本地 Telegram 桌面聊天记录读取 CLI 工具"
  homepage "https://github.com/xiaotianxt/tg"
  version "3.1.2"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.1.2/tg-v3.1.2-darwin-arm64.tar.gz"
      sha256 "268d84b8a95d69ec1195c77c615291740e87d3e5059310f38f8c38df0a387365"
    else
      odie "tg provides prebuilt macOS releases for Apple Silicon only"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.1.2/tg-v3.1.2-linux-arm64.tar.gz"
      sha256 "25a3a5d12212953a26cf1ae6cd0166177630132ffc8853d143d10936bb0bf028"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.1.2/tg-v3.1.2-linux-x86_64.tar.gz"
      sha256 "c5c33b3d08f217d602725923ec1b1af1b7dce4247d5730e711d565c46a12bc0c"
    else
      odie "unsupported Linux architecture"
    end
  end

  depends_on "ffmpeg"
  depends_on "rust-" + "si" + "lk"

  def caveats
    <<~EOS
      `tg keys --method login` uses LLDB on macOS or GDB on Linux while you log out and back in once.
      Install Apple Command Line Tools on macOS, or GDB on Linux, when that mode is needed.
    EOS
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
