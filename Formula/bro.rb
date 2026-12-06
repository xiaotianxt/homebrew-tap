class Bro < Formula
  desc "Local MCP server for browser automation"
  homepage "https://github.com/xiaotianxt/bro"
  version "2.3.2"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.3.2/bro-v2.3.2-aarch64-apple-darwin.tar.gz"
      sha256 "5d89a0ae36081496261c06f346081daf94de00cd6c05b08db09afa7f53155b4c"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.3.2/bro-v2.3.2-x86_64-apple-darwin.tar.gz"
      sha256 "3206ab5bfc2d547dd66c8f9b53734b7e9a07f5e86203277a87b8b2e9523e3bd8"
    else
      odie "unsupported macOS architecture"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.3.2/bro-v2.3.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "4e6ecba20e0c313955238ac7d348cdc88d54b033fdd0a99013f47b2665fbd419"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.3.2/bro-v2.3.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "424c8ffbb51f111e00962042460309f40a1163e7234f41c55cd3212f9a5bc915"
    else
      odie "unsupported Linux architecture"
    end
  end

  head do
    url "https://github.com/xiaotianxt/bro.git", branch: "main"
    depends_on "go" => :build
  end

  resource "extension" do
    url "https://github.com/xiaotianxt/bro/releases/download/v2.3.2/bro-extension-v2.3.2.zip"
    sha256 "fbb7cfe35e50e10bfa7458f5c29d32e7d685f91b3485bc918b18a9400ed4ed33"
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
