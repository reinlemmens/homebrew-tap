class Quadsilicon < Formula
  desc "User-space driver for the Roland QUAD-CAPTURE (UA-55) on Apple Silicon"
  homepage "https://github.com/reinlemmens/quadsilicon-driver"
  url "https://github.com/reinlemmens/quadsilicon-driver/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "267dbdbe0b01ea006e7ef9ce1fa862e7ebd4fd6eb6ff3e13fab69615f9d89e3e"
  license "Apache-2.0"
  head "https://github.com/reinlemmens/quadsilicon-driver.git", branch: "main"

  bottle do
    root_url "https://github.com/reinlemmens/homebrew-tap/releases/download/quadsilicon-0.1.0"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8e5e6f70b8e3459b814691f49e72a75793e044fef9bc43816bc92208c30220a5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "1a5368fa29de67cbb3339bc34ba45733ca353a71e0dfa0385eaa8b88a7a7179d"
  end

  depends_on "libusb" => :build
  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    system "make", "all", "LIBUSB_PREFIX=#{formula_opt_prefix("libusb")}"
    bin.install "build/quadctl"
    (libexec/"build").install "build/quadsilicond", "build/QuadSilicon.driver",
                              "build/QuadSilicon MIDI.plugin", "build/QuadSilicon.app"
    (libexec/"packaging").install "packaging/install.sh", "packaging/uninstall.sh",
                                  "packaging/com.quadsilicon.daemon.plist"
    %w[install uninstall].each do |action|
      (bin/"quadsilicon-#{action}").write <<~SH
        #!/bin/sh
        exec "#{opt_libexec}/packaging/#{action}.sh" "$@"
      SH
    end
  end

  def caveats
    <<~EOS
      To finish, install the Core Audio plug-in, MIDI driver, helper daemon and
      QuadSilicon.app system-wide (asks for your password):
        sudo quadsilicon-install
      Run it again after every `brew upgrade quadsilicon`.
      To remove: sudo quadsilicon-uninstall, then brew uninstall quadsilicon.
    EOS
  end

  test do
    assert_match "usage: quadctl", shell_output("#{bin}/quadctl 2>&1", 2)
    assert_path_exists libexec/"build/QuadSilicon.driver/Contents/MacOS/QuadSilicon"
    system "codesign", "--verify", libexec/"build/QuadSilicon.app"
  end
end
