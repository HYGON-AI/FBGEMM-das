<div align="center">

# FBGEMM Core for HCU

</div>

## Open Source Attribution

This repository is based on [FBGEMM](https://github.com/pytorch/FBGEMM) and provides an HCU build of FBGEMM GPU Core.

* Direct upstream: [PyTorch FBGEMM](https://github.com/pytorch/FBGEMM/tree/v1.9.0-release)
* Upstream tag: `v1.9.0`
* Upstream baseline commit: [`ace6af924ec72ec7e5ffd4ad6f5a7b5be5dab1ba`](https://github.com/pytorch/FBGEMM/commit/ace6af924ec72ec7e5ffd4ad6f5a7b5be5dab1ba)
* Upstream README: [README_ORIGIN.md](README_ORIGIN.md)
* License: [BSD-3-Clause](LICENSE)

## HYGON Modifications

Modified by Hygon Information Technology Co., Ltd.

FBGEMM Core restores hash probe ordering on DTK and uses a custom HIPify mapping for the DTK v2 device properties ABI.

## Third-Party Notices

See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for the pinned submodule sources and their license and copyright notices.

## Build and Installation

### Requirements

* DTK 26.10 with `hipcc` and device libraries for the target architectures. AICC is optional.
* Python 3.10 or 3.12
* PyTorch 2.14.1 for DTK 26.10
* Triton 3.8.0 for DTK 26.10 and PyTorch 2.14.1

### Build from Source

With PyTorch and Triton installed, activate your GCC toolchain and build from the repository root. Adjust the example path as needed.

```bash
# source /opt/rh/gcc-toolset-13/enable
bash build_hcu.sh
```

The script loads DTK from `ROCM_PATH`, `DTKROOT`, or `/opt/dtk`, in that order. It prefers `aicc` and falls back to `hipcc` with limited nested loop expansion if the AICC toolchain is unavailable.

The build detects the GPU architecture by default. To build for both `gfx936` and `gfx938`, run `PYTORCH_ROCM_ARCH='gfx936;gfx938' bash build_hcu.sh` instead. Set `CMAKE_BUILD_PARALLEL_LEVEL` to limit the number of parallel jobs.

### Package and Install

Install the generated Core wheel from the repository root.

```bash
python -m pip install build/rocm/wheels/fbgemm_gpu-1.9.0+hcu-*.whl
```

For a prebuilt wheel, run `python -m pip install ./fbgemm_gpu-1.9.0+hcu-*.whl` in a directory containing only the wheel for your Python version (`cp310` or `cp312`).

Before importing FBGEMM, load DTK and the MPI libraries in your current shell.

```bash
source "${ROCM_PATH:-${DTKROOT:-/opt/dtk}}/env.sh"
export LD_LIBRARY_PATH="/opt/mpi/lib:${LD_LIBRARY_PATH:-}"
```

To use `torch.compile`, run `python -m pip install cloudpickle`.

## Testing and Accuracy

With the Core wheel installed and the DTK environment active, install `pytest` (`python -m pip install pytest`) and use the ROCm test commands in the [upstream FBGEMM GPU testing guide](fbgemm_gpu/docs/src/fbgemm_gpu/development/TestInstructions.rst).

## References

* [FBGEMM upstream repository](https://github.com/pytorch/FBGEMM)
* [Upstream README](README_ORIGIN.md)

## License

See [LICENSE](LICENSE) for the BSD 3-Clause license terms and copyright notice.
