class Foreman < Formula
  desc "Run coding agents as one planner and many isolated executors on herdr"
  homepage "https://github.com/GenaroSalomone/foreman"
  url "https://github.com/GenaroSalomone/foreman/archive/refs/tags/v2.6.2.tar.gz"
  sha256 "31be90d41f42d96ad418c9a14b07441854e4f3806c32565262a35a5192d5a65a"
  license "MIT"

  depends_on "herdr"

  uses_from_macos "python"

  # hw-core, built by setup/build-core --pack and attached to the release: no Go to install
  on_macos do
    on_arm do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.6.2/hw-core-darwin-arm64.tar.gz"
        sha256 "c925a6518def85b75ecebaef22b1a5856c6fc67dcef659527a65f1fe0183ecc6"
      end
    end
    on_intel do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.6.2/hw-core-darwin-amd64.tar.gz"
        sha256 "58c4255fae1a806ef14bb2093fd2cc390aec54bee37b04978e06cdf62a6c8656"
      end
    end
  end
  on_linux do
    on_arm do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.6.2/hw-core-linux-arm64.tar.gz"
        sha256 "e40549edc2e9e6cbd9811d4937afaf0fcfea04a385a1f9f09329e6c54ac312cd"
      end
    end
    on_intel do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.6.2/hw-core-linux-amd64.tar.gz"
        sha256 "d0f9b7f6f799706ce9c1df91e157b5b49493b050f7b41dfc41f3554142af3d5b"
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
