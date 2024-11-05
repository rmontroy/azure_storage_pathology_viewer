#!/bin/bash

USAGE=$(cat <<-END
This script expects that the 'bookworm-backports' suite is listed 
in the main debian repository in /etc/apt/sources.list.d/, e.g.:
    Suites: bookworm bookworm-updates bookworm-backports
END
)
if ! grep -q "bookworm-backports" /etc/apt/sources.list.d/*; then
    echo $USAGE
    exit 1
fi

BASE_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" && pwd )
PACKAGE_DIR=${BASE_DIR}/src/.python_packages/lib/site-packages
mkdir -p $PACKAGE_DIR
export PYTHONPATH=$PACKAGE_DIR

# Install Pillow-SIMD and dependencies
sudo apt-get update
sudo apt-get install -y liblcms2-dev
mkdir -p ${BASE_DIR}/src/lib
cp /usr/lib/x86_64-linux-gnu/liblcms2.so.2 ${BASE_DIR}/src/lib/
CC="cc -mavx2" LDFLAGS="-Wl,-rpath,/home/site/wwwroot/lib" \
    pip install --target $PACKAGE_DIR -C lcms=enable --no-cache-dir \
    pillow-simd~=9.5.0.post2

# Install Azure SDK for C++
sudo apt-get update
sudo apt-get install -y cmake/bookworm-backports
git clone https://github.com/microsoft/vcpkg.git ${HOME}/vcpkg
${HOME}/vcpkg/bootstrap-vcpkg.sh
CMAKE_CXX_VISIBILITY_PRESET=hidden CMAKE_VISIBILITY_INLINES_HIDDEN=ON \
    ${HOME}/vcpkg/vcpkg install azure-identity-cpp azure-storage-blobs-cpp

# Build and install modified OpenSlide and dependencies
sudo apt-get update
sudo apt-get install -y meson/bookworm-backports cmake/bookworm-backports nasm
git clone -b remote-tiff --single-branch --depth=1 \
    https://github.com/rmontroy/openslide.git ${HOME}/openslide
meson setup ${HOME}/openslide/build ${HOME}/openslide \
    --cmake-prefix-path=${HOME}/vcpkg/installed/x64-linux \
    --buildtype=release --auto-features=disabled -Db_lto=true
meson compile -C ${HOME}/openslide/build
# Use openslide-bin install b/c it's easier
pip install --target $PACKAGE_DIR openslide-bin
cp ${HOME}/openslide/build/src/libopenslide.so.1 ${PACKAGE_DIR}/openslide_bin
pip install --target $PACKAGE_DIR openslide-python --no-deps
