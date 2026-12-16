Test Instructions
=================

The tests (in the ``fbgemm_gpu/test/`` directory) and benchmarks (in the
``fbgemm_gpu/bench/`` directory) provide good examples on how to use FBGEMM_GPU
operators.

Set Up the FBGEMM_GPU Test Environment
--------------------------------------

After installing the FBGEMM_GPU wheel, install the test dependencies from
the repository root in the same Python environment.

.. code:: sh

  python -m pip install -r fbgemm_gpu/requirements.txt pytest expecttest

Running FBGEMM_GPU Tests
------------------------

Run these examples from the repository root.

.. code:: sh

  cd fbgemm_gpu/test

  python -m pytest -v -rsx -s -W ignore::pytest.PytestCollectionWarning tbe/training/forward_test.py
  python -m pytest -v -rsx -s -W ignore::pytest.PytestCollectionWarning quantize/fused_8bit_rowwise_test.py
  python -m pytest -v -rsx -s -W ignore::pytest.PytestCollectionWarning sparse/misc_ops_test.py
  python -m pytest -v -rsx -s -W ignore::pytest.PytestCollectionWarning tbe/inference/inference_converter_test.py

Testing with the CUDA Variant
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

For the FBGEMM_GPU CUDA package, GPUs will be automatically detected and
used for testing. To run the tests and benchmarks on a GPU-capable
machine in CPU-only mode, ``CUDA_VISIBLE_DEVICES=-1`` must be set in the
environment:

.. code:: sh

  # From the repository root
  cd fbgemm_gpu/test

  # Specify the specific CUDA devices to run the tests on
  # Alternatively, set to -1 for running in CPU-only mode (when on a GPU-capable machine)
  export CUDA_VISIBLE_DEVICES=-1

  # Enable for debugging failed kernel executions
  export CUDA_LAUNCH_BLOCKING=1

  # For operators involving NCCL, if the rpath is not set up correctly for
  # libnccl.so.2, LD_LIBRARY_PATH will need to be updated.
  export LD_LIBRARY_PATH="/path/to/nccl/lib:${LD_LIBRARY_PATH}"

  python -m pytest -v -rsx -s -W ignore::pytest.PytestCollectionWarning tbe/training/forward_test.py

Testing with the ROCm Variant
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

For ROCm machines, testing against a ROCm GPU needs to be enabled with
``FBGEMM_TEST_WITH_ROCM=1`` set in the environment:

.. code:: sh

  # !! Run inside the Conda environment !!

  # From the fbgemm_gpu/test/ directory
  cd test

  export FBGEMM_TEST_WITH_ROCM=1

  # Specify the specific HIP devices to run the tests on
  #
  # NOTE: This is necessary if PyTorch is unable to see the devices that
  # `amd-smi static --asic` can see
  export HIP_VISIBLE_DEVICES=0,1,2,3

  # Enable for debugging kernel executions
  export HIP_LAUNCH_BLOCKING=1

  python -m pytest -v -rsx -s -W ignore::pytest.PytestCollectionWarning tbe/training/forward_test.py

ROCm CI unit tests
^^^^^^^^^^^^^^^^^^

Run this Bash block from the repository root. It runs each ``*_test.py`` file
under ``fbgemm_gpu/test`` except the files in ``ignored_tests``. The upstream
ROCm CI skips the last four entries to stay within its job timeout.
Remove those four entries to include the files in the run.

Each file starts with a clear pytest cache. On failure, the loop retries
the file using ``--lf`` and marks the CI step failed if the retry fails.

.. code:: bash

  cd fbgemm_gpu/test || exit 1
  export FBGEMM_TEST_WITH_ROCM=1

  ignored_tests=(
    "./batched_unary_embeddings_test.py"
    "./sll/triton_sll_test.py"
    # Upstream ROCm CI skips these four files to avoid a job timeout.
    "./tbe/cache/uvm_test.py"
    "./tbe/cache/copy_test.py"
    "./tbe/training/store_prefetched_tensors_test.py"
    "./sparse/index_select_test.py"
  )

  pytest_args=(
    -v -rsx -s
    -W ignore::pytest.PytestCollectionWarning
    -W ignore::DeprecationWarning
  )

  status=0
  while IFS= read -r test_file; do
    skip=false
    for ignored in "${ignored_tests[@]}"; do
      if [[ "$test_file" == "$ignored" ]]; then
        skip=true
        break
      fi
    done

    if [[ "$skip" == true ]]; then
      echo "SKIP $test_file"
      continue
    fi

    echo "=== Running $test_file ==="
    python -m pytest "${pytest_args[@]}" --cache-clear "$test_file" \
      || python -m pytest "${pytest_args[@]}" --lf "$test_file" \
      || status=1
  done < <(find . -type f -name '*_test.py' | sort)
  exit "$status"

Running FBGEMM_GPU Benchmarks
-----------------------------

Run this example from the repository root.

.. code:: sh

  cd fbgemm_gpu/bench
  python tbe/tbe_training_benchmark.py device

ROCm CI TBE benchmarks
~~~~~~~~~~~~~~~~~~~~~~

Run this Bash block from the repository root. It benchmarks FP16 and FP32
caches across device, managed, and managed-caching memory on one GPU.

.. code:: bash

  cd fbgemm_gpu/bench || exit 1
  export FBGEMM_TEST_WITH_ROCM=1
  export HIP_VISIBLE_DEVICES=0

  for cache_type in fp16 fp32; do
    for location in device managed managed_caching; do
      echo "=== Bench: cache=${cache_type}, loc=${location} ==="
      python tbe/tbe_training_benchmark.py device \
        --tbe-batch-size 13107 \
        --tbe-embedding-dim 256 \
        --tbe-pooling-size 55 \
        --tbe-num-embeddings 10000000 \
        --tbe-num-tables 1 \
        --tbe-indices-zipf 1.0 1.15 \
        --emb-weights-dtype fp16 \
        --emb-cache-dtype "${cache_type}" \
        --emb-output-dtype fp16 \
        --emb-location "${location}" \
        --emb-pooling-mode sum \
        --row-wise \
        --bench-iterations 100 \
        --bench-warmup-iterations 50 || exit 1
    done
  done
