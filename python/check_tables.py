"""檢核 data/v2.0 的六張資料表（eras、roles、traits_pool、events、choices、endings）

怎麼用：用 Spyder、VS Code 或 Jupyter 打開這個檔案，按「執行（Run）」即可，不用打指令。
程式會自動找到專案資料夾裡的 data/v2.0，讀取六個 *_2.0.csv，
然後把「通過」或「問題」一行一行印出來。
這支程式只檢查，不會修改任何資料。
"""
import sys
from pathlib import Path
import pandas as pd

# ---------- 自動找 data/v2.0 ----------
if len(sys.argv) > 1:                      # 有給路徑就用給的
    d = Path(sys.argv[1])
else:
    try:                                   # python 資料夾的上一層 / data / v2.0
        d = Path(__file__).resolve().parent.parent / "data" / "v2.0"
    except NameError:                      # Jupyter 沒有 __file__
        d = Path("data") / "v2.0"
        if not d.exists():
            d = Path("..") / "data" / "v2.0"

print("讀取資料夾：", d.resolve(), "\n")

NAMES = ["eras", "roles", "traits_pool", "events", "choices", "endings"]
tables = {}
for n in NAMES:
    f = d / f"{n}_2.0.csv"
    if not f.exists():
        print(f"找不到 {f.name}，請確認檔案在 {d}")
        if n != "eras":                    # R 程式沒有 eras 檔時會用內建三朝各 1/3
            sys.exit(1)
        continue
    tables[n] = pd.read_csv(f, encoding="utf-8-sig")      # utf-8-sig 可處理 Excel 另存的 CSV
    tables[n].columns = tables[n].columns.str.strip()

problems = []
def check(ok, msg):
    print(("通過  " if ok else "問題  ") + msg)
    if not ok:
        problems.append(msg)

def has_cols(name, cols):
    miss = [c for c in cols if c not in tables[name].columns]
    if miss:
        check(False, f"{name}_2.0.csv 缺少欄位：{miss}")
        return False
    return True

roles, traits = tables["roles"], tables["traits_pool"]
events, choices, endings = tables["events"], tables["choices"], tables["endings"]

# 1 機率加總是否為 1（R 程式會自動正規化，但加總不是 1 通常代表表格有誤）
if "eras" in tables and has_cols("eras", ["era_id", "prob"]):
    s = tables["eras"]["prob"].sum()
    check(abs(s - 1) < 1e-6, f"eras：prob 加總 = {s:.3f}")
if has_cols("traits_pool", ["prob"]):
    s = traits["prob"].sum()
    check(abs(s - 1) < 1e-6, f"traits_pool：prob 加總 = {s:.3f}")
if has_cols("roles", ["gender", "prob", "tier_group", "init_status", "infant_death_prob"]):
    for g, s in roles.groupby("gender")["prob"].sum().items():
        check(abs(s - 1) < 1e-6, f"roles（{g}）：prob 加總 = {s:.3f}")
    # 2 夭折機率、初始分數
    p = pd.to_numeric(roles["infant_death_prob"], errors="coerce").fillna(0)
    check(p.between(0, 1).all(), "roles：infant_death_prob 都在 0 到 1")
    check(pd.to_numeric(roles["init_status"], errors="coerce").notna().all(),
          "roles：init_status 都是數字")

# 3 特質表欄位
if has_cols("traits_pool", ["win_prob_mod", "win_bonus", "lose_penalty_mod", "early_out_shield"]):
    m = pd.to_numeric(traits["win_prob_mod"], errors="coerce")
    check(m.abs().max() <= 0.5, f"traits_pool：win_prob_mod 最大絕對值 = {m.abs().max():.2f}（超過 0.5 請確認）")

# 4 各朝代是否都有第 1 到第 8 關
if has_cols("events", ["event_id", "era_id", "stage_no"]):
    for era, grp in events.groupby("era_id"):
        st = sorted(grp["stage_no"].astype(int))
        check(st == list(range(1, 9)), f"events：{era} 的關卡編號 = {st}")
    check(events["event_id"].is_unique, "events：event_id 沒有重複")

# 5 每個事件是否有選項；每個性別是否有 A、B
if has_cols("choices", ["event_id", "gender", "choice_id", "win_prob", "status_win", "status_lose"]):
    cnt = choices.groupby(["event_id", "gender"])["choice_id"].apply(lambda s: sorted(s))
    bad = cnt[cnt.apply(lambda x: x != ["A", "B"])]
    check(len(bad) == 0, f"choices：不是 A、B 各一個的（事件, 性別）組合數 = {len(bad)}")
    if len(bad):
        print("      ", list(bad.index)[:10])
    if "event_id" in events.columns:
        missing = set(events["event_id"]) - set(choices["event_id"])
        check(len(missing) == 0, f"沒有任何選項的事件 = {sorted(missing)}")
    check(choices["win_prob"].between(0, 1).all(), "choices：win_prob 都在 0 到 1")
    check((choices["status_win"] >= choices["status_lose"]).all(),
          "choices：status_win 都 ≥ status_lose")

# 6 結局表
if has_cols("endings", ["ending_id", "ending_type", "min_score", "max_score"]):
    ids = set(endings["ending_id"])
    need = {f"END_{i}" for i in range(6)}
    check(need <= ids, f"endings：END_0 到 END_5 是否齊全（缺：{sorted(need - ids)}）")
    comp = endings[endings["ending_type"] == "COMPLETED"].sort_values("min_score")
    gaps = [(a, b) for a, b in zip(comp["max_score"][:-1], comp["min_score"][1:]) if b != a + 1]
    check(len(gaps) == 0, f"endings：完成類結局的分數區間不連續處 = {gaps}")

print("\n共發現", len(problems), "個問題")
if not problems:
    print("資料表沒有發現問題。")
