# ビルドと更新

データセットの概要は [README.md](README.md) にあります。ここにはこのリポジトリでデータセットをビルド・更新する手順を書きます。

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 更新は git -C shared pull
uv sync
scripts/build.sh   # fdl checkout → python main.py → fdl commit
```

ILOSTAT の一括取得の窓口（rplumber.ilo.org）から、指標ごとの CSV を取得します（63 指標で約 30MB、30 秒ほど）。毎週月曜に取り直します。

## 指標を足す

`pipelines/ilo.py` の `REPORTED` に指標の ID を足します。ID は [指標の一覧](https://rplumber.ilo.org/metadata/toc/indicator/?lang=en) の `id` 列で、年の指標は `_A` で終わります。月・四半期の指標は、年の列に入らないので足せません。

ILO の推計値（データベースが `ILOEST` の指標）は、国連の人口推計を載せた 3 指標を除いて全部入ります。
