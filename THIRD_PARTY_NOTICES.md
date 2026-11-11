# Third-Party Notices

These submodules are inherited from the FBGEMM v1.9.0 baseline. The HCU adaptation does not change their Git revisions or source. Their original license files and source notices apply.

| Project | Source repository | Commit | Copyright | License | Local path | Changes in this fork |
| --- | --- | --- | --- | --- | --- | --- |
| AsmJit | [asmjit/asmjit](https://github.com/asmjit/asmjit) | `a3199e8857792cd10b7589ff5d58343d2c9008ea` | The AsmJit Authors | [Zlib](https://github.com/asmjit/asmjit/blob/a3199e8857792cd10b7589ff5d58343d2c9008ea/LICENSE.md) | `external/asmjit` | None |
| Composable Kernel | [ROCm/composable_kernel](https://github.com/ROCm/composable_kernel) | `fcc9372c009c8e0a23fece77b582da83b04a654f` | Advanced Micro Devices, Inc.; see the license for individual credits | [MIT](https://github.com/ROCm/composable_kernel/blob/fcc9372c009c8e0a23fece77b582da83b04a654f/LICENSE) | `external/composable_kernel` | None |
| cpuinfo | [pytorch/cpuinfo](https://github.com/pytorch/cpuinfo) | `161a9ec374884f4b3e85725cb22e05f9458fdc93` | Google LLC, Facebook Inc., Georgia Institute of Technology, and Marat Dukhan | [BSD-2-Clause](https://github.com/pytorch/cpuinfo/blob/161a9ec374884f4b3e85725cb22e05f9458fdc93/LICENSE) | `external/cpuinfo` | None |
| CUTLASS | [jwfromm/cutlass](https://github.com/jwfromm/cutlass) | `571edeb2d0ac872a8392fc49285b156b07884b4e` | NVIDIA Corporation and affiliates | [BSD-3-Clause](https://github.com/jwfromm/cutlass/blob/571edeb2d0ac872a8392fc49285b156b07884b4e/LICENSE.txt) | `external/cutlass` | None; uses the CUTLASS fork pinned by FBGEMM |
| GoogleTest | [google/googletest](https://github.com/google/googletest) | `52eb8108c5bdec04579160ae17225d66034bd723` | Google Inc. | [BSD-3-Clause](https://github.com/google/googletest/blob/52eb8108c5bdec04579160ae17225d66034bd723/LICENSE) | `external/googletest` | None |
| HIPify for PyTorch | [ROCmSoftwarePlatform/hipify_torch](https://github.com/ROCmSoftwarePlatform/hipify_torch) | `63b6a7b541fa7f08f8475ca7d74054db36ff2691` | Advanced Micro Devices, Inc. | [MIT](https://github.com/ROCmSoftwarePlatform/hipify_torch/blob/63b6a7b541fa7f08f8475ca7d74054db36ff2691/LICENSE.txt) | `external/hipify_torch` | None; the DTK mapping lives in FBGEMM |
| JSON for Modern C++ | [nlohmann/json](https://github.com/nlohmann/json) | `55f93686c01528224f448c19128836e7df245f72` | Niels Lohmann | [MIT](https://github.com/nlohmann/json/blob/55f93686c01528224f448c19128836e7df245f72/LICENSE.MIT) | `external/json` | None |

Separately installed packages retain the notices shipped by their distributors. The DTK build links gflags and glog from the installed PyTorch distribution.
