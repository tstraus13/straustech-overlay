# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit shell-completion systemd toolchain-funcs

MY_P="radicle-${PV}-x86_64-unknown-linux-musl"

DESCRIPTION="Peer-to-peer code collaboration on Git: rad CLI, node, remote helper (binary)"
HOMEPAGE="https://radicle.dev/ https://radicle.network/cli"
SRC_URI="https://files.radicle.dev/releases/${PV}/${MY_P}.tar.xz"
S="${WORKDIR}/${MY_P}"

LICENSE="|| ( Apache-2.0 MIT )"
# Statically linked crates and libgit2
LICENSE+="
	Apache-2.0 BSD GPL-2-with-linking-exception MIT MIT-0 MPL-2.0
	Unicode-3.0 Unlicense ZLIB
"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="mirror"

RDEPEND="
	!dev-vcs/radicle-cli
	>=dev-vcs/git-2.47
	virtual/openssh
"

QA_PREBUILT="usr/bin/*"

src_compile() {
	if ! tc-is-cross-compiler; then
		local shell
		for shell in bash fish zsh; do
			bin/rad completion ${shell} > "${T}/rad.${shell}" || die
		done
	fi
}

src_install() {
	dobin bin/{git-remote-rad,rad,radicle-node}
	doman man/man1/*.1

	if ! tc-is-cross-compiler; then
		newbashcomp "${T}/rad.bash" rad
		newfishcomp "${T}/rad.fish" rad.fish
		newzshcomp "${T}/rad.zsh" _rad
	fi

	systemd_douserunit "${FILESDIR}/radicle-node.service"
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Create your identity with 'rad auth', then start the node with"
		elog "'rad node start' (or 'systemctl --user enable --now radicle-node')."
		elog
		elog "If the key has a passphrase, the systemd user service needs it as the"
		elog "credential 'dev.radicle.node.passphrase', see LoadCredentialEncrypted="
		elog "in systemd.exec(5). 'rad node start' asks for it instead."
	fi
}
