class Bro < Formula
  desc "Local MCP server for browser automation"
  homepage "https://github.com/xiaotianxt/bro"
  version "2.6.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.6.0/bro-v2.6.0-aarch64-apple-darwin.tar.gz"
      sha256 "fb7fea6e67a31a6f7b7432319d6fd4459ace4056bcaf5c87e7efdf94f73bef37"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.6.0/bro-v2.6.0-x86_64-apple-darwin.tar.gz"
      sha256 "f0e6b12b0380786acb3391a4e9cb101d6864e4902d0e4d621b9da41b742f304b"
    else
      odie "unsupported macOS architecture"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.6.0/bro-v2.6.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "362f0e7cf009e0e11128d7da40e1994c6d6b781ba8fa182962226ba66c88d899"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.6.0/bro-v2.6.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c80b59065d6dada1b8f53c1182bca947165b20d81cd00064533c87a8f00c3966"
    else
      odie "unsupported Linux architecture"
    end
  end

  head do
    url "https://github.com/xiaotianxt/bro.git", branch: "main"
    depends_on "go" => :build
  end

  resource "extension" do
    url "https://github.com/xiaotianxt/bro/releases/download/v2.6.0/bro-extension-v2.6.0.zip"
    sha256 "0244c9bb64c3503f31049ef65cda3a4f52678a997ec15bbc06568488f3c0f3f5"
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
