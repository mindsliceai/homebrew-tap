cask "mindslice-beta" do
  arch arm: "arm64", intel: "amd64"

  version "1.0.0"
  sha256 arm:   "3f435542fe8b52a215a77b38123334c8c92cef5526be5941ec1ce93123e4e890",
         intel: "2f0b3ebc3457305262dbbee85f44f454bd07a2f45a6e6e248b9ae635c286d22e"

  url "https://github.com/mindsliceai/mindslice-releases/releases/download/v#{version}/mindslice-macos_#{arch}.tar.gz"
  name "Mindslice Beta"
  desc "Experimental Mindslice desktop app, CLI, and local service"
  homepage "https://www.mindslice.ai/"

  depends_on :macos

  app "Mindslice.app", target: "~/Applications/Mindslice.app"
  binary "#{Dir.home}/Applications/Mindslice.app/Contents/MacOS/mindslice"

  caveats <<~EOS
    This experimental build shares its app and CLI paths with other Mindslice
    installations. Do not install it alongside the stable formula, another
    cask, or a direct download. Installation and channel switching are not
    yet validated.

    The app is ad-hoc signed, not Apple-notarized. See:
      https://www.mindslice.ai/docs/download-security
  EOS
end
