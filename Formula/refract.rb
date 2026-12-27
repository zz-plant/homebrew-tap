class Refract < Formula
  desc "git log for public knowledge"
  homepage "https://zz-plant.github.io/refract/"
  version "0.15.0"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/zz-plant/refract/releases/download/v0.15.0/refract-darwin-arm64"
      sha256 "d393b20430858c1a53157aed94664aea7bd92db285012a77c2be6458f36f671d"
    else
      url "https://github.com/zz-plant/refract/releases/download/v0.15.0/refract-darwin-x64"
      sha256 "d8da857f04ef14db5e5533d35100b75ac82c2717a01a1f9cbeafe15538364855"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/zz-plant/refract/releases/download/v0.15.0/refract-linux-arm64"
      sha256 "4911fe5a731fa3b42a793a162533193e1b539f3416093debfd88933a2997868f"
    else
      url "https://github.com/zz-plant/refract/releases/download/v0.15.0/refract-linux-x64"
      sha256 "9f047c057686fd69de1cc53ef5d4ba2a08f76fdb982775962d4f54afa4eb858f"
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
