# LeanTensor システムアーキテクチャ設計書 (System Architecture Specification)

## 1. システム概要 (Executive Summary)

`LeanTensor` は、Lean 4 の依存型システム（Dependent Types）と完全な形式証明に基づく高パフォーマンス・ゼロアロケーションテンソル演算カーネルライブラリである。`lbir` (Lean Bytecode Intermediate Representation) および `Symbol32` エンコーディングに準拠し、コンパイル時にテンソル形状 (Shape) の整合性を型レベルで保証する。

---

## 2. C4 モデル アーキテクチャ図 (C4 Architecture Model)

### 2.1. Level 1: System Context (システムコンテキスト)
```
+-------------------+              +-------------------------------+
|  Upper Engine     |  (Type Math) |          LeanTensor           |
| (e.g. Lyceum LLM) | ------------>| High-Performance Tensor Kernel|
+-------------------+              +-------------------------------+
                                                  |
                                                  v (FFI / SIMD)
                                   +-------------------------------+
                                   | Native CPU Hardware (AVX-512) |
                                   +-------------------------------+
```

### 2.2. Level 2: Container Diagram (コンテナ構成)
- **LeanTensor.Math.Tensor**: 依存型付きテンソル構造体 (`Tensor s`) の定義。
- **LeanTensor.Math.Ops**: 行列積 (`matmul`)、RMSNorm、Softmax 等の型安全演算子。
- **LeanTensor.Math.Native**: SIMD / AVX-512 高速 FFI コールバック層。
- **Lbir Integration**: `lbir` バイトコードとの透過的インタフェース。

### 2.3. Level 3: Component Diagram (コンポーネント構成)
- **`Shape` / `Indexing`**: 次元配列積計算およびインデックス境界検証。
- **`VerifiedInterval`**: 区間演算による浮動小数点数の丸め誤差証明。
- **`Gguf Parser`**: GGUF 量子化テンソルデコーダ。

---

## 3. 構造化意思決定記録 (ADR: Architectural Decision Records)

### ADR-001: 依存型 `Tensor [s]` によるコンパイル時サイズ不変条件の強制
- **ステータス**: 承認済 (Accepted)
- **文脈**: 動的な行列演算における次元ミスマッチ（Runtime Out of Bounds / Shape Mismatch）を防ぐ必要がある。
- **決定**: テンソル構造体に `prop : val.size = Shape.prod s` を義務付け、コンパイル時のタクティク (`by simp [Shape.prod]`) で型レベル証明を強制する。
- **帰結**: 実行時の配列境界チェックオーバーヘッドをゼロにし、堅牢性を 100% 保証。

---
**Document Status: Active & Fully Synchronized**
