#!/usr/bin/env python3
"""Refresh the formulas from the latest Refract release and Ambit npm package."""

from __future__ import annotations

import base64
import hashlib
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

API = "https://api.github.com/repos/zz-plant/refract/releases/latest"
AMBIT = "https://registry.npmjs.org/ambit-cli/latest"
ASSETS = {
    "darwin-arm64": "refract-darwin-arm64",
    "darwin-x64": "refract-darwin-x64",
    "linux-arm64": "refract-linux-arm64",
    "linux-x64": "refract-linux-x64",
}


def fetch(url: str) -> bytes:
    headers = {"User-Agent": "zz-plant-homebrew-tap"}
    token = os.environ.get("GH_TOKEN")
    if url.startswith("https://api.github.com/"):
        headers["Accept"] = "application/vnd.github+json"
    # GitHub's token goes to GitHub only, never to npm.
    if token and url.startswith(("https://api.github.com/", "https://github.com/")):
        headers["Authorization"] = f"Bearer {token}"
    request = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read()


def write(name: str, formula: str, version: str) -> None:
    path = Path(f"Formula/{name}.rb")
    if path.read_text() == formula:
        print(f"{name} already at {version}")
        return
    path.write_text(formula)
    print(f"Updated {path} to {version}")


def update_refract() -> None:
    release = json.loads(fetch(API))
    version = release["tag_name"].removeprefix("v")
    assets = {asset["name"]: asset["browser_download_url"] for asset in release["assets"]}
    missing = [name for name in [*ASSETS.values(), "SHA256SUMS"] if name not in assets]
    if missing:
        raise SystemExit(f"release v{version} is missing assets: {', '.join(missing)}")
    sums = {}
    for line in fetch(assets["SHA256SUMS"]).decode().splitlines():
        parts = line.split()
        if len(parts) == 2:
            sums[parts[1]] = parts[0]
    for name in ASSETS.values():
        if name not in sums:
            raise SystemExit(f"SHA256SUMS is missing {name}")

    def block(key: str, url: str) -> str:
        return (
            f'      url "{url}"\n'
            f'      sha256 "{sums[ASSETS[key]]}"'
        )

    formula = f'''class Refract < Formula
  desc "git log for public knowledge"
  homepage "https://zz-plant.github.io/refract/"
  version "{version}"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
{block("darwin-arm64", assets["refract-darwin-arm64"])}
    else
{block("darwin-x64", assets["refract-darwin-x64"])}
    end
  end

  on_linux do
    if Hardware::CPU.arm?
{block("linux-arm64", assets["refract-linux-arm64"])}
    else
{block("linux-x64", assets["refract-linux-x64"])}
    end
  end

  def install
    bin.install Dir["refract-*"].first => "refract"
    chmod 0755, bin/"refract"
  end

  test do
    assert_match version.to_s, shell_output("#{{bin}}/refract --version")
    assert_match "Rivergate", shell_output("#{{bin}}/refract init --json")
  end
end
'''
    write("refract", formula, version)


def update_ambit() -> None:
    package = json.loads(fetch(AMBIT))
    version = package["version"]
    # The npm tarball, not GitHub's source tarball: it has the built page that
    # `ambit web` serves.
    url = f"https://registry.npmjs.org/ambit-cli/-/ambit-cli-{version}.tgz"
    if not re.fullmatch(r"\d+\.\d+\.\d+", version) or package["dist"]["tarball"] != url:
        raise SystemExit(f"unexpected ambit-cli package on npm: {version}")
    tarball = fetch(url)
    digest = base64.b64encode(hashlib.sha512(tarball).digest()).decode()
    if f"sha512-{digest}" not in package["dist"]["integrity"].split():
        raise SystemExit(f"ambit-cli {version} does not match npm's checksum")
    sha256 = hashlib.sha256(tarball).hexdigest()

    formula = f'''class Ambit < Formula
  desc "What you, your agents, and your machines can jointly do, and where time goes"
  homepage "https://github.com/zz-plant/ambit"
  url "{url}"
  sha256 "{sha256}"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{{libexec}}/bin/*"]
    # The command's old name, kept for anyone who still types it.
    bin.install_symlink libexec/"bin/ambit" => "tt"
  end

  test do
    system bin/"ambit", "--help"
  end
end
'''
    write("ambit", formula, version)


def main() -> None:
    # One project's trouble should not hold back the other's update.
    failed = False
    for update in (update_refract, update_ambit):
        try:
            update()
        except (OSError, KeyError, ValueError, SystemExit) as error:
            print(f"{update.__name__} failed: {error}", file=sys.stderr)
            failed = True
    if failed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
