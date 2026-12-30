class Refract < Formula
  desc "git log for public knowledge"
  homepage "https://zz-plant.github.io/refract/"
  version "0.16.3"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/zz-plant/refract/releases/download/v0.16.3/refract-darwin-arm64"
      sha256 "480f19799101e654187dadb83d4b3291e715318e2ed9debf8db8e62e24e16b3f"
    else
      url "https://github.com/zz-plant/refract/releases/download/v0.16.3/refract-darwin-x64"
      sha256 "538ac5a01c2bcb14a384a2b1b0afe8fa4f779c340e3b40b6e9b7f91c73f5ef53"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/zz-plant/refract/releases/download/v0.16.3/refract-linux-arm64"
      sha256 "05bcd5124a88992592410dc9d45c6da92d815848994145bb8a8e2453ab130c36"
    else
      url "https://github.com/zz-plant/refract/releases/download/v0.16.3/refract-linux-x64"
      sha256 "67ff8b43a4d63bf104371c53f9a46d2e29f6d0d1a6706c39017cb48d264b1fd2"
    end
  end

  def install
    bin.install Dir["refract-*"].first => "refract"
    chmod 0755, bin/"refract"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/refract --version")
    assert_match "Rivergate", shell_output("#{bin}/refract init --json")
  end
end
