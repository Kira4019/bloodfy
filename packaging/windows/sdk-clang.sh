#!/bin/sh
set -eu
sdk=${BLOOD_WINDOWS_SDK:?Set this to the xwin splat output directory}
export LIB="$sdk/crt/lib/x86_64;$sdk/sdk/lib/um/x86_64;$sdk/sdk/lib/ucrt/x86_64"
export CPATH="$sdk/crt/include:$sdk/sdk/include/ucrt:$sdk/sdk/include/shared:$sdk/sdk/include/um"
exec clang -Wno-nonportable-include-path -Wno-pragma-pack -Wno-ignored-pragma-intrinsic "$@"
