cask "metanorma" do
  version "1.19.0"
  sha256 "2b33ef7ced1c0a1c33df649892f1f8a4c8e903c2c9917b5f21f09108eaba5126"

  # The pkg comes from the packed-metanorma v1.18.6 release.
  url "https://github.com/metanorma/packed-metanorma/releases/download/v1.19.0/metanorma-setup-#{version}-macos-arm64.pkg"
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
