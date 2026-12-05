cask "mindslice-beta" do
  arch arm: "arm64", intel: "amd64"

  version "1.1.2"
  sha256 arm:   "9f54e86e6e0ac04c0beb425e81b5042a04f602c97e6f6a8034136327065c91c1",
         intel: "2c4ab9e430497143d1529e20dc6a0d183ac059d5d1bc68541bfa71c533af8fbb"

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
