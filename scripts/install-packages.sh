#!/bin/sh

# build-essential, git, python3 etc. already come from instant-coffee.  libbsd is
# for the "linux" target; glib, pixman, sdl2 and slirp are for QEMU.
apt-get update || exit 1
apt-get install -y \
	bison \
	ccache \
	dfu-util \
	flex \
	gperf \
	libbsd-dev \
	libffi-dev \
	libglib2.0-0t64 \
	libpixman-1-0 \
	libsdl2-2.0-0 \
	libslirp0 \
	libssl-dev \
	libusb-1.0-0 \
	ninja-build || exit 1
apt-get clean || exit 1
rm -rf /var/lib/apt/lists/* || exit 1
