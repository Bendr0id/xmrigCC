#!/bin/sh -e

UV_VERSION="1.53.0"

mkdir -p deps
mkdir -p deps/include
mkdir -p deps/lib

mkdir -p build && cd build

wget https://dist.libuv.org/dist/v${UV_VERSION}/libuv-v${UV_VERSION}.tar.gz -O v${UV_VERSION}.tar.gz
rm -rf libuv-v${UV_VERSION}
tar -xzf v${UV_VERSION}.tar.gz

cd libuv-v${UV_VERSION}
[ -f configure ] || sh autogen.sh
./configure ${CROSS_HOST:+--host=$CROSS_HOST} --disable-shared
make -j$(nproc || sysctl -n hw.ncpu || sysctl -n hw.logicalcpu)
cp -fr include ../../deps
cp .libs/libuv.a ../../deps/lib
cd ..
