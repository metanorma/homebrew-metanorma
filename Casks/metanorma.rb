cask "metanorma" do
  version "1.19.2"
  sha256 "76b4960b894f003b86da7334a1d5c076b9add0c7fee6c899d5375b1a02a4ced6"

  # The pkg comes from the packed-metanorma v1.18.6 release.
  url "https://github.com/metanorma/packed-metanorma/releases/download/v1.19.2-2/metanorma-setup-#{version}-macos-arm64.pkg"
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
