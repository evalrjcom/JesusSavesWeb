#!/bin/bash
# Fetch the pinned third-party sources for the static Windows build.  JesusSaves v1.1.3
# Sources go to $JS_ROOT/deps (default ~/jesussaves-build/deps); existing checkouts are kept.
set -euo pipefail
R=${JS_ROOT:-$HOME/jesussaves-build}
mkdir -p "$R/deps"; cd "$R/deps"
# JesusSaves v1.1.3 AUDIT-FIX: a tag can be moved upstream, so every checkout (fresh or cached) is
# verified against the exact commit it was built and tested with; a mismatch aborts the build.
verify() { got=$(git -C "$1" rev-parse HEAD); [ "$got" = "$2" ] || { echo "FETCH FAILED: $1 is at $got, expected $2" >&2; exit 1; }; }
clone() { [ -d "$2" ] || git clone --depth 1 --branch "$1" "$4" "$2"; verify "$2" "$3"; }
clone v1.3.1          zlib          51b7f2abdade71cd9bb0e7a373ef2610ec6f9daf https://github.com/madler/zlib.git
clone openssl-3.0.13  openssl       85cf92f55d9e2ac5aacf92bedd33fb890b9f8b4c https://github.com/openssl/openssl.git
clone cares-1_27_0    c-ares        9eb57f2c8beb4e8af590992e56182c0788b9ce0b https://github.com/c-ares/c-ares.git
clone curl-8_5_0      curl          7161cb17c01dcff1dc5bf89a18437d9d729f1ecd https://github.com/curl/curl.git
clone R_2_6_1         expat         a590b2d5846865412182805b853dd91d18f38c8d https://github.com/libexpat/libexpat.git
clone v1.6.43         libpng        ed217e3e601d8e462f7fd1e04bed43ac42212429 https://github.com/pnggroup/libpng.git
clone 2.1.5.1         libjpeg-turbo 8ecba3647edb6dd940463fedf38ca33a8e2a73d1 https://github.com/libjpeg-turbo/libjpeg-turbo.git
# TRE (regex library standing in for libgnurx) has no release tag we rely on: pin the commit
if [ ! -d tre ]; then
  git clone https://github.com/laurikari/tre.git tre
  git -C tre checkout 71bfcaf
fi
verify tre 71bfcaf0af3994384987c6c2679ed7d078ffe189
echo "FETCH-DONE"
