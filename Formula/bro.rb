class Bro < Formula
  desc "Local MCP server for browser automation"
  homepage "https://github.com/xiaotianxt/bro"
  version "2.4.1"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.4.1/bro-v2.4.1-aarch64-apple-darwin.tar.gz"
      sha256 "851ec88fa87a5def1605beaa887747357a80847e0f6075279ea850f0d22dfbc7"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.4.1/bro-v2.4.1-x86_64-apple-darwin.tar.gz"
      sha256 "a975c1f1519b6570664595650c08fd0b5cdc9ac532afe805874ca0f34d914198"
    else
      odie "unsupported macOS architecture"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.4.1/bro-v2.4.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "a8590d18bec7809460fe786a9b01a4b61c75620c9b8d1e86e6146ff5c07bfeab"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.4.1/bro-v2.4.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "58bc88589541925406962ab0962cfa86f1c7eeee52fc84217610c2b1603f7775"
    else
      odie "unsupported Linux architecture"
    end
  end

  head do
    url "https://github.com/xiaotianxt/bro.git", branch: "main"
    depends_on "go" => :build
  end

  resource "extension" do
    url "https://github.com/xiaotianxt/bro/releases/download/v2.4.1/bro-extension-v2.4.1.zip"
    sha256 "467b6add108d0ea58dc137564e1e7d3e0c268ce34cdc72c461c69d10567425f9"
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
