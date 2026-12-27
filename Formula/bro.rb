class Bro < Formula
  desc "Local MCP server for browser automation"
  homepage "https://github.com/xiaotianxt/bro"
  version "2.7.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.7.0/bro-v2.7.0-aarch64-apple-darwin.tar.gz"
      sha256 "65ff2aa6d8fcdba883678c5a117a7de1d28d5743665d1242c7b406961d1e614c"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.7.0/bro-v2.7.0-x86_64-apple-darwin.tar.gz"
      sha256 "c16fb69b94c0cd91e8c5007a14b668f2999281b32652d6caebd755022f7ad679"
    else
      odie "unsupported macOS architecture"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.7.0/bro-v2.7.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "76edab9f6e1e59ecb8511eb06b7b62e05a6f34797bd61444ca352e5b14b4e53e"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.7.0/bro-v2.7.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ce72d3c6fa082778c38d0588519397fcb5c2b79c9b538e1b3f1554963e2bfb09"
    else
      odie "unsupported Linux architecture"
    end
  end

  head do
    url "https://github.com/xiaotianxt/bro.git", branch: "main"
    depends_on "go" => :build
  end

  resource "extension" do
    url "https://github.com/xiaotianxt/bro/releases/download/v2.7.0/bro-extension-v2.7.0.zip"
    sha256 "d5fcb952a2ed376225de6ab83b6079b28b15b50466ffbe15fb091f87469b2cd2"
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
