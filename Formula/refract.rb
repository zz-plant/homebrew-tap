class Refract < Formula
  desc "git log for public knowledge"
  homepage "https://zz-plant.github.io/refract/"
  version "0.16.0"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/zz-plant/refract/releases/download/v0.16.0/refract-darwin-arm64"
      sha256 "c415e67f0e69426b444210339f9ed30fc55c422d163c7e2f40d3a0dffa474309"
    else
      url "https://github.com/zz-plant/refract/releases/download/v0.16.0/refract-darwin-x64"
      sha256 "95750419bd34d27263825cabb278fa9886838ff964fdc93e0c62b7e25815ddc9"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/zz-plant/refract/releases/download/v0.16.0/refract-linux-arm64"
      sha256 "c5bfed6f42d17cd861b8881a3ab409049b8c8a6eddadbe7152118c4bdce4d64f"
    else
      url "https://github.com/zz-plant/refract/releases/download/v0.16.0/refract-linux-x64"
      sha256 "9af10d61147b0d0c98a18e4d2c57f809a67dc26cec4bedaab1a993e066d0f65f"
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
