from pathlib import Path
import csv
import os

REQUIRED_FILES = [
    "eras_3.0.csv",
    "roles_3.0.csv",
    "traits_pool_3.0.csv",
    "events_3.0.csv",
    "choices_3.0.csv",
    "endings_3.0.csv",
]


def resolve_project_root(start_dir: Path | str | None = None) -> Path:
    search_bases: list[Path] = []

    if start_dir is not None and str(start_dir).strip() != "":
        search_bases.append(Path(start_dir).expanduser().resolve())

    if "__file__" in globals():
        search_bases.append(Path(__file__).expanduser().resolve().parent)

    search_bases.append(Path.cwd().expanduser().resolve())

    seen: set[Path] = set()
    for base in search_bases:
        for cand in [base, base.parent]:
            if cand in seen:
                continue
            seen.add(cand)
            if (cand / "data" / "v3.0" / "eras_3.0.csv").exists():
                return cand

    raise FileNotFoundError(
        "Cannot locate project root containing data/v3.0/eras_3.0.csv."
    )


def read_csv_rows(filepath: Path) -> list[dict[str, str]]:
    with filepath.open("r", encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)
        return [
            {k: (v.strip() if v is not None else "") for k, v in row.items()}
            for row in reader
        ]


def validate_v3_datasets(data_dir: Path) -> None:
    print(f"=== v3.0 CSV Quality Check | Dir: {data_dir} ===\n")

    tables: dict[str, list[dict[str, str]]] = {}
    for fname in REQUIRED_FILES:
        fpath = data_dir / fname
        if not fpath.exists():
            raise FileNotFoundError(f"Missing required file: {fpath}")
        rows = read_csv_rows(fpath)
        tables[fname] = rows
        cols = list(rows[0].keys()) if rows else []
        na_cnt = sum(
            1 for r in rows for v in r.values() if v == "" or v.upper() == "NA"
        )
        print(
            f"[OK] {fname:22s} | rows={len(rows):4d}, cols={len(cols):2d}, empty_or_NA={na_cnt}"
        )

    print("\n--- Probability & Logic Checks ---")

    # 1. eras_3.0 機率總和
    era_prob_sum = sum(float(r["prob"]) for r in tables["eras_3.0.csv"])
    print(f"eras_3.0 prob sum       : {era_prob_sum:.4f} (expected ~ 1.0000)")

    # 2. roles_3.0 各性別機率總和
    roles = tables["roles_3.0.csv"]
    for g in sorted({r["gender"] for r in roles}):
        g_sum = sum(float(r["prob"]) for r in roles if r["gender"] == g)
        print(f"roles_3.0 gender={g} prob : {g_sum:.4f} (expected ~ 1.0000)")

    # 3. traits_pool_3.0 機率總和
    trait_prob_sum = sum(float(r["prob"]) for r in tables["traits_pool_3.0.csv"])
    print(f"traits_pool_3.0 prob sum: {trait_prob_sum:.4f} (expected ~ 1.0000)")

    # 4. choices_3.0 必要欄位與每組 (event_id, gender) 是否有 A 與 B
    choices = tables["choices_3.0.csv"]
    if choices:
        req_cols = {
            "event_id",
            "gender",
            "choice_id",
            "win_prob",
            "win_delta",
            "lose_delta",
        }
        missing = req_cols - set(choices[0].keys())
        if missing:
            print(f"[WARN] choices_3.0 missing columns: {sorted(missing)}")
        else:
            pairs: dict[tuple[str, str], set[str]] = {}
            win_probs: list[float] = []
            for r in choices:
                key = (r["event_id"], r["gender"])
                pairs.setdefault(key, set()).add(r["choice_id"].strip().upper())
                win_probs.append(float(r["win_prob"]))
            incomplete = [k for k, v in pairs.items() if v != {"A", "B"}]
            print(
                f"choices_3.0 (event, gender) pairs checked: {len(pairs)}, "
                f"incomplete A/B pairs: {len(incomplete)}"
            )
            print(
                f"choices_3.0 win_prob range: [{min(win_probs):.3f}, {max(win_probs):.3f}]"
            )

    # 5. endings_3.0 結局代號檢查
    ending_ids = [r["ending_id"] for r in tables["endings_3.0.csv"]]
    print(f"endings_3.0 ending_ids  : {ending_ids}")


if __name__ == "__main__":
    env_root = os.environ.get("QING_PROJECT_ROOT")
    project_root = resolve_project_root(env_root if env_root else None)
    v3_dir = project_root / "data" / "v3.0"
    validate_v3_datasets(v3_dir)
