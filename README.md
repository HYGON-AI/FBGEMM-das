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

* DTK 26.10
* Python 3.10 or 3.12
* PyTorch 2.14.1 for DTK 26.10
* Triton 3.8.0 for DTK 26.10 and PyTorch 2.14.1

### Prepare the Environment

Run from the repository root with the listed PyTorch and Triton builds installed.

```bash
source /opt/rh/gcc-toolset-13/enable
source /opt/dtk/env.sh
export LD_LIBRARY_PATH="/opt/mpi/lib:${LD_LIBRARY_PATH:-}"
```

### Build from Source

The build detects the GPU architecture by default. To target `gfx936` explicitly, run `export PYTORCH_ROCM_ARCH=gfx936` before building.

Run this Bash block from the repository root:

```bash
python3 -m pip install -r fbgemm_gpu/requirements.txt
git submodule update --init --recursive

torch_libs=$(python3 -c 'import sysconfig; print(sysconfig.get_path("purelib") + "/torch.libs")')
gflags=("$torch_libs"/libgflags-*.so*)
glog=("$torch_libs"/libglog-*.so*)

cd fbgemm_gpu &&
BUILD_FROM_NOVA=0 BUILD_ROCM_VERSION=7.2 \
    python3 setup.py bdist_wheel --dist-dir "$PWD/../build/rocm/wheels" \
        --build-target default --build-variant rocm --package_channel release \
        "-DFBGEMM_HIPIFY_CUSTOM_MAP_FILE=$PWD/cmake/dtk_hipify_mappings.json" \
        "-DGFLAGS_LIBRARY=${gflags[0]}" "-DGLOG_LIBRARY=${glog[0]}"
```

### Package and Install

The build writes the Core wheel (version `1.9.0+hcu`) to `build/rocm/wheels/` under the repository root. Run the install command from `fbgemm_gpu/`.

```bash
python3 -m pip install ../build/rocm/wheels/fbgemm_gpu-1.9.0+hcu-*.whl
```

For a prebuilt Core wheel, use the same DTK environment. From a directory containing only the Core wheel for your Python version (`cp310` or `cp312`), run:

```bash
python3 -m pip install ./fbgemm_gpu-1.9.0+hcu-*.whl
```

To use `torch.compile`, run `python3 -m pip install cloudpickle`.

## Testing and Accuracy

With the Core wheel installed and the DTK environment active, install `pytest` (`python3 -m pip install pytest`) and use the ROCm test commands in the [upstream FBGEMM GPU testing guide](fbgemm_gpu/docs/src/fbgemm_gpu/development/TestInstructions.rst).

## References

* [FBGEMM upstream repository](https://github.com/pytorch/FBGEMM)
* [Upstream README](README_ORIGIN.md)

## License

See [LICENSE](LICENSE) for the BSD 3-Clause license terms and copyright notice.
