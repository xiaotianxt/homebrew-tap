class Bro < Formula
  desc "Local MCP server for browser automation"
  homepage "https://github.com/xiaotianxt/bro"
  version "2.6.1"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.6.1/bro-v2.6.1-aarch64-apple-darwin.tar.gz"
      sha256 "1aa1c5a066fa2a0478a4bc02ff4af692609ff725a70a927564d94de0feb8424f"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.6.1/bro-v2.6.1-x86_64-apple-darwin.tar.gz"
      sha256 "2d0d913676222b3eb5ec4f7c3a98127d540a0c680da8ee5018a769e038987404"
    else
      odie "unsupported macOS architecture"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.6.1/bro-v2.6.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "cc70af9dcd985c4c58c2557c6d1ba67c7e06b9543f9ca973bf3d039b29fe2495"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.6.1/bro-v2.6.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a5faae3776296afedf117bc8eb7ef2a7a685bb2cb658fae9731325bcdc84cdbb"
    else
      odie "unsupported Linux architecture"
    end
  end

  head do
    url "https://github.com/xiaotianxt/bro.git", branch: "main"
    depends_on "go" => :build
  end

  resource "extension" do
    url "https://github.com/xiaotianxt/bro/releases/download/v2.6.1/bro-extension-v2.6.1.zip"
    sha256 "9025c3f54329bcb0dccbc882f469e6d5cc07736957312c312116ca6a22234b4d"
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
