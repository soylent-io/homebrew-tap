class LimaDriverAc < Formula
  desc "Lima driver that runs instances as Apple containers (vmType: ac)"
  homepage "https://github.com/soylent-io/lima-driver-ac"
  url "https://github.com/soylent-io/lima-driver-ac/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "186f2252ca0d79833177ada37e1ab365c72adc7a029da3b61b8f867e88519da2"
  license "Apache-2.0"

  depends_on "go" => :build
  depends_on "lima"
  depends_on :macos

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w -X main.version=v#{version}",
                                       output: lib/"lima/lima-driver-ac"), "./cmd/lima-driver-ac"
    (share/"lima/templates").install Dir["templates/*.yaml"]
    doc.install "docs/ac.md"
  end

  def caveats
    <<~EOS
      The driver runs `container`: Apple's on Apple silicon
      (https://github.com/apple/container), soylent-io/container on Intel
      (https://github.com/soylent-io/container).
        limactl start template:ac
    EOS
  end

  test do
    assert_equal "lima-driver-ac v#{version}", shell_output("#{lib}/lima/lima-driver-ac --version").strip
    ENV["LIMA_HOME"] = testpath/"lima"
    ENV["LIMA_DRIVERS_PATH"] = lib/"lima"
    assert_match '"ac"', shell_output("#{Formula["lima"].opt_bin}/limactl info")
  end
end
