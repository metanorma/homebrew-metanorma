cask "metanorma" do
  version "1.18.9"
  sha256 "8893c87140c6d531aa22e66b26f559d24709c14acfe0d50c27f08140333b7cac"

  # The pkg comes from the packed-metanorma v1.18.6 release.
  url "https://github.com/metanorma/packed-metanorma/releases/download/v1.18.9-2/metanorma-setup-#{version}-macos-arm64.pkg"
  name "Metanorma"
  desc "Publishing standards for tomorrow, today"
  homepage "https://www.metanorma.org/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on :macos

  pkg "metanorma-setup-#{version}-macos-arm64.pkg"

  uninstall pkgutil: "org.metanorma.metanorma.pkg",
            delete:  [
              "/etc/paths.d/metanorma",
              "/opt/metanorma",
            ]

  # No zap stanza: ~/.tebako is the shared tebako store and may serve
  # other tebako-managed tools on the machine.
end
