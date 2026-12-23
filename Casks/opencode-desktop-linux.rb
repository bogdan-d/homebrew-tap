cask "opencode-desktop-linux" do
  os linux: "linux"

  version "2.6.7"
  sha256 "75c506b5c0b7c4058bd2238703a6cf38b8541fb9c5e82a147a1ecbf27252d874"

  url "https://github.com/anomalyco/opencode/releases/download/v#{version}/opencode-desktop-linux-x86_64.rpm"
  name "OpenCode"
  desc "Open source AI coding agent desktop client"
  homepage "https://opencode.ai/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :x86_64
  depends_on formula: "cpio"
  depends_on formula: "rpm2cpio"
  depends_on :linux

  binary "usr/bin/opencode", target: "opencode-desktop"
  binary "usr/share/opencode/opencode-cli"
  artifact "usr/share/icons/hicolor/32x32/apps/opencode.png",
           target: "#{Dir.home}/.local/share/icons/hicolor/32x32/apps/opencode.png"
  artifact "usr/share/icons/hicolor/128x128/apps/opencode.png",
           target: "#{Dir.home}/.local/share/icons/hicolor/128x128/apps/opencode.png"
  artifact "usr/share/icons/hicolor/512x512/apps/opencode.png",
           target: "#{Dir.home}/.local/share/icons/hicolor/512x512/apps/opencode.png"
  artifact "usr/share/applications/ai.opencode.desktop.desktop",
           target: "#{Dir.home}/.local/share/applications/ai.opencode.desktop.desktop"

  preflight_steps do
    run "{{HOMEBREW_PREFIX}}/opt/rpm2cpio/bin/rpm2cpio",
        args: ["{{staged_path}}/opencode-desktop-linux-x86_64.rpm"], stdout_path: "opencode-desktop.cpio"
    run "{{HOMEBREW_PREFIX}}/opt/cpio/bin/cpio",
        args: ["-idm", "--quiet"], stdin_path: "opencode-desktop.cpio", chdir: "{{staged_path}}"
    remove "opencode-desktop.cpio"
    inreplace "usr/share/applications/ai.opencode.desktop.desktop", /^Exec=.*/,
              "Exec={{HOMEBREW_PREFIX}}/bin/opencode-desktop %U"
  end

  zap trash: [
    "~/.cache/ai.opencode.desktop",
    "~/.cache/rune-opencode.stable",
    "~/.config/ai.opencode.desktop",
    "~/.config/rune-opencode.stable",
    "~/.local/share/ai.opencode.desktop",
    "~/.local/share/rune-opencode.stable",
    "~/.local/state/rune-opencode.stable",
  ]
end
