#!/bin/sh
# Downloads a Zippity release, verifies it against the release's SHA256SUMS
# and installs its helper binary into ~/bin, plus the 7zz link Zippity needs.
# The plugin itself comes from `ya pkg` (see ~/dotfiles/yazi/README.md), so
# only bin/zippity is taken from the release.
#
# Usage: zippity-install.sh [vX.Y.Z]
#   With no argument, installs the latest release.
set -eu

repo="hawkff/zippity"
bindir="$HOME/bin"   # On PATH via zsh (00-init.zsh) and Hyprland (hyprland.lua).

case "$(uname -s)-$(uname -m)" in
	Linux-x86_64) target="x86_64-unknown-linux-musl" ;;
	Darwin-arm64) target="aarch64-apple-darwin" ;;
	*) echo "Zippity has no release build for $(uname -s) $(uname -m)." >&2; exit 1 ;;
esac

if [ $# -gt 0 ]; then
	tag="$1"
else
	# /releases/latest redirects to /releases/tag/<tag>; avoids the rate-limited API.
	latest_url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$repo/releases/latest")"
	tag="${latest_url##*/}"
fi
case "$tag" in
	v[0-9]*) ;;
	*) echo "'$tag' is not a release tag (expected vX.Y.Z)." >&2; exit 1 ;;
esac

installed="$(command -v zippity >/dev/null 2>&1 && zippity --version 2>/dev/null || true)"
if [ "$installed" = "zippity ${tag#v}" ]; then
	echo "zippity ${tag#v} is already installed."
else
	tmp="$(mktemp -d)"
	trap 'rm -rf "$tmp"' EXIT
	tarball="zippity-$tag-$target.tar.gz"
	base="https://github.com/$repo/releases/download/$tag"

	echo "Downloading $tarball"
	curl -fsSL -o "$tmp/$tarball" "$base/$tarball"
	curl -fsSL -o "$tmp/SHA256SUMS" "$base/SHA256SUMS"

	(
		cd "$tmp"
		if command -v sha256sum >/dev/null 2>&1; then
			sha256sum -c --ignore-missing SHA256SUMS
		else
			grep " \*\{0,1\}$tarball\$" SHA256SUMS | shasum -a 256 -c
		fi
	)

	tar -xzf "$tmp/$tarball" -C "$tmp"
	mkdir -p "$bindir"
	install -m 755 "$tmp"/zippity-"$tag"*/bin/zippity "$bindir/zippity"
	echo "Installed $bindir/zippity ($tag)"
fi

# Zippity runs only a program named 7zz. Arch's 7zip package installs it as
# 7z; Homebrew's sevenzip already provides 7zz.
if command -v 7zz >/dev/null 2>&1; then
	:
elif command -v 7z >/dev/null 2>&1; then
	ln -sf "$(command -v 7z)" "$bindir/7zz"
	echo "Linked $bindir/7zz -> $(command -v 7z)"
else
	echo "Warning: no 7zz or 7z found. Install 7-Zip (Arch: 7zip, Homebrew: sevenzip)." >&2
fi
