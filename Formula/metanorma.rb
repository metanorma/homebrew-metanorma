# frozen_string_literal: true

class Metanorma < Formula
  desc "Publishing standards for tomorrow, today"
  homepage "https://www.metanorma.org"

  url "https://github.com/metanorma/metanorma-cli/archive/refs/tags/v1.18.9.tar.gz"
  sha256 "3e82bb6a2ce430762f3e486f0a63290144d5b1d1368e4f9211601747662954ee"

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
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.18.9-2/metanorma-darwin-arm64.tgz"
        sha256 "f07c606ef4c95ef95e37062ad9723939ca5b70878a17fbb3d2843d22835be8ed"
      end
    end

    on_intel do
      resource "packed-mn" do
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.18.9-2/metanorma-darwin-x86_64.tgz"
        sha256 "99df05ca1ad753731bcc9749c81f3bba39498af1fcc265fe1e8f45592dd47bf7"
      end
    end
  end

  on_linux do
    depends_on "libxslt"

    on_arm do
      resource "packed-mn" do
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.18.9-2/metanorma-linux-arm64.tgz"
        sha256 "45ddeec769779ebfc4760075ddc0407d47f1a3107cc4673063be1c9a9d0628af"
      end
    end

    on_intel do
      resource "packed-mn" do
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.18.9-2/metanorma-linux-x86_64.tgz"
        sha256 "5c8622ec446736e4a06e80e8d85757f338b89c5a314048fd62686fbd9de802fc"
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
