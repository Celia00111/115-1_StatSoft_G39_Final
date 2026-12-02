"""把 R 跑出來的結果表畫成圖（Python 版）

怎麼用：先在 R 執行 run_batch_sim(..., save_csv = TRUE)，產生 output/v2.0/table*.csv。
再用 Spyder、VS Code 或 Jupyter 打開這個檔案，按「執行（Run）」即可。
圖會存成 output/v2.0/py_*.png（開頭 py_ 是為了不和 R 的 plot0~5 混在一起）。
"""
import sys
from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

# 中文字型（依序找，找到哪個用哪個）
plt.rcParams["font.sans-serif"] = ["Microsoft JhengHei", "PingFang TC", "Heiti TC",
                                   "Noto Sans CJK TC", "Arial Unicode MS", "sans-serif"]
plt.rcParams["axes.unicode_minus"] = False

if len(sys.argv) > 1:
    d = Path(sys.argv[1])
else:
    try:
        d = Path(__file__).resolve().parent.parent / "output" / "v2.0"
    except NameError:
        d = Path("output") / "v2.0"
        if not d.exists():
            d = Path("..") / "output" / "v2.0"
print("讀取資料夾：", d.resolve())

def read(name):
    f = d / name
    if not f.exists():
        print("找不到", name, "，略過")
        return None
    return pd.read_csv(f, encoding="utf-8-sig")

ENDING_NAME = {"END_0": "0 襁褓夭折", "END_1": "1", "END_2": "2",
               "END_3": "3", "END_4": "4", "END_5": "5 中途出局"}

# ---------- 圖 1：三種策略的結局比例 ----------
t1 = read("table1_policy_summary.csv")
if t1 is not None:
    # R 的 data.frame(policy, <2 維表>) 會變成長表（Var1/Var2/Freq）；也相容寬表（END_0…END_5 欄）
    if "Var2" in t1.columns:
        t1["policy"] = t1["Var1"]
        w = t1.pivot(index="policy", columns="Var2", values="Freq")
    else:
        w = t1.set_index("policy")[[c for c in t1.columns if c.startswith("END_")]]
    order = [p for p in ["aggressive", "conservative", "random"] if p in w.index]
    w = w.loc[order]
    ax = w.plot(kind="barh", stacked=True, figsize=(9, 4), colormap="viridis")
    ax.set_xlabel("比例（%）")
    ax.set_ylabel("策略")
    ax.set_title("三種策略的結局比例（END_0~END_5）")
    ax.legend([ENDING_NAME.get(c, c) for c in w.columns], bbox_to_anchor=(1.01, 1), loc="upper left")
    plt.tight_layout()
    plt.savefig(d / "py_ending_by_policy.png", dpi=150)
    plt.close()
    print("已存：py_ending_by_policy.png")

# ---------- 圖 2：三朝比較 ----------
t2 = read("table2_era_summary.csv")
if t2 is not None:
    fig, ax = plt.subplots(1, 2, figsize=(9, 4))
    ax[0].bar(t2["era"], t2["mean_final"])
    ax[0].set_title("各朝代平均最終分數（存活者）")
    ax[1].bar(t2["era"], t2["early_out_pct"], color="#c0392b")
    ax[1].set_title("各朝代提前出局率（%）")
    plt.tight_layout()
    plt.savefig(d / "py_era_compare.png", dpi=150)
    plt.close()
    print("已存：py_era_compare.png")

# ---------- 圖 3：階級 × 性別 ----------
t3 = read("table3_tier_gender_summary.csv")
if t3 is not None:
    t3 = t3.sort_values("early_out_pct")
    fig, ax = plt.subplots(figsize=(8, max(3, 0.4 * len(t3))))
    ax.barh(t3["tier_gender"], t3["early_out_pct"], color="#e69f00")
    ax.set_xlabel("提前出局率（%）")
    ax.set_title("各階層 × 性別提前出局率")
    plt.tight_layout()
    plt.savefig(d / "py_tier_gender.png", dpi=150)
    plt.close()
    print("已存：py_tier_gender.png")

print("完成")
