# LeanTensor: Internal Architecture

このドキュメントでは、LeanTensorエンジンの内部構造と動作原理、特にその形式的検証アプローチについて詳述します。

## 1. Core Abstraction (in Lean 4)

### `Tensor`
LeanTensorの中心となる構造体です。これは単なるデータコンテナではなく、数学的な公理に裏付けられたオブジェクトです。
- `val`: データ本体。`Float`や`Nat`の多次元配列。
- `shape`: テンソルの形状。`List Nat`として表現。
- `prop`: このテンソルが満たすべき数学的性質の**証明**。例えば、特定の演算後も形状が維持されることの証明などが含まれる。

### `Op` (Operation)
テンソルに対するすべての演算は、まずLeanの関数として形式的に定義されます。
- **Definition:** `def matmul (A B : Tensor) : Tensor := ...`
- **Theorem:** `theorem matmul_associative (A B C : Tensor) : matmul (matmul A B) C = matmul A (matmul B C)`
各演算には、その性質を記述した定理が付随し、コンパイル時に証明されます。

## 2. Autograd via Dependent Types
自動微分は、テープベースではなく、Leanの**依存型（Dependent Types）**を用いて、より堅牢に実装されます。
- `GradFn`は、入力テンソルの型と出力テンソルの型を関連付ける依存関数となります。
- これにより、勾配計算の連鎖において、形状の不一致などのエラーを**コンパイル時に**検出することが可能になります。`backward()`の実行時エラーは原理的に発生しません。

## 3. Code Generation via Metaprogramming
Leanで証明された純粋な数学的定義は、それだけでは実行速度が遅い可能性があります。そこで、Lean 4のメタプログラミング機能を活用して、高性能なバックエンドコードを生成します。
- **`@[extern]` アトリビュート:** Leanの関数に`@[extern]`アトリビュートを付与することで、対応するC言語の関数を定義し、コンパイル時にリンクさせます。
- **`MetaM` タクティック:** より複雑な演算（畳み込みなど）については、Leanのタクティック（証明支援プログラム）を用いて、入力テンソルの形状に応じて最適化されたCコードの文字列を生成し、外部ファイルに書き出します。
- **FFI (Foreign Function Interface):** 生成されたCライブラリは、FFIを通じて他の言語（Rustなど）から安全に呼び出すことが可能です。

## 4. NN Module System
ニューラルネットワークの各レイヤー（`Linear`, `Conv2d`）もまた、形式的に定義された`Module`として実装されます。
- 各`Module`は、入力型と出力型を保証する証明を持ちます。
- モデル全体を組み合わせることで、End-to-Endでの型の整合性と形状の安全性がコンパイル時に保証されます。

## 5. Project Goal
- **Correctness Guarantee:** すべてのコア演算が数学的に証明されていること。
- **Zero Runtime Errors:** 形状の不一致や型のミスマッチに起因する実行時エラーを根絶すること。
- **Predictable Performance:** JITではなく静的なコード生成により、実行時のパフォーマンスが予測可能であること。