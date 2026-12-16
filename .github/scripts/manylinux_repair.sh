#!/usr/bin/env bash
# SPDX-License-Identifier: BSD-3-Clause
# SPDX-FileCopyrightText: Copyright (c) 2026 Hygon Information Technology Co., Ltd.

# 对构建产物执行 auditwheel repair, 生成 manylinux wheel
# 用法: manylinux_repair.sh [输入目录=build/rocm/wheels] [输出目录=build/rocm/wheels-manylinux]
# 依赖: 调用方需预先安装 auditwheel 与 patchelf, 产出 manylinux wheel 供 CI 测试与发布使用

# DTK 运行环境 (HIP/ROCm 库路径); env.sh 可能引用未初始化的变量,
# 必须在 set -u 之前加载, 否则报 unbound variable
if [ -f /opt/dtk/env.sh ]; then
  # shellcheck disable=SC1091
  source /opt/dtk/env.sh
fi
export LD_LIBRARY_PATH="/opt/mpi/lib:${LD_LIBRARY_PATH:-}"

set -euo pipefail

IN_DIR="${1:-build/rocm/wheels}"
OUT_DIR="${2:-build/rocm/wheels-manylinux}"
PYTHON_BIN="python3"

shopt -s nullglob
in_wheels=("${IN_DIR}"/fbgemm_gpu-*.whl)
shopt -u nullglob
if [ "${#in_wheels[@]}" -eq 0 ]; then
  echo "[manylinux_repair] 错误: 未在 ${IN_DIR} 中找到 fbgemm_gpu-*.whl" >&2
  exit 1
fi

# 依赖库搜索路径, 供 auditwheel 解析 wheel 内 .so 的依赖
TORCH_PATH=$("$PYTHON_BIN" -c "import os, torch; print(os.path.dirname(torch.__file__))")
TORCH_LIBS=$("$PYTHON_BIN" -c "import os, torch; print(os.path.join(os.path.dirname(os.path.dirname(torch.__file__)), 'torch.libs'))")
export LD_LIBRARY_PATH="${TORCH_PATH}/lib:${TORCH_LIBS}:${LD_LIBRARY_PATH:-}"

# glibc 版本 -> manylinux 平台标签, 如 manylinux_2_28_x86_64
GLIBC_VER=$(ldd --version | awk '{print $NF}' | head -n1 | tr -d '\n' | tr '.' '_')
PLAT="manylinux_${GLIBC_VER}_x86_64"

# HIP/DTK 与 PyTorch 运行时库由环境提供, 不打进 wheel
# libglog/libgflags 复用 torch.libs 内的版本, 避免重复静态初始化冲突
# libtbb.so.2 等发行版差异库保留给 auditwheel 自动打包, 以兼容 Rocky/Ubuntu
excludes=(
  "libgalaxyhip.so*"
  "libamdhip64.so*"
  "libhcu_smi.so*"
  "librocm_smi64.so*"
  "libhipblas.so*"
  "libhipblaslt.so*"
  "librocblas.so*"
  "libMIOpen.so*"
  "librccl.so*"
  "libhipfft.so*"
  "libhiprand.so*"
  "libhipsolver.so*"
  "libhipsparse.so*"
  "librocfft.so*"
  "librocrand.so*"
  "librocsolver.so*"
  "librocsparse.so*"
  "libc10.so"
  "libc10_hip.so"
  "libtorch.so"
  "libtorch_cpu.so"
  "libtorch_hip.so"
  "libtorch_python.so"
  "libglog-*.so*"
  "libgflags-*.so*"
  "libomp.so"
)

exclude_args=()
for lib in "${excludes[@]}"; do
  exclude_args+=(--exclude "${lib}")
done

mkdir -p "${OUT_DIR}"
"$PYTHON_BIN" -m auditwheel repair --plat "${PLAT}" --strip \
  "${exclude_args[@]}" \
  -w "${OUT_DIR}" "${in_wheels[@]}"
