#!/usr/bin/env python3
"""Refresh Formula/refract.rb from the latest Refract release."""

from __future__ import annotations

import json
import os
import re
import urllib.request
from pathlib import Path

API = "https://api.github.com/repos/zz-plant/refract/releases/latest"
ASSETS = {
    "darwin-arm64": "refract-darwin-arm64",
    "darwin-x64": "refract-darwin-x64",
    "linux-arm64": "refract-linux-arm64",
    "linux-x64": "refract-linux-x64",
}


def fetch(url: str) -> bytes:
    headers = {"User-Agent": "refract-homebrew-tap", "Accept": "application/vnd.github+json"}
    token = os.environ.get("GH_TOKEN")
    if token:
        headers["Authorization"] = f"Bearer {token}"
    request = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read()


def main() -> None:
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
    path = Path("Formula/refract.rb")
    if path.read_text() == formula:
        print(f"Formula already at {version}")
        return
    path.write_text(formula)
    print(f"Updated Formula/refract.rb to {version}")


if __name__ == "__main__":
    main()
