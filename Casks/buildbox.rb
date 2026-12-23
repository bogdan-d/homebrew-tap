cask "buildbox" do
  arch intel: "x86_64"
  os linux: "linux"

  version "1.4.32"
  sha256 "37d39502cd7b4bddc06cfce21383d36ac1e44497c44028ac4ca44c0ab852d0b7"

  url "https://gitlab.com/BuildGrid/buildbox/buildbox-integration/-/releases/#{version}/downloads/buildbox-x86_64-linux-gnu.tgz"
  name "Buildbox"
  desc "Set of tools for remote worker build execution"
  homepage "https://gitlab.com/BuildGrid/buildbox"

  livecheck do
    url "https://gitlab.com/BuildGrid/buildbox/buildbox-integration/-/releases/permalink/latest"
    regex(%r{/releases/v?(\d+(?:\.\d+)+)$}i)
    strategy :header_match
  end

  depends_on arch: :x86_64
  depends_on :linux

  # Binaries from the tgz
  binary "buildbox-casd"
  binary "buildbox-fuse"
  binary "buildbox-run"
  binary "buildbox-run-bubblewrap"
end
