# Start with instant-coffee.
ARG INSTANT_COFFEE_VERSION=0.12.0
FROM ghcr.io/lukejoshuapark/instant-coffee:${INSTANT_COFFEE_VERSION} AS build
ARG TARGETARCH

ARG ESP_IDF_VERSION=6.1.1
ARG ESP_IDF_TARGETS=all

# Install packages.
COPY ./scripts/install-packages.sh ./
RUN chmod u+x ./install-packages.sh && ./install-packages.sh && rm ./install-packages.sh

# Install ESP-IDF.
COPY ./scripts/install-esp-idf.sh ./
RUN chmod u+x ./install-esp-idf.sh && ./install-esp-idf.sh && rm ./install-esp-idf.sh

# Make clangd understand ESP-IDF projects.
COPY ./scripts/clangd.yaml /root/.config/clangd/config.yaml
COPY ./scripts/install-clangd-support.sh ./
RUN chmod u+x ./install-clangd-support.sh && ./install-clangd-support.sh && rm ./install-clangd-support.sh

# Squash everything together.
FROM scratch
COPY --from=build / /
ENV HOME="/root"

# This is everything that ESP-IDF's export.sh would set.  Having it here rather
# than in .bashrc makes the toolchain available to every process, not just
# interactive shells.  /opt/esp/current holds version-independent symlinks to the
# installed tools (see install-esp-idf.sh).
ENV IDF_PATH="/opt/esp/idf"
ENV ESP_IDF_VERSION="6.1"
ENV IDF_TOOLS_PATH="/opt/esp"
ENV IDF_PYTHON_ENV_PATH="/opt/esp/python_env"
ENV IDF_PYTHON_CHECK_CONSTRAINTS="no"
ENV IDF_CCACHE_ENABLE="1"
ENV OPENOCD_SCRIPTS="/opt/esp/current/openocd-esp32/openocd-esp32/share/openocd/scripts"
ENV ESP_ROM_ELF_DIR="/opt/esp/current/esp-rom-elfs/"
ENV ESP_PATH="/opt/esp/python_env/bin:/opt/esp/idf/tools:/opt/esp/current/cmake/bin:/opt/esp/current/xtensa-esp-elf/xtensa-esp-elf/bin:/opt/esp/current/riscv32-esp-elf/riscv32-esp-elf/bin:/opt/esp/current/esp32ulp-elf/esp32ulp-elf/bin:/opt/esp/current/xtensa-esp-elf-gdb/xtensa-esp-elf-gdb/bin:/opt/esp/current/riscv32-esp-elf-gdb/riscv32-esp-elf-gdb/bin:/opt/esp/current/openocd-esp32/openocd-esp32/bin:/opt/esp/current/esp-clangd/esp-clangd/bin:/opt/esp/current/qemu-xtensa/qemu/bin:/opt/esp/current/qemu-riscv32/qemu/bin"

ENV PATH="$ESP_PATH:/root/.local/bin:/root/.cargo/bin:/root/go/bin:/usr/local/go/bin:/usr/local/node/bin:$PATH"
ENV GOROOT="/usr/local/go"
ENV GOPATH="/root/go"

# Check the environment above against what ESP-IDF expects, and build a project.
RUN --mount=type=bind,source=scripts/verify.sh,target=/mnt/verify.sh --mount=type=tmpfs,target=/tmp sh /mnt/verify.sh
