class Refract < Formula
  desc "git log for public knowledge"
  homepage "https://zz-plant.github.io/refract/"
  version "0.16.1"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/zz-plant/refract/releases/download/v0.16.1/refract-darwin-arm64"
      sha256 "7862930c1c51d827689da13232fa3fd8597d4dd42b42cc2440fdb3f35dce6ef8"
    else
      url "https://github.com/zz-plant/refract/releases/download/v0.16.1/refract-darwin-x64"
      sha256 "ab51eea40f5a3ce5a6a3fe0dd9fe16629850a645d94e0aa02b068dd03ebb6e09"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/zz-plant/refract/releases/download/v0.16.1/refract-linux-arm64"
      sha256 "aafbddf8c0a69b216cefbe2123c460f8480a62b9866707412f31d8efa41958a5"
    else
      url "https://github.com/zz-plant/refract/releases/download/v0.16.1/refract-linux-x64"
      sha256 "ae20ab0827727d165c614cc888be969ee49c13c32e11244b4956254c03856da3"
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
