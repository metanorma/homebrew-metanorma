# frozen_string_literal: true

class Metanorma < Formula
  desc "Publishing standards for tomorrow, today"
  homepage "https://www.metanorma.org"

  url "https://github.com/metanorma/metanorma-cli/archive/refs/tags/v1.19.0.tar.gz"
  sha256 "d4110c6e5102da8854ab72e8283c6f6d8249ca770775d36cf389b54c6ac1e31d"

  license "BSD-2-Clause"
  revision 1

  depends_on "gflags"
  depends_on "git"
  depends_on "graphviz"
  depends_on "openjdk"
  depends_on "xml2rfc" # required by 'metanorma-ietf' gem

  on_macos do
    on_arm do
      resource "packed-mn" do
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.19.0/metanorma-darwin-arm64.tgz"
        sha256 "f3a111bf8f548e008df951cb3ae0db7da18c25da368f158b3d1811880b1793aa"
      end
    end

    on_intel do
      resource "packed-mn" do
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.19.0/metanorma-darwin-x86_64.tgz"
        sha256 "5c80ad7b6e78501609bc229d3bbcfecc65549bf124b9c5c3e8c65b1b58e45ab6"
      end
    end
  end

  on_linux do
    depends_on "libxslt"

    on_arm do
      resource "packed-mn" do
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.19.0/metanorma-linux-arm64.tgz"
        sha256 "0bd1eb396ea120254cb9643b792e48c508ac5692f8474cb94df0faa7b92e294c"
      end
    end

    on_intel do
      resource "packed-mn" do
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.19.0/metanorma-linux-x86_64.tgz"
        sha256 "3d040c18ad381cf6f44e54f360671744409dedae9a9784889ef89b6654f4121a"
      end
    end
  end

  def install
    platform = if OS.mac?
      Hardware::CPU.arm? ? "darwin-arm64" : "darwin-x86_64"
    elsif OS.linux?
      Hardware::CPU.arm? ? "linux-arm64" : "linux-x86_64"
    end

    resource("packed-mn").stage do
      bin.install "metanorma-#{platform}"
    end

    if OS.linux?
      ENV.prepend_path "PATH", formula_opt_bin("libxslt").to_s
      ENV.prepend_path "PATH", formula_opt_bin("libxml2").to_s
    end

    (bin / "metanorma").write_env_script(
      bin / "metanorma-#{platform}",
      JAVA_HOME: Language::Java.java_home("1.8+"),
      PATH:      [libexec/"bin", "$PATH"].join(":"),
    )
  end

  test do
    test_doc = <<~ADOC
      = Document title
      Author
      :docfile: test.adoc
      :nodoc:
      :novalid:
      :no-isobib:
    ADOC

    (testpath / "test-iso.adoc").write(test_doc)
    # Compile only the asserted outputs: the default output set includes pdf,
    # which goes through mn2pdf/java and can exceed brew test's per-command
    # timeout on a loaded CI runner.
    system bin / "metanorma", "--type", "iso", "--extensions", "xml,html",
           testpath / "test-iso.adoc", "--agree-to-terms"
    assert_path_exists testpath / "test-iso.xml"
    assert_path_exists testpath / "test-iso.html"

    # (testpath / "test-csa.adoc").write(test_doc)
    # system bin / "metanorma", "--type", "csa", testpath / "test-csa.adoc",
    #        "--agree-to-terms"
    # assert_predicate testpath / "test-csa.pdf", :exist?
    # assert_predicate testpath / "test-csa.html", :exist?
  end
end
