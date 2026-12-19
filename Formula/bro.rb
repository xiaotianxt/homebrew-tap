class Bro < Formula
  desc "Local MCP server for browser automation"
  homepage "https://github.com/xiaotianxt/bro"
  version "2.5.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.5.0/bro-v2.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "b2d6e1dfa448074bebc69b954794b4f7e1ae27be144f82f20483882791c4cae5"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.5.0/bro-v2.5.0-x86_64-apple-darwin.tar.gz"
      sha256 "9b7d30bfde45f5bd357093c6f85e1322c5719797c1d0f2caea31663dbc34d1c9"
    else
      odie "unsupported macOS architecture"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.5.0/bro-v2.5.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "45ae7e59bd090e775b1e51f744043fa9fe05f59449a4dd6179e2211c02f87a38"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.5.0/bro-v2.5.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "14b696978b7530fb30bead2b7a984c573b0112228fa7409201c1cdc6b5def8e3"
    else
      odie "unsupported Linux architecture"
    end
  end

  head do
    url "https://github.com/xiaotianxt/bro.git", branch: "main"
    depends_on "go" => :build
  end

  resource "extension" do
    url "https://github.com/xiaotianxt/bro/releases/download/v2.5.0/bro-extension-v2.5.0.zip"
    sha256 "6b6a4744233d622a4233180c4d3c1c052ef713718c1e1ce3a93ffcf75ee99a8b"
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
