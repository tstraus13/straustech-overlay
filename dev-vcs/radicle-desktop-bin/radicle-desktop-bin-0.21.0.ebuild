# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop unpacker xdg

MY_PN="${PN%-bin}"

DESCRIPTION="Desktop app for the Radicle code collaboration network (binary)"
HOMEPAGE="https://radicle.network/desktop https://github.com/radicle-dev/radicle-gui"
SRC_URI="https://files.radicle.dev/releases/${MY_PN}/${PV}/${MY_PN}_${PV}_amd64.deb"
S="${WORKDIR}"

LICENSE="GPL-3"
# Statically linked crates and libgit2, Twemoji graphics, KaTeX fonts
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD-2 BSD Boost-1.0
	CC-BY-4.0 CC0-1.0 GPL-2-with-linking-exception ISC MIT MPL-2.0
	OFL-1.1 Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="mirror"

RDEPEND="
	!dev-vcs/radicle-desktop
	|| (
		>=dev-vcs/radicle-cli-bin-1.11
		>=dev-vcs/radicle-cli-1.11
	)
	dev-libs/glib:2
	dev-vcs/git
	net-libs/libsoup:3.0
	net-libs/webkit-gtk:4.1
	sys-apps/dbus
	>=sys-libs/glibc-2.39
	virtual/zlib
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/pango
	x11-misc/xdg-utils
"

QA_PREBUILT="usr/bin/radicle-desktop"

src_prepare() {
	default

	# Declaring the rad: scheme here keeps the app from registering its own
	# handler in ~/.local/share/applications
	sed -e "s/^Exec=${MY_PN}$/& %u/" \
		-e '$aMimeType=x-scheme-handler/rad;' \
		-i usr/share/applications/${MY_PN}.desktop || die
	grep -q '^Exec=.* %u$' usr/share/applications/${MY_PN}.desktop || die
}

src_install() {
	dobin usr/bin/${MY_PN}

	local size
	for size in 16 24 32 48 64 128 256 512; do
		doicon -s ${size} usr/share/icons/hicolor/${size}x${size}/apps/${MY_PN}.png
	done
	domenu usr/share/applications/${MY_PN}.desktop
}

pkg_postinst() {
	xdg_pkg_postinst

	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Radicle Desktop needs a running SSH agent, which holds your unlocked key."
		elog "Without one it stops with \"ssh agent not running\", also at the end of"
		elog "creating an identity (which is saved nevertheless)."
		elog
		elog "In Plasma, enable SSH_AGENT in"
		elog "${EROOT}/etc/xdg/plasma-workspace/env/10-agent-startup.sh"
		elog "and log in again. To try it once: ssh-agent radicle-desktop"
	fi
}
