class Tg < Formula
  desc "本地 Telegram 桌面聊天记录读取 CLI 工具"
  homepage "https://github.com/xiaotianxt/tg"
  version "3.1.1"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.1.1/tg-v3.1.1-darwin-arm64.tar.gz"
      sha256 "dea00e093437c88d0cf7f4390e4857e34e8524e6cd1268c30a050196cb213aa8"
    else
      odie "tg provides prebuilt macOS releases for Apple Silicon only"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.1.1/tg-v3.1.1-linux-arm64.tar.gz"
      sha256 "95602739749a99684297c21197a9d2ce9a861e0fa4188ff6e4012758de19dcdc"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.1.1/tg-v3.1.1-linux-x86_64.tar.gz"
      sha256 "e09cd74a9136bca5059e8048600d518f336be4ed6e584ebf4ab16812e6865930"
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
