"""參數表檢核
用法：用 Spyder、VS Code 或 Jupyter 打開這個檔案，按「執行」即可。
程式會自動到「專案資料夾/data」讀取六個 CSV（eras、roles、traits_pool、events、choices、endings）。
"""
import sys
from pathlib import Path
import pandas as pd

# 自動找 data 資料夾：優先用命令列給的路徑，否則用「這個檔案的上一層/data」
if len(sys.argv) > 1:
    d = Path(sys.argv[1])
else:
    try:
        d = Path(__file__).resolve().parent.parent / "data"
    except NameError:                      # 在 Jupyter 裡沒有 __file__
        d = Path("data")

eras    = pd.read_csv(d / "eras.csv")
roles   = pd.read_csv(d / "roles.csv")
traits  = pd.read_csv(d / "traits_pool.csv")
events  = pd.read_csv(d / "events.csv")
choices = pd.read_csv(d / "choices.csv")
endings = pd.read_csv(d / "endings.csv")

problems = []
def check(ok, msg):
    print(("通過  " if ok else "問題  ") + msg)
    if not ok:
        problems.append(msg)

# 1 機率加總是否為 1
check(abs(eras["prob"].sum() - 1) < 1e-9, f"eras prob 加總 = {eras['prob'].sum():.3f}")
check(abs(traits["prob"].sum() - 1) < 1e-9, f"traits prob 加總 = {traits['prob'].sum():.3f}")
for g, s in roles.groupby("gender")["prob"].sum().items():
    check(abs(s - 1) < 1e-9, f"roles（{g}）prob 加總 = {s:.3f}")

# 2 各朝代是否都有第 1 到第 8 關，且每關只有一個事件
for era, grp in events.groupby("era_id"):
    ok = sorted(grp["stage_no"]) == list(range(1, 9))
    check(ok, f"{era} 的關卡編號 = {sorted(grp['stage_no'])}")

# 3 每個事件、每個性別是否都有 A、B 兩個選項
cnt = choices.groupby(["event_id", "gender"])["choice_id"].apply(lambda s: sorted(s))
bad = cnt[cnt.apply(lambda x: x != ["A", "B"])]
check(len(bad) == 0, f"選項不是 A、B 各一個的組合數 = {len(bad)}")
missing = set(events["event_id"]) - set(choices["event_id"])
check(len(missing) == 0, f"沒有任何選項的事件 = {sorted(missing)}")

# 4 勝率是否在 0 到 1 之間
check(choices["win_prob"].between(0, 1).all(), "choices 的 win_prob 都在 0 到 1")

# 5 結局分數區間：已完成類是否連續、不重疊
comp = endings[endings["ending_type"] == "COMPLETED"].sort_values("min_score")
gaps = [(a, b) for a, b in zip(comp["max_score"][:-1], comp["min_score"][1:]) if b != a + 1]
check(len(gaps) == 0, f"結局區間不連續處 = {gaps}")

print("\n共發現", len(problems), "個問題")
