#include <stddef.h>
#include <lean/lean.h>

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
