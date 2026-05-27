#include <stddef.h>
#include <lean/lean.h>

void leantensor_add(const double* a, const double* b, double* out, size_t size) {
    for (size_t i = 0; i < size; ++i) {
        out[i] = a[i] + b[i];
    }
}

lean_object* leantensor_add_lean(lean_object* a, lean_object* b) {
    size_t n = lean_sarray_size(a);
    lean_object* res = lean_alloc_sarray(sizeof(double), n, n);
    leantensor_add(lean_float_array_cptr(a), lean_float_array_cptr(b), lean_float_array_cptr(res), n);
    return res;
}
void leantensor_sub(const double* a, const double* b, double* out, size_t size) {
    for (size_t i = 0; i < size; ++i) {
        out[i] = a[i] - b[i];
    }
}

lean_object* leantensor_sub_lean(lean_object* a, lean_object* b) {
    size_t n = lean_sarray_size(a);
    lean_object* res = lean_alloc_sarray(sizeof(double), n, n);
    leantensor_sub(lean_float_array_cptr(a), lean_float_array_cptr(b), lean_float_array_cptr(res), n);
    return res;
}
void leantensor_mul(const double* a, const double* b, double* out, size_t size) {
    for (size_t i = 0; i < size; ++i) {
        out[i] = a[i] * b[i];
    }
}

lean_object* leantensor_mul_lean(lean_object* a, lean_object* b) {
    size_t n = lean_sarray_size(a);
    lean_object* res = lean_alloc_sarray(sizeof(double), n, n);
    leantensor_mul(lean_float_array_cptr(a), lean_float_array_cptr(b), lean_float_array_cptr(res), n);
    return res;
}
void leantensor_div(const double* a, const double* b, double* out, size_t size) {
    for (size_t i = 0; i < size; ++i) {
        out[i] = a[i] / b[i];
    }
}

lean_object* leantensor_div_lean(lean_object* a, lean_object* b) {
    size_t n = lean_sarray_size(a);
    lean_object* res = lean_alloc_sarray(sizeof(double), n, n);
    leantensor_div(lean_float_array_cptr(a), lean_float_array_cptr(b), lean_float_array_cptr(res), n);
    return res;
}
void leantensor_matmul(const double* a, const double* b, double* out, size_t M, size_t K, size_t N) {

    for (size_t i = 0; i < M; ++i) {
        for (size_t j = 0; j < N; ++j) {
            double sum = 0;
            for (size_t k = 0; k < K; ++k) {
                sum += a[i * K + k] * b[k * N + j];
            }
            out[i * N + j] = sum;
        }
    }

}
void fused_linear(const double* x, const double* weight, const double* bias, double* out, size_t size) {
    for (size_t i = 0; i < size; ++i) {
        out[i] = ((x[i] * weight[i]) + bias[i]);
    }
}

lean_object* fused_linear_lean(lean_object* x_obj, lean_object* weight_obj, lean_object* bias_obj) {
    size_t n = lean_sarray_size(x_obj);
    lean_object* res = lean_alloc_sarray(sizeof(double), n, n);
    double* res_p = lean_float_array_cptr(res);
    const double* x_p = lean_float_array_cptr(x_obj);
    const double* weight_p = lean_float_array_cptr(weight_obj);
    const double* bias_p = lean_float_array_cptr(bias_obj);
    fused_linear(x_p, weight_p, bias_p, res_p, n);
    return res;
}

lean_object* leantensor_matmul_lean(lean_object* a, lean_object* b, lean_object* M_obj, lean_object* K_obj, lean_object* N_obj) {
    size_t M = lean_unbox(M_obj);
    size_t K = lean_unbox(K_obj);
    size_t N = lean_unbox(N_obj);
    lean_object* res = lean_alloc_sarray(sizeof(double), M * N, M * N);
    leantensor_matmul(lean_float_array_cptr(a), lean_float_array_cptr(b), lean_float_array_cptr(res), M, K, N);
    return res;
}
