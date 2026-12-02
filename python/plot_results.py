"""結果圖表：讀 R 輸出的 game_log.csv，畫出各組的結局比例。
用法：用 Spyder、VS Code 或 Jupyter 打開這個檔案，按「執行」即可。
圖會存到「專案資料夾/outputs」；欄位名稱若和你們的 game_log.csv 不同，只要改下面的設定區。
"""
from pathlib import Path
import pandas as pd
import matplotlib.pyplot as plt

# ===== 設定區（只需要改這裡）=====
LOG_FILE   = "game_log.csv"     # R 輸出的檔案，放在 outputs 資料夾
COL_ENDING = "ending_type"      # 結局類型欄位（INFANT_DEATH / EARLY_OUT / COMPLETED）
GROUP_COLS = {                  # 要比較的分組：欄位名稱 -> 圖上的標題
    "era_id": "朝代",
    "gender": "性別",
    "role_group": "社會群組",
}
# ==================================

plt.rcParams["font.sans-serif"] = ["Microsoft JhengHei", "PingFang TC", "Noto Sans CJK TC", "Arial Unicode MS", "sans-serif"]
plt.rcParams["axes.unicode_minus"] = False

try:
    out = Path(__file__).resolve().parent.parent / "outputs"
except NameError:                      # 在 Jupyter 裡沒有 __file__
    out = Path("outputs")

df = pd.read_csv(out / LOG_FILE)
print("讀到", len(df), "局，欄位：", list(df.columns))

need = [COL_ENDING] + list(GROUP_COLS)
missing = [c for c in need if c not in df.columns]
if missing:
    raise SystemExit(f"找不到這些欄位：{missing}\n請到設定區改成上面「欄位」裡實際的名稱。")

print("\n整體結局比例：")
print(df[COL_ENDING].value_counts(normalize=True).round(3))

for col, label in GROUP_COLS.items():
    n = df[col].value_counts()                                   # 各組局數（解讀比例時要看）
    prop = pd.crosstab(df[col], df[COL_ENDING], normalize="index")
    print(f"\n各{label}的結局比例（n 為局數）：")
    print(prop.round(3).assign(n=n))
    ax = prop.plot(kind="bar", stacked=True, figsize=(7, 4))
    ax.set_title(f"各{label}的結局比例")
    ax.set_xlabel(label)
    ax.set_ylabel("比例")
    ax.legend(title="結局類型", bbox_to_anchor=(1.02, 1), loc="upper left")
    plt.tight_layout()
    plt.savefig(out / f"ending_by_{col}.png", dpi=150)
    plt.show()
print("\n圖已存到", out)
