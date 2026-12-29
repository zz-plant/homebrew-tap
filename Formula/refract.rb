class Refract < Formula
  desc "git log for public knowledge"
  homepage "https://zz-plant.github.io/refract/"
  version "0.16.2"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/zz-plant/refract/releases/download/v0.16.2/refract-darwin-arm64"
      sha256 "9e9f989d4baa0481e9515576274aeb5ac6078a690bfc12e64c0fa4bba5481470"
    else
      url "https://github.com/zz-plant/refract/releases/download/v0.16.2/refract-darwin-x64"
      sha256 "bdf26ace856bb1f77b29892f4b2bd2d2e80ff4c8377805fe2e44c0febd84b106"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/zz-plant/refract/releases/download/v0.16.2/refract-linux-arm64"
      sha256 "7414f034617b914a2630b10c19c57e1d55453733d7fc249f9f5238dec3c48d65"
    else
      url "https://github.com/zz-plant/refract/releases/download/v0.16.2/refract-linux-x64"
      sha256 "717aa902bcba5a7c16976a55a1ab1d8a0f698f10a03165cf1ecb2aa174e22b64"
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
