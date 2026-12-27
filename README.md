# ILO 労働統計（ILOSTAT）

国際労働機関（ILO）の労働統計 ILOSTAT から、よく使われる 63 指標を収録しています。世界の国・地域の就業者、失業率、労働力率、賃金、最低賃金、労働時間、労働生産性、労働組合の組織率、SDGs の労働の指標などです。

| テーブル | 内容 |
| --- | --- |
| `ilostat.observations` | 指標×国・地域×性別×分類×年の値 |
| `ilostat.indicators` | 指標の一覧（名称、説明、単位、更新日） |
| `ilostat.areas` | 国・地域の一覧 |
| `ilostat.codes` | 性別・分類・調査・状態・注記のコードの名称 |

指標は 2 種類あります。

- ILO の推計値（`indicators.is_modelled` が true、45 指標）: ILO が定義をそろえ、欠けた値を補った値です。将来の年も含みます。補った値は国のデータに基づかず不確かなので、国どうしの比較や順位付けに使わないよう ILO が注意しています
- 各国が報告した値など（18 指標）: 賃金、最低賃金、労使関係など。国によって調査や定義が違います。SDGs の一部の指標には、ILO が推計した世界・地域の集計も入っています

## 出典と利用条件

- 出典: International Labour Organization, ILOSTAT database（https://ilostat.ilo.org/）
- ライセンス: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)（[ILO の利用条件](https://www.ilo.org/rights-and-permissions)）。利用するときは ILO を出典として示してください
- 列の名前を付け直し、指標ごとのファイルを 1 つの表にまとめています。値は変えていません

## 使い方

日本・ドイツ・米国の失業率（15 歳以上、%）:

```sql
SELECT area_code, year, value
FROM ilo.ilostat.observations
WHERE indicator_id = 'UNE_2EAP_SEX_AGE_RT'
  AND area_code IN ('JPN', 'DEU', 'USA')
  AND sex_code = 'SEX_T'
  AND classification1_code = 'AGE_YTHADULT_YGE15'
ORDER BY area_code, year;
```

月額の最低賃金を、購買力平価で換算した額で比べる:

```sql
SELECT a.name, o.year, o.value
FROM ilo.ilostat.observations o
JOIN ilo.ilostat.areas a USING (area_code)
WHERE o.indicator_id = 'EAR_INEE_CUR_NB' AND o.classification1_code = 'CUR_TYPE_PPP'
QUALIFY row_number() OVER (PARTITION BY area_code ORDER BY year DESC) = 1
ORDER BY o.value DESC;
```

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
