.DEFAULT_GOAL := help

.PHONY: help all build install clean update-upstream

help:
	@echo "ravn-webapps-arch Maintainer Commands:"
	@echo "  make all             - Clean, update from upstream, build and install in one pass"
	@echo "  make build           - Build package with makepkg"
	@echo "  make install         - Build and install locally (makepkg -si)"
	@echo "  make update-upstream - Check and update PKGBUILD from upstream"
	@echo "  make clean           - Clean build artifacts"

all: clean update-upstream build install

build:
	makepkg -s --noconfirm

install:
	makepkg -si --noconfirm

update-upstream:
	scripts/check_upstream.sh
	scripts/update_package.sh
	makepkg --printsrcinfo > .SRCINFO

clean:
	rm -rf src pkg *.tar.gz *.pkg.tar.zst
