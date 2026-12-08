# frozen_string_literal: true

class Metanorma < Formula
  desc "Publishing standards for tomorrow, today"
  homepage "https://www.metanorma.org"

  url "https://github.com/metanorma/metanorma-cli/archive/refs/tags/v1.19.2.tar.gz"
  sha256 "b2bac116039e96b525b1b1bff1b198dc158089dddc34c052ef2263918156d6b9"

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
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.19.2/metanorma-darwin-arm64.tgz"
        sha256 "7ed0d620d70bd9002b1a56f70c005f9a2fea55dacadc30e0c1b5b389510fc626"
      end
    end

    on_intel do
      resource "packed-mn" do
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.19.2/metanorma-darwin-x86_64.tgz"
        sha256 "9c513d53b292247aad9f9dee3559a14ad9a811eca048578a45442ced9853cd5c"
      end
    end
  end

  on_linux do
    depends_on "libxslt"

    on_arm do
      resource "packed-mn" do
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.19.2/metanorma-linux-arm64.tgz"
        sha256 "b48adf4214bc4bcbdcb156fcec485a23f007a966c4569fb8769017104064edfb"
      end
    end

    on_intel do
      resource "packed-mn" do
        url "https://github.com/metanorma/packed-metanorma/releases/download/v1.19.2/metanorma-linux-x86_64.tgz"
        sha256 "b983b67890a61731c0f58269714c74ca0bb69bc3c3e3b5af06afb7a014fc6b4f"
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
