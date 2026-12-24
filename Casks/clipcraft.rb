cask "clipcraft" do
  version "0.24.0"
  sha256 "90325d4c8af3bc22341c41d97895753d7dc4512ff9672d71d2522b819990daae"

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

    Updating from 0.23.0 or earlier, macOS asks once more for Accessibility
    and keychain access, because 0.24.0 is the first release signed with a
    Developer ID and notarized.

    `brew uninstall --zap` also deletes your clipboard history and snippets.
  EOS
end
