class LimaDriverAc < Formula
  desc "Lima driver that runs instances as Apple containers (vmType: ac)"
  homepage "https://github.com/soylent-io/lima-driver-ac"
  url "https://github.com/soylent-io/lima-driver-ac/archive/refs/tags/v0.1.4.tar.gz"
  sha256 "2382ee90bb4326d19f80279218fb90ba13df5891e50f8fce2436e5b23655d572"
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
