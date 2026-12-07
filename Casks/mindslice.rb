require "json"
require "pathname"

cask "mindslice" do
  version '1.1.9'
  on_macos do
    on_intel do
      sha256 'c113d0bed49967537352c6d250f7be321b3e6e789dc6dac0ba8a277059d16c8c'
      url 'https://github.com/mindsliceai/mindslice-releases/releases/download/v1.1.9/mindslice-macos_amd64.tar.gz'
    end
    on_arm do
      sha256 'd5c17cf9acdc09df484eaf3e5fc196a13dad82f0d4016c6e75f06fde6d568b7d'
      url 'https://github.com/mindsliceai/mindslice-releases/releases/download/v1.1.9/mindslice-macos_arm64.tar.gz'
    end
    app "Mindslice.app", target: "~/Applications/Mindslice.app"
    binary "Mindslice.app/Contents/MacOS/mindslice"
    postflight_steps do
      run "/usr/bin/xattr",
          args:           ["-w", "ai.mindslice.experimental.homebrew-prefix", "{{HOMEBREW_PREFIX}}",
                           "{{staged_path}}/Mindslice.app"],
          writable_paths: ["Applications/Mindslice.app"],
          writable_base:  :home
    end
  end

  on_linux do
    on_intel do
      sha256 '0aa45b964f049149068736d3293ab0b201e78fecbea170f312aa3a898fba5f94'
      url 'https://github.com/mindsliceai/mindslice-releases/releases/download/v1.1.9/mindslice-linux-native_amd64.tar.gz'
    end
    on_arm do
      sha256 'a18119c146876aab796cacd163a7371a42c40b9956712ff8bd069f37eed2f163'
      url 'https://github.com/mindsliceai/mindslice-releases/releases/download/v1.1.9/mindslice-linux-native_arm64.tar.gz'
    end
    depends_on formula: "mindslice-service"
    prefix = HOMEBREW_PREFIX.to_s
    home = Dir.home
    unless Pathname.new(prefix).absolute? && Pathname.new(prefix).cleanpath.to_s == prefix &&
           prefix.valid_encoding? && !prefix.match?(/[[:cntrl:]]/)
      raise "Invalid Homebrew prefix"
    end
    unless Pathname.new(home).absolute? && home.valid_encoding? &&
           !home.match?(/[[:cntrl:]]|\{\{[A-Za-z_][\w.]*\}\}/)
      raise "Unsupported home directory"
    end
    hint = JSON.generate({ schemaVersion: 1, owner: "mindslice-homebrew-cask",
                           homebrewPrefix: prefix }).gsub(/\{\{([A-Za-z_][\w.]*)\}\}/) do |token|
      token.gsub("{", '\u007b').gsub("}", '\u007d')
    end
    raise "Homebrew prefix hint is too large" if hint.bytesize > 4096
    desktop = "#{home}/Applications/Mindslice/bin/mindslice-desktop"
    icon = "#{home}/Applications/Mindslice/share/icons/hicolor/256x256/apps/ai.mindslice.desktop.png"
    string_value = ->(value) { value.gsub("\\") { "\\\\" } }
    exec_value = ->(value) do
      '"' + value.gsub(/[\\"\x60$%]/) { |char| char == "%" ? "%%" : (char == "\\" ? "\\" * 4 : "\\" * 2 + char) } + '"'
    end
    entry = ["[Desktop Entry]", "Type=Application", "Name=Mindslice Desktop",
             "Exec=#{exec_value.call(desktop)} --about", "TryExec=#{string_value.call(desktop)}",
             "Icon=#{string_value.call(icon)}", "Terminal=false", "Categories=Utility;", ""].join("\n")
    menu_dir = File.expand_path(ENV.fetch("HOMEBREW_XDG_DATA_HOME", "~/.local/share"))
    preflight_steps do
      write_file "Mindslice/.mindslice-homebrew-prefix.json", hint, base: :staged_path
      write_file "ai.mindslice.desktop.desktop", entry, base: :staged_path
    end
    artifact "Mindslice", target: "~/Applications/Mindslice"
    artifact "ai.mindslice.desktop.desktop", target: "#{menu_dir}/applications/ai.mindslice.desktop.desktop"
    binary "Mindslice/bin/mindslice"
  end

  name "Mindslice"
  desc "Mindslice desktop, CLI, and local service"
  homepage "https://mindslice.ai/"

  caveats <<~EOS
    Use the coordinated command from Mindslice Desktop's update check.
    For a bare brew upgrade, stop the service and quit the desktop first.
    Do not install alongside a beta cask or direct download.
    macOS apps are ad-hoc signed, not Apple-notarized. See:
      https://www.mindslice.ai/docs/download-security
    Linux requires GTK 4 and WebKitGTK 6.0.
  EOS
end
