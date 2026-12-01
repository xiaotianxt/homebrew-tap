class Tg < Formula
  desc "本地 Telegram 桌面聊天记录读取 CLI 工具"
  homepage "https://github.com/xiaotianxt/tg"
  version "3.1.3"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.1.3/tg-v3.1.3-darwin-arm64.tar.gz"
      sha256 "5b8b78884ad11b9968e01b84c66aad318a7b6160fb807d03b989179c5889ddc4"
    else
      odie "tg provides prebuilt macOS releases for Apple Silicon only"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.1.3/tg-v3.1.3-linux-arm64.tar.gz"
      sha256 "8d909e212e5b2b73bb2b86abea6eb965666b7a1ebd12f3c74ab25ea536bed41f"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/tg/releases/download/v3.1.3/tg-v3.1.3-linux-x86_64.tar.gz"
      sha256 "43f4866f6f0e1790c58fa18bd9744e1f757f2924d29be6914aa3ef0682799c9e"
    else
      odie "unsupported Linux architecture"
    end
  end

  depends_on "ffmpeg"
  depends_on "rust-" + "si" + "lk"

  def caveats
    <<~EOS
      `tg keys --method login` captures key material while you log out and back in once.
      It needs root. macOS uses dtrace (bundled with macOS), after an ad-hoc re-sign of
      the client; `--method lldb-login` is a slower fallback needing Apple Command Line
      Tools. Linux uses a kernel uprobe, which needs a mounted tracefs.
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
