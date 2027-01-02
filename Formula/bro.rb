class Bro < Formula
  desc "Local MCP server for browser automation"
  homepage "https://github.com/xiaotianxt/bro"
  version "2.8.1"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.8.1/bro-v2.8.1-aarch64-apple-darwin.tar.gz"
      sha256 "c7baddaab1d770c0fc23a74889a3ec02ffb94b6bda54cf50729d23bca3ce80f0"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.8.1/bro-v2.8.1-x86_64-apple-darwin.tar.gz"
      sha256 "53ce2159906917e8ad6a2ccd66734698fee9bb569b4fbea13b748aba561c3e8e"
    else
      odie "unsupported macOS architecture"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.8.1/bro-v2.8.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "1198d22cfbbd22447961a5c030faf01a9f414324cae7ce5f14bd1a13cfd35049"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.8.1/bro-v2.8.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b1dcd337ccd77fbd51da154c57378582abeffb1a1c306893162c6e6128b05d27"
    else
      odie "unsupported Linux architecture"
    end
  end

  head do
    url "https://github.com/xiaotianxt/bro.git", branch: "main"
    depends_on "go" => :build
  end

  resource "extension" do
    url "https://github.com/xiaotianxt/bro/releases/download/v2.8.1/bro-extension-v2.8.1.zip"
    sha256 "785c82b908bf636b28abd733b637233fedcb407572db36b64bb621c3923c7117"
  end

  def install
    if build.head?
      system "go", "build", *std_go_args(output: bin/"bro"), "./cmd/bro"
    else
      bin.install "bro"
    end

    resource("extension").stage do
      (share/"bro/extension").install Dir["*"]
    end
  end

  def caveats
    <<~EOS
      Finish setting up bro (background service, browser extension, MCP clients):
        bro setup
      Run it again after upgrading; it restarts the service on the new version.
    EOS
  end

  service do
    run [opt_bin/"bro", "serve"]
    keep_alive true
    log_path var/"log/bro.log"
    error_log_path var/"log/bro.err.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bro --version")
    assert_predicate share/"bro/extension/manifest.json", :exist?
  end
end
