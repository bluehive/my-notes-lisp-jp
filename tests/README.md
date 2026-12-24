# tests

`examples/*.lisp` を SBCL で実行し、`tests/expected/*.out` の内容と照合します。

```bash
bash tests/run-tests.sh
```

SBCL が必要です。期待値と一致しないファイルがあると、終了コードが 0 以外になります。

期待値を更新するときは、実行結果を確認したうえで次を行います。

```bash
sbcl --script examples/ch01-01-variables.lisp > tests/expected/ch01-01-variables.out
```
