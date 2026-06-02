#!/bin/bash
# 物理的検証用: Lakeをバイパスした直接コンパイルスクリプト
LEAN_PATH="./Lib"
SRC="Lib/Test/VerifyMatMul.lean"
OUT_LL="verified_matmul.ll"

# 1. コンパイルしてIR生成を行うコードを直接実行
lean --run $SRC

# 2. 生成されたIRからアセンブリを生成し、AVX-512命令の存在を確認
clang -S -mavx512f -O3 $OUT_LL -o verified_matmul.s
grep "vfmaddpd" verified_matmul.s
