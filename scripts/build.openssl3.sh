#!/bin/sh -e

OPENSSL_VERSION="3.0.16"

mkdir -p deps
mkdir -p deps/include
mkdir -p deps/lib

mkdir -p build && cd build

wget https://github.com/openssl/openssl/releases/download/openssl-${OPENSSL_VERSION}/openssl-${OPENSSL_VERSION}.tar.gz -O openssl-${OPENSSL_VERSION}.tar.gz
rm -rf openssl-${OPENSSL_VERSION}
tar -xzf openssl-${OPENSSL_VERSION}.tar.gz

cd openssl-${OPENSSL_VERSION}
OPTS='-no-shared -no-asm -no-zlib -no-comp -no-dgram -no-filenames -no-cms'
if [ -n "$CROSS_COMPILE" ]; then
    case "$CROSS_COMPILE" in
        x86_64-freebsd-*) OSSL_TARGET=BSD-generic64 ;;
        *)                OSSL_TARGET=linux-aarch64 ;;
    esac
    env -u CC -u CXX -u AR -u RANLIB -u STRIP ./Configure "$OSSL_TARGET" --cross-compile-prefix="$CROSS_COMPILE" $OPTS
elif [ "$(uname -s)" = "Darwin" ]; then
    # On macOS, ./config follows the host OpenSSL sees and can still produce arm64
    # static libs under Rosetta when the app is built for x86_64. Use explicit
    # Configure targets when XMRIG_MACOSX_DEP_ARCH is set (CI) or infer from uname.
    DEP_ARCH="${XMRIG_MACOSX_DEP_ARCH:-}"
    if [ -z "$DEP_ARCH" ]; then
        DEP_ARCH=$(uname -m)
    fi
    case "$DEP_ARCH" in
        x86_64|amd64)
            ./Configure darwin64-x86_64-cc $OPTS
            ;;
        arm64|aarch64)
            ./Configure darwin64-arm64-cc $OPTS
            ;;
        *)
            ./config $OPTS
            ;;
    esac
else
    ./config $OPTS
fi

make -j$(nproc || sysctl -n hw.ncpu || sysctl -n hw.logicalcpu) build_libs
cp -fr include ../../deps
cp libcrypto.a ../../deps/lib
cp libssl.a ../../deps/lib
cd ..
