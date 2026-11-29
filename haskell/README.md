# Haskell

## JSONTestSuite

リポジトリのルートから `make -C haskell test` を実行します。GHC が必要です。
`JSONTestSuite` がなければ、リポジトリのルートにクローンします。
C 版と同じスクリプトで `test_parsing` を判定し、失敗があれば `make` はエラーを返します。

## reference
- [JSON Parser 100% From Scratch in Haskell (only 111 lines) - Tsoding](https://youtu.be/N9RUqGYuGfw?si=lXF0lZfluPDrNEgw)
