class Bro < Formula
  desc "Local MCP server for browser automation"
  homepage "https://github.com/xiaotianxt/bro"
  version "2.5.1"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.5.1/bro-v2.5.1-aarch64-apple-darwin.tar.gz"
      sha256 "3facb0c65a044d325aa2eb1e069908705d42f7621d266e511ab7b6958f871b25"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.5.1/bro-v2.5.1-x86_64-apple-darwin.tar.gz"
      sha256 "9019c66ff9b18400768c84c9cfda8854d7153aacd1be2c0a13b66a3be167ac5e"
    else
      odie "unsupported macOS architecture"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.5.1/bro-v2.5.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "37baff1dde1d05304a63eecf0c77117601193453528011938d5abe43a1e3a967"
    elsif Hardware::CPU.intel?
      url "https://github.com/xiaotianxt/bro/releases/download/v2.5.1/bro-v2.5.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c0c0c1b624623991f8cac7ea546d52b5d2564627a7e6c7b883ca966daa366119"
    else
      odie "unsupported Linux architecture"
    end
  end

  head do
    url "https://github.com/xiaotianxt/bro.git", branch: "main"
    depends_on "go" => :build
  end

  resource "extension" do
    url "https://github.com/xiaotianxt/bro/releases/download/v2.5.1/bro-extension-v2.5.1.zip"
    sha256 "7dd1b219bd4943023182bf007646a750fbf525d0c347a70f0d7ddbb402412790"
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
