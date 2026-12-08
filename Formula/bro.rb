class Bro < Formula
  desc "Local MCP server for browser automation"
  homepage "https://github.com/xiaotianxt/bro"
  version "2.4.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.4.0/bro-v2.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "6e4976c0a8ba49b837f93f126b35e4ffc229ad92a6d3a6d901f8c9cb02af49f3"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.4.0/bro-v2.4.0-x86_64-apple-darwin.tar.gz"
      sha256 "84a0c0112e7e966664cb6527e105ea88be37b8ee6a3faee0b3e2fb84c99974b2"
    else
      odie "unsupported macOS architecture"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.4.0/bro-v2.4.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "80002833e6edf07dc11ff1e9b566c1f172d625b7adb0a9bda9c1f84220b59e37"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.4.0/bro-v2.4.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "bafc67d5007bfd976dd078396bd843d271203c5c5f9c8b9f752b8b91d41edfd7"
    else
      odie "unsupported Linux architecture"
    end
  end

  head do
    url "https://github.com/xiaotianxt/bro.git", branch: "main"
    depends_on "go" => :build
  end

  resource "extension" do
    url "https://github.com/xiaotianxt/bro/releases/download/v2.4.0/bro-extension-v2.4.0.zip"
    sha256 "63d692776585baa5cc7caabce09165fda2299e28c588a3032e9ab86b84cbd468"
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
