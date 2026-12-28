class Foreman < Formula
  desc "Run coding agents as one planner and many isolated executors on herdr"
  homepage "https://github.com/GenaroSalomone/foreman"
  url "https://github.com/GenaroSalomone/foreman/archive/refs/tags/v2.6.1.tar.gz"
  sha256 "4fb0975d8ee0b15d20caed5b7529fe2042618b239c5f3cbf7ad42f5e21d051ae"
  license "MIT"

  depends_on "herdr"

  uses_from_macos "python"

  # hw-core, built by setup/build-core --pack and attached to the release: no Go to install
  on_macos do
    on_arm do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.6.1/hw-core-darwin-arm64.tar.gz"
        sha256 "745a7758759603fa043b1900c8f768011f1ce319a4bbef77ce387c95b508422b"
      end
    end
    on_intel do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.6.1/hw-core-darwin-amd64.tar.gz"
        sha256 "637f8d991b33b2514b706e3b7c78607f2e874125522eac48e11e6288defe0f95"
      end
    end
  end
  on_linux do
    on_arm do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.6.1/hw-core-linux-arm64.tar.gz"
        sha256 "e3869da8c9cf17178192d132b1250a070d8b2bea05fd38513d9ab0a91bba96f8"
      end
    end
    on_intel do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.6.1/hw-core-linux-amd64.tar.gz"
        sha256 "37dff4cf2666756be89c0b5413da90a4ae52e1a576de30fbbd1ed0faf9e217c4"
      end
    end
  end

  def install
    libexec.install Dir["*"]
    # install.sh finds it in core/dist/<os>-<arch>/ beside itself and checks it against the SHA256SUMS there
    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "amd64"
    dist = libexec/"core/dist/#{os}-#{arch}"
    resource("hw-core").stage { dist.install Dir["*"] }
    # `foreman-sh` is the 0.9.x name. A 0.9.x installer runs `brew upgrade foreman-sh`, then
    # `foreman-sh upgrade`, and stops if that command is gone: it stays so the handover to this
    # release completes. It is not a `foreman` executable.
    %w[foreman-setup foreman-sh].each do |cmd|
      (bin/cmd).write_env_script libexec/"install.sh",
        FOREMAN_VERSION:     "v#{version}",
        FOREMAN_INSTALL_CMD: "foreman-setup"
    end
  end

  def caveats
    <<~EOS
      foreman is installed; your brain is not. Create it, with a demo lane and a first dry run:
        foreman-setup init

      Claude Code is required and is a cask, so this formula cannot depend on it.
      Install it, and the recommended engram and fzf, with:
        foreman-setup --with-recommended

      To upgrade, run `foreman-setup upgrade --brain ~/brain`: the brain keeps its own
      copy of the mechanism, and this refreshes it with the flags you installed with.
    EOS
  end

  test do
    assert_match "install.sh v#{version}", shell_output("#{bin}/foreman-setup --version")
    assert_match "--with-recommended", shell_output("#{bin}/foreman-setup --help")
  end
end
