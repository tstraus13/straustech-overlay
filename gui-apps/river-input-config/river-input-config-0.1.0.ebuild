# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson

DESCRIPTION="Set libinput options (touchpad click method, tap, scrolling, ...) on river 0.5+"
HOMEPAGE="https://github.com/tstraus13/river-input-config"
SRC_URI="https://github.com/tstraus13/river-input-config/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="dev-libs/wayland"
# The tool talks to river's input protocols at run time.
RDEPEND="
	${DEPEND}
	>=gui-wm/river-0.5.0
"
# river installs the protocol XML files (river-protocols.pc).
BDEPEND="
	>=gui-wm/river-0.5.0
	dev-util/wayland-scanner
	virtual/pkgconfig
"

DOCS=( README.md )
