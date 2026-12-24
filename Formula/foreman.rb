class Foreman < Formula
  desc "Run coding agents as one planner and many isolated executors on herdr"
  homepage "https://github.com/GenaroSalomone/foreman"
  url "https://github.com/GenaroSalomone/foreman/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "9273c2d5a930a391f2a17b805927d3a14596eed5661cf44ecb7e829b1680b599"
  license "MIT"

  depends_on "herdr"

  uses_from_macos "python"

  # hw-core and the invokers, built by setup/build-core --pack and attached to the release: no Go to install
  on_macos do
    on_arm do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.1.0/hw-core-darwin-arm64.tar.gz"
        sha256 "b1ee10571d72598b39290d15bb84f4ad45363e3dc8fc09f5f6c8a6c6779a6a13"
      end
    end
    on_intel do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.1.0/hw-core-darwin-amd64.tar.gz"
        sha256 "739809139f6a95183cca58292dd4e1349ee3caddf31cbd959970205dc7618065"
      end
    end
  end
  on_linux do
    on_arm do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.1.0/hw-core-linux-arm64.tar.gz"
        sha256 "094f8052bfd1b304ae9791b7294b8dfe616eed4768ffd3ffe0b6a59355f42b31"
      end
    end
    on_intel do
      resource "hw-core" do
        url "https://github.com/GenaroSalomone/foreman/releases/download/v2.1.0/hw-core-linux-amd64.tar.gz"
        sha256 "f7212934eea73e3a31a3ac4b0a941db7a7a847c792a8e5a4a5920456d201ed3d"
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
