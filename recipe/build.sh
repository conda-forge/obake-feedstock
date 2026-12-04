#!/usr/bin/env bash

if [[ "$target_platform" == osx-* ]]; then
    export ENABLE_BACKTRACE=no
    # The bundled Catch checks __cpp_lib_uncaught_exceptions before any std
    # header is included, so with libc++ it falls back to std::uncaught_exception(),
    # which recent libc++ no longer provides in C++20 mode.
    export CXXFLAGS="$CXXFLAGS -DCATCH_CONFIG_CPP17_UNCAUGHT_EXCEPTIONS"
else
    LDFLAGS="-lrt ${LDFLAGS}"
    export ENABLE_BACKTRACE=yes
fi

mkdir build
cd build

cmake ${CMAKE_ARGS} \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=$PREFIX \
    -DCMAKE_PREFIX_PATH=$PREFIX \
    -DOBAKE_BUILD_TESTS=yes \
    -DOBAKE_INSTALL_LIBDIR=lib \
    -DOBAKE_WITH_LIBBACKTRACE=$ENABLE_BACKTRACE \
    ..

make -j${CPU_COUNT} VERBOSE=1

if [[ "${CONDA_BUILD_CROSS_COMPILATION:-}" != "1" || "${CROSSCOMPILING_EMULATOR}" != "" ]]; then
ctest --output-on-failure -j${CPU_COUNT}
fi

make install
