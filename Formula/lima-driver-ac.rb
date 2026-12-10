class LimaDriverAc < Formula
  desc "Lima driver that runs instances as Apple containers (vmType: ac)"
  homepage "https://github.com/soylent-io/lima-driver-ac"
  url "https://github.com/soylent-io/lima-driver-ac/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "49c0525a077719b081a39da3767056b61422c4572e3aa1a90948beb615468c3d"
  license "Apache-2.0"

  depends_on "go" => :build
  depends_on "lima"
  depends_on :macos

  def install
    system "go", "build",
           *std_go_args(ldflags: "-s -w -X main.version=v#{version}", output: lib/"lima/lima-driver-ac"),
           "./cmd/lima-driver-ac"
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
    assert_match '"ac"', shell_output("#{formula_opt_bin("lima")}/limactl info")
  end
end
