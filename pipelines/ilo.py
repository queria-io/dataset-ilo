"""ILOSTAT の一括取得の窓口から、よく使われる労働統計の値・指標の一覧・分類を取得する。"""

import csv
import io
import logging
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from shared.fetch import download, fetch

logger = logging.getLogger("pipelines")

USER_AGENT = "dataset-ilo"
API = "https://rplumber.ilo.org"
WORKERS = 4

# ILO の推計値（ILO Modelled Estimates）は、国どうしを比べられるように欠けた値を補った系列で、全部入れる。
# このうち国連の人口推計をそのまま載せた指標は入れない
MODELLED = "ILOEST"
UN_POPULATION = {"POP_2POP_SEX_NB_A", "POP_2WAP_SEX_AGE_NB_A", "CLD_2POP_SEX_AGE_NB_A"}

# 各国が報告した値の指標
REPORTED = {
    # 賃金・労働費用
    "EAR_INEE_CUR_NB_A",
    "EAR_EMTA_SEX_CUR_NB_A",
    "EAR_EHRA_SEX_CUR_NB_A",
    "EAR_EMTA_SEX_OCU_NB_A",
    "EAR_XTLP_SEX_RT_A",
    "EAR_GGAP_OCU_RT_A",
    "LAC_XEES_CUR_NB_A",
    # 労働時間
    "HOW_XEES_SEX_NB_A",
    "HOW_XEES_SEX_OCU_NB_A",
    # 労使関係
    "ILR_TUMT_NOC_RT_A",
    "ILR_CBCT_NOC_RT_A",
    # 持続可能な開発目標（SDGs）
    "SDG_0111_SEX_AGE_RT_A",
    "SDG_0131_SEX_SOC_RT_A",
    "SDG_0552_NOC_RT_A",
    "SDG_0831_SEX_ECO_RT_A",
    "SDG_A871_SEX_AGE_RT_A",
    "SDG_N881_SEX_MIG_RT_A",
    "SDG_F881_SEX_MIG_RT_A",
    "SDG_0882_NOC_RT_A",
}
DICTIONARIES = [
    "ref_area",
    "source",
    "sex",
    "classif1",
    "classif2",
    "obs_status",
    "note_classif",
    "note_indicator",
    "note_source",
]


def fetch_indicators(out: Path) -> list[str]:
    """指標の一覧を、収録する指標だけにして書く。"""
    body = fetch(f"{API}/metadata/toc/indicator/?lang=en", headers={"User-Agent": USER_AGENT}, timeout=120)
    reader = csv.DictReader(io.StringIO(body.decode("utf-8-sig")))
    rows = [
        r for r in reader if (r["database"] == MODELLED and r["id"] not in UN_POPULATION) or r["id"] in REPORTED
    ]
    ids = [r["id"] for r in rows]
    if missing := REPORTED - set(ids):
        raise RuntimeError(f"一覧に無い指標: {sorted(missing)}")
    with (out / "indicators.csv").open("w", newline="") as f:
        writer = csv.DictWriter(f, reader.fieldnames)
        writer.writeheader()
        writer.writerows(rows)
    return ids


def fetch_all(out: Path) -> None:
    (out / "values").mkdir(parents=True, exist_ok=True)
    ids = fetch_indicators(out)
    files = {f"{API}/metadata/dic/?var={name}&lang=en": out / f"{name}.csv" for name in DICTIONARIES} | {
        f"{API}/data/indicator/?id={i}&format=.csv.gz": out / "values" / f"{i}.csv.gz" for i in ids
    }
    with ThreadPoolExecutor(WORKERS) as pool:
        list(pool.map(lambda item: download(*item, user_agent=USER_AGENT, timeout=300), files.items()))
    logger.info("%d 指標を取得した", len(ids))
