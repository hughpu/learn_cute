#include <cuda_runtime.h>

#include <cstdio>

#include "learn_cute/config.hpp"

namespace {

__global__ void smoke_kernel(int* out) {
    *out = learn_cute::kTargetSm;
}

bool check_cuda(cudaError_t status, const char* op) {
    if (status != cudaSuccess) {
        std::fprintf(stderr, "%s failed: %s\n", op, cudaGetErrorString(status));
        return false;
    }

    return true;
}

}  // namespace

int main() {
    int* device_value = nullptr;
    if (!check_cuda(cudaMalloc(&device_value, sizeof(int)), "cudaMalloc")) {
        return 1;
    }

    smoke_kernel<<<1, 1>>>(device_value);
    if (!check_cuda(cudaGetLastError(), "smoke_kernel launch")) {
        cudaFree(device_value);
        return 1;
    }

    if (!check_cuda(cudaDeviceSynchronize(), "cudaDeviceSynchronize")) {
        cudaFree(device_value);
        return 1;
    }

    int host_value = 0;
    if (!check_cuda(cudaMemcpy(&host_value, device_value, sizeof(int), cudaMemcpyDeviceToHost), "cudaMemcpy")) {
        cudaFree(device_value);
        return 1;
    }

    cudaFree(device_value);
    std::printf("learn_cute CUDA smoke test built for sm_%d\n", host_value);
    return host_value == learn_cute::kTargetSm ? 0 : 1;
}

