#!/bin/sh -e

ZLIB_VERSION="1.3.1"

mkdir -p deps
mkdir -p deps/include
mkdir -p deps/lib

mkdir -p build && cd build

# zlib.net hangs from time to time; the github tag tarball is the fallback
wget https://zlib.net/fossils/zlib-${ZLIB_VERSION}.tar.gz -O zlib-${ZLIB_VERSION}.tar.gz ||
wget https://github.com/madler/zlib/archive/refs/tags/v${ZLIB_VERSION}.tar.gz -O zlib-${ZLIB_VERSION}.tar.gz
rm -rf zlib-${ZLIB_VERSION}
tar -xzf zlib-${ZLIB_VERSION}.tar.gz

cd zlib-${ZLIB_VERSION}
if [ -n "$CROSS_COMPILE" ]; then
    CC="${CROSS_COMPILE}cc" AR="${CROSS_COMPILE}ar" RANLIB="${CROSS_COMPILE}ranlib" ./configure --static
else
    ./configure --static
fi
make -j$(nproc || sysctl -n hw.ncpu || sysctl -n hw.logicalcpu)
cp -fr zlib.h zconf.h ../../deps/include
cp libz.a ../../deps/lib
cd ..
