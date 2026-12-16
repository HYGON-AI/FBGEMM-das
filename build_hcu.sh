#!/usr/bin/env bash
# Copyright (c) 2026 Hygon Information Technology Co., Ltd. All rights reserved.
# SPDX-License-Identifier: BSD-3-Clause

set -e
cd "$(dirname "$0")"
source "${ROCM_PATH:-${DTKROOT:-/opt/dtk}}/env.sh"
export LD_LIBRARY_PATH="/opt/mpi/lib:${LD_LIBRARY_PATH:-}"

# Keep the driver, configuration tool and Clang from the same installation.
unset HIP_CLANG_PATH HIPCXX
aicc=$(type -P aicc || true)
aiconfig="${aicc%/*}/aiconfig"
clang_bin="${aicc%/bin/aicc}/aillvm/bin"
if [[ -n "$aicc" && -x "$aiconfig" && -x "$clang_bin/clang++" ]] &&
    "$aicc" --version >/dev/null 2>&1 &&
    compiler=$("$aiconfig" --compiler 2>/dev/null) && [[ "$compiler" == clang ]] &&
    resources=$("$clang_bin/clang++" -print-resource-dir 2>/dev/null) &&
    [[ -n "$resources" && -f "$resources/include/stddef.h" ]]; then
    echo "Building FBGEMM Core with $aicc"
    export HIP_CLANG_PATH="$clang_bin"

    # Torch's LoadHIP and DTK's hip-config overwrite command-line compiler paths.
    mkdir -p build/rocm
    cat > build/rocm/aicc.cmake <<'CMAKE'
# DTK's hip-lang otherwise finds the default Clang headers during try_compile.
list(APPEND CMAKE_TRY_COMPILE_PLATFORM_VARIABLES HIP_CLANG_INCLUDE_PATH)

function(use_requested_hip_tool name access value file stack)
  if(access STREQUAL "MODIFIED_ACCESS" AND file MATCHES "/(LoadHIP|hip-config)\\.cmake$")
    set(${name} "$CACHE{${name}}" PARENT_SCOPE)
  endif()
endfunction()
foreach(tool CMAKE_HIP_COMPILER HIP_HIPCC_EXECUTABLE HIP_HIPCONFIG_EXECUTABLE)
  variable_watch(${tool} use_requested_hip_tool)
endforeach()
CMAKE
    hip_args=(
        "-DCMAKE_PROJECT_fbgemm_gpu_INCLUDE=$PWD/build/rocm/aicc.cmake"
        "-DCMAKE_HIP_COMPILER:FILEPATH=$clang_bin/clang++"
        "-DHIP_HIPCC_EXECUTABLE:FILEPATH=$aicc"
        "-DHIP_HIPCONFIG_EXECUTABLE:FILEPATH=$aiconfig"
        "-DHIP_CLANG_INCLUDE_PATH=$resources/include"
    )
elif [[ -x "$ROCM_PATH/bin/hipcc" && -x "$ROCM_PATH/bin/hipconfig" ]]; then
    echo "Building FBGEMM Core with $ROCM_PATH/bin/hipcc"
    # Limit nested loop expansion in the generated embedding kernels.
    hip_args=('-DHIP_CLANG_FLAGS=-mllvm;-force-nest-loop-expansion-factor=1')
else
    echo "No usable AICC or HIP compiler found. Check your DTK installation." >&2
    exit 1
fi

python -m pip install -r fbgemm_gpu/requirements.txt
git submodule update --init --recursive

torch_libs=$(python -c 'from pathlib import Path; import torch; print(Path(torch.__file__).resolve().parents[1] / "torch.libs")')
gflags=("$torch_libs"/libgflags-*.so*)
glog=("$torch_libs"/libglog-*.so*)

cd fbgemm_gpu
# Drop stale compiler paths and HIP flags when scikit-build reconfigures.
BUILD_FROM_NOVA=0 BUILD_ROCM_VERSION=7.2 \
    python setup.py bdist_wheel --dist-dir ../build/rocm/wheels \
        --build-target default --build-variant rocm --package_channel release \
        -- --fresh "${hip_args[@]}" \
        "-DFBGEMM_HIPIFY_CUSTOM_MAP_FILE=$PWD/cmake/dtk_hipify_mappings.json" \
        "-DGFLAGS_LIBRARY=${gflags[0]}" "-DGLOG_LIBRARY=${glog[0]}"
