cask "mindslice-beta" do
  arch arm: "arm64", intel: "amd64"

  version "1.1.6"
  sha256 arm:   "0bd2cf08efc35ecaaeae7743cc9bd70eb5c724599273a91fef30096ace08b83f",
         intel: "a18cdc8bc70feecef9da45a1d59bab84aa4388096f5f783958494f047af44e4a"

  url "https://github.com/mindsliceai/mindslice-releases/releases/download/v#{version}/mindslice-macos_#{arch}.tar.gz"
  name "Mindslice Beta"
  desc "Experimental Mindslice desktop app, CLI, and local service"
  homepage "https://www.mindslice.ai/"

  depends_on :macos

  app "Mindslice.app", target: "~/Applications/Mindslice.app"
  binary "Mindslice.app/Contents/MacOS/mindslice"

  postflight_steps do
    run "/usr/bin/xattr",
        args:           ["-w", "ai.mindslice.experimental.homebrew-prefix", "{{HOMEBREW_PREFIX}}",
                         "{{staged_path}}/Mindslice.app"],
        writable_paths: ["Applications/Mindslice.app"],
        writable_base:  :home
  end

  caveats <<~EOS
    Use the coordinated command from Mindslice Desktop's update check for
    upgrades that quit and restore the desktop and service. Keep that terminal
    open until verification completes. For a bare brew upgrade, stop the service
    and quit the desktop first; it does not run Mindslice's upgrade coordinator.
    This experimental build shares its app and CLI paths with other Mindslice
    installations. Do not install it alongside the stable formula, another
    cask, or a direct download. Installation and channel switching are not
    yet validated.

    The app is ad-hoc signed, not Apple-notarized. If you trust the download
    and see an unidentified-developer warning, you can remove quarantine and
    open the app with:
      xattr -dr com.apple.quarantine "$HOME/Applications/Mindslice.app"
      open "$HOME/Applications/Mindslice.app"
    This bypasses Gatekeeper's quarantine check; it does not verify the
    publisher. Do not bypass malware or damaged-app warnings. See:
      https://www.mindslice.ai/docs/download-security
  EOS
end
