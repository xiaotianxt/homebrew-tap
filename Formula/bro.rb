class Bro < Formula
  desc "Local MCP server for browser automation"
  homepage "https://github.com/xiaotianxt/bro"
  version "2.8.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.8.0/bro-v2.8.0-aarch64-apple-darwin.tar.gz"
      sha256 "8e715035e8295d9565a4dccca0519f38a4bc33b41f417fe946549e51d974c6bc"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.8.0/bro-v2.8.0-x86_64-apple-darwin.tar.gz"
      sha256 "4039dcee2265321882d17f55e02b2de6fdb0e331f862aa8d236296c5525c12a9"
    else
      odie "unsupported macOS architecture"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.8.0/bro-v2.8.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "5ff1e4ee5889b3b206ccb3a602d41e1ee7caa72b0a6d6998f79c41c2e2c2d6d6"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.8.0/bro-v2.8.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "6e8132b3a9ba9306d52dd4f0ccef5fcc40f55777f6e2771f47ed1dbb358d9f0e"
    else
      odie "unsupported Linux architecture"
    end
  end

  head do
    url "https://github.com/xiaotianxt/bro.git", branch: "main"
    depends_on "go" => :build
  end

  resource "extension" do
    url "https://github.com/xiaotianxt/bro/releases/download/v2.8.0/bro-extension-v2.8.0.zip"
    sha256 "bf167ad2bc75b1742eb39175ad365fd01e2ac75819a9031fa95e9cb81b33d0ce"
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
