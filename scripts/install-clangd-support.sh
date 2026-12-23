#!/bin/sh

# Espressif's clangd package only contains the binary, without the headers that
# are built in to clang (stddef.h etc.), so use Ubuntu's copy of the same version.
CLANGD_DIR="$(realpath /opt/esp/current/esp-clangd)/esp-clangd"
CLANG_MAJOR=$(${CLANGD_DIR}/bin/clangd --version | sed -n 's/.*version \([0-9]*\)\..*/\1/p' | head -n 1)

apt-get update || exit 1
apt-get install -y --no-install-recommends libclang-common-${CLANG_MAJOR}-dev || exit 1
apt-get clean || exit 1
rm -rf /var/lib/apt/lists/* || exit 1

ln -s /usr/lib/llvm-${CLANG_MAJOR}/lib ${CLANGD_DIR}/lib || exit 1
