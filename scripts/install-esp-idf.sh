#!/bin/sh

export IDF_PATH="/opt/esp/idf"
export IDF_TOOLS_PATH="/opt/esp"
export IDF_PYTHON_ENV_PATH="/opt/esp/python_env"

# ESP-IDF's own tools expect ESP_IDF_VERSION to be just "major.minor".
IDF_TAG="v${ESP_IDF_VERSION}"
export ESP_IDF_VERSION="$(echo "${ESP_IDF_VERSION}" | cut -d. -f1,2)"

# idf_tools.py expects a custom Python environment directory to already exist.
mkdir -p ${IDF_PYTHON_ENV_PATH} || exit 1
git clone --depth 1 --recursive --shallow-submodules -b ${IDF_TAG} https://github.com/espressif/esp-idf.git ${IDF_PATH} || exit 1

IDF_TOOLS="python3 ${IDF_PATH}/tools/idf_tools.py --non-interactive"
${IDF_TOOLS} install --targets=${ESP_IDF_TARGETS} required cmake qemu-xtensa qemu-riscv32 || exit 1
${IDF_TOOLS} install-python-env || exit 1
rm -rf ${IDF_TOOLS_PATH}/dist || exit 1

# Tools live in directories named after their version, which changes with every
# ESP-IDF release.  Link them from fixed locations so that the Dockerfile can put
# them on the PATH.
mkdir -p ${IDF_TOOLS_PATH}/current || exit 1
for tool in ${IDF_TOOLS_PATH}/tools/*/*; do
	ln -s "$tool" "${IDF_TOOLS_PATH}/current/$(basename "$(dirname "$tool")")" || exit 1
done

# Tab completion for idf.py is the one thing that only makes sense in .bashrc.
# Generate it once here, as doing so takes a moment.
PATH="${IDF_PYTHON_ENV_PATH}/bin:${IDF_PATH}/tools:$PATH"
env "_IDF.PY_COMPLETE=bash_source" idf.py > ${IDF_TOOLS_PATH}/idf-completion.bash
grep -q "complete " ${IDF_TOOLS_PATH}/idf-completion.bash || exit 1
echo "source ${IDF_TOOLS_PATH}/idf-completion.bash" >> /root/.bashrc
