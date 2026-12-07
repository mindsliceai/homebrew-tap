class MindsliceService < Formula
  desc "Service definition for the Mindslice Homebrew cask"
  homepage "https://mindslice.ai/"
  url "https://github.com/mindsliceai/mindslice-releases/releases/download/v1.1.9/mindslice-linux-native_amd64.tar.gz"
  version "1.0.0"
  sha256 "0aa45b964f049149068736d3293ab0b201e78fecbea170f312aa3a898fba5f94"
  depends_on :linux

  def install
    pkgshare.install "README.md"
  end

  service do
    run [HOMEBREW_PREFIX/"bin/mindslice", "service", "run"]
    keep_alive successful_exit: false
    restart_delay 10
    environment_variables PATH: std_service_path_env,
                          XDG_CONFIG_HOME: ENV.fetch("XDG_CONFIG_HOME", "#{Dir.home}/.config")
    log_path var/"log/mindslice.log"
    error_log_path var/"log/mindslice.log"
  end
end
