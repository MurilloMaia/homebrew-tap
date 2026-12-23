cask "clipcraft" do
  version "0.23.0"
  sha256 "9cd0fc993a567b18363ae58898d4bcd4dc4107fcf56ac942288495b318434aee"

  url "https://github.com/MurilloMaia/clipcraft/releases/download/v#{version}/ClipCraft_#{version}_universal.dmg"
  name "ClipCraft"
  desc "Private, keyboard-first clipboard manager"
  homepage "https://murillomaia.github.io/clipcraft/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on :macos

  app "ClipCraft.app"
  binary "#{appdir}/ClipCraft.app/Contents/MacOS/clipcraft-cli"

  uninstall launchctl: "ClipCraft",
            quit:      "io.github.murillomaia.clipcraft"

  zap trash: [
    "~/Library/Application Support/ClipCraft",
    "~/Library/LaunchAgents/ClipCraft.plist",
  ]

  caveats <<~EOS
    ClipCraft asks for Accessibility access the first time it pastes for you.

    Versions up to 0.23.0 are signed with the project's own certificate and
    are not notarized, so macOS may block their first start. If it does, open
    System Settings > Privacy & Security and choose "Open Anyway":
      https://github.com/MurilloMaia/clipcraft/blob/main/docs/release/macos-signing.md

    `brew uninstall --zap` also deletes your clipboard history and snippets.
  EOS
end
