class Ambit < Formula
  desc "What you, your agents, and your machines can jointly do, and where time goes"
  homepage "https://github.com/zz-plant/ambit"
  url "https://registry.npmjs.org/ambit-cli/-/ambit-cli-0.7.1.tgz"
  sha256 "40d72639317534bd4f44e59f4d520f307f7fb878e197f15f89a0c00e2f29bfcc"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]
    # The command's old name, kept for anyone who still types it.
    bin.install_symlink libexec/"bin/ambit" => "tt"
  end

  test do
    system bin/"ambit", "--help"
  end
end
