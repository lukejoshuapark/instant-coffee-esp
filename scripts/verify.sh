#!/bin/sh

# Runs in the final image using only its baked-in environment.

# Everything export.sh would add to the PATH must already be on it.  This fails
# if a new version of ESP-IDF adds, renames or moves a tool.
EXPORTS=$(python3 ${IDF_PATH}/tools/idf_tools.py export --format key-value) || exit 1
ACTUAL=$(echo "$PATH" | tr ':' '\n' | xargs -r realpath -mq)
for dir in $(echo "$EXPORTS" | sed -n 's/^PATH=//p' | tr ':' '\n' | grep -v '^\$PATH$'); do
	if ! echo "$ACTUAL" | grep -qxF "$(realpath -m "$dir")"; then
		echo "verify: $dir is missing from the PATH in the Dockerfile"
		exit 1
	fi
done

# Likewise for the other variables.  ESP_IDF_VERSION is only exported if the
# current value is wrong.
if echo "$EXPORTS" | grep "^ESP_IDF_VERSION="; then
	echo "verify: ESP_IDF_VERSION in the Dockerfile should be the value above"
	exit 1
fi
for name in OPENOCD_SCRIPTS ESP_ROM_ELF_DIR; do
	dir=$(printenv $name)
	if [ ! -d "$dir" ]; then
		echo "verify: $name points at $dir, which does not exist"
		exit 1
	fi
done

# Build for one Xtensa and one RISC-V chip, and check that clangd can parse both.
export IDF_CCACHE_ENABLE=0
cp -r ${IDF_PATH}/examples/get-started/hello_world /tmp/hello_world || exit 1
cd /tmp/hello_world || exit 1
for target in esp32 esp32c3; do
	idf.py -B build-$target -D SDKCONFIG=build-$target/sdkconfig -D IDF_TARGET=$target build || exit 1
	clangd --check=main/hello_world_main.c --compile-commands-dir=build-$target "--query-driver=**" || exit 1
done
