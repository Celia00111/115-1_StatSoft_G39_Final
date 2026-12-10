
---
name: qing-data-validation-and-mobility-pipeline
description: Validate v3.0 Qing dynasty simulation CSV datasets with Python and run the R Monte Carlo simulation, bivariate association tests, logistic regression, and chart export pipeline for upward mobility (upward_mobile).
---

# 大清盛世 v3.0 資料品質檢核與翻身率分析管線（AI Skill）

## 1. 名稱與用途
* **技能名稱**：`qing-data-validation-and-mobility-pipeline`
* **用途**：在更新或調整《重生到大清盛世：我命由我不由天》v3.0 數值設定檔後，先以 Python 執行自動化資料品質檢核，通過後再由 R 執行 30,000 筆 Monte Carlo 模擬、雙變量關聯檢定（卡方檢定與 Cramér's V）、多變量二元羅吉斯回歸，並將英文標籤圖表匯出至 `output/v3.0/`。

## 2. 使用時機（適用情境）
* 每次修改 `data/v3.0/` 底下的任何參數 CSV 檔後，準備重新跑模擬與統計分析前。
* 每次調整翻身率（`upward_mobile`）計算規則、策略比例或隨機種子後，需要重現結果與更新圖表前。
* 將專案移至另一台電腦或新的資料夾路徑，需驗證跨環境可重現性時。

## 3. 輸入與輸出規範
* **輸入目錄與檔案**（皆以專案根目錄為基準定位，不寫死本機絕對路徑）：
  * `R script/v3.0.py`：Python 資料品質檢核腳本（使用內建 `csv` 與 `pathlib` 模組，不依賴外部套件）。
  * `R script/analysis_v3.0.R`：R 管線主程式，定義 `resolve_qing_project_dir()` 與 `run_qing_v3_pipeline()`。
  * `data/v3.0/eras_3.0.csv`
  * `data/v3.0/roles_3.0.csv`
  * `data/v3.0/traits_pool_3.0.csv`
  * `data/v3.0/events_3.0.csv`
  * `data/v3.0/choices_3.0.csv`
  * `data/v3.0/endings_3.0.csv`
* **輸出內容**：
  * **Console 檢核摘要**：各表列數、欄數、空值或 `NA` 計數、機率總和（`eras_3.0`、各性別 `roles_3.0`、`traits_pool_3.0`）、`choices_3.0` 的 `(event_id, gender)` 選項 `A/B` 配對完整性與 `win_prob` 範圍、`endings_3.0` 結局代號清單。
  * **Console 統計摘要**：全體開局樣本（N = 30,000）與可翻身分析母體（排除 `G_PALACE`，保留 `END_0` 與 `END_5`）的翻身率、各變項雙變量卡方檢定與 Cramér's V、二元羅吉斯回歸估計值與勝算比（OR）。
  * **圖表檔案**（匯出至 `output/v3.0/`）：
    * `tier_strategy_mobility_rate_v3.0.png`
    * `trait_mobility_rate_v3.0.png`
    * `logistic_or_forest_v3.0.png`

## 4. 執行步驟
1. 在 RStudio 開啟 `R script/analysis_v3.0.R`（若工作目錄未指向專案，先將工作目錄設為專案根目錄或 `R script/`）。
2. 執行整份 `R script/analysis_v3.0.R`，載入所需套件（`dplyr`、`tidyr`、`ggplot2`、`reticulate`）並定義 `resolve_qing_project_dir()` 與 `run_qing_v3_pipeline()`。
3. 在 R Console（確認為 R 提示字元 `>`，非 Python `>>>`）執行 `res_v3 <- run_qing_v3_pipeline(n_per_strategy = 10000, seed = 3000)`。
4. 管線自動定位專案根目錄並設定環境變數 `QING_PROJECT_ROOT`，先透過 `reticulate::source_python()` 執行 `R script/v3.0.py` 完成前置檢核，再執行 R 模擬、統計分析與圖表匯出。

## 5. 限制與禁止事項
* **資料型態與範圍限制**：僅適用於結構化 v3.0 參數 CSV 表格，不直接處理非結構化文字或未經欄位對應的外部原始資料。
* **分析母體限制**：翻身率（`upward_mobile`）預設排除 `G_PALACE`（因開局已達最高階，無向上跨階空間），並保留 `END_0`（幼年夭折）與 `END_5`（中途歸零）計入未翻身。
* **禁止事項**：
  * 嚴禁在缺少必要 CSV 檔案或欄位時硬行產出誤導性的統計圖表。
  * 技能僅負責自動化資料檢核、模擬與統計計算，**不可自行宣告統計結論或因果推論正確**，所有分析解釋與研究限制仍須由研究者審核。
* **版本說明**：本技能依「需安裝套件版」（`R script/analysis_v3.0.R`）撰寫，執行方式為步驟 3 手動呼叫 `run_qing_v3_pipeline()`。專案正式採用「不用安裝套件版」（`R script/analysis_v3.0_no_install.R`），該版以 Source 執行即自動完成資料檢核與統計分析，不需要步驟 3。

## 6. 驗證方式與失敗處理
* **通過驗證條件**：
  * 六張 CSV 皆印出 `[OK]` 且無缺漏必要欄位。
  * `eras_3.0.csv`、各性別 `roles_3.0.csv`、`traits_pool_3.0.csv` 之 `prob` 總和接近 `1.0000`。
  * `choices_3.0.csv` 檢查之 `(event_id, gender)` 配對中，`incomplete A/B pairs` 為 `0`。
  * `output/v3.0/` 成功產生三張 PNG 圖檔且無執行階段錯誤。
* **失敗處理規則**：
  * 若找不到專案根目錄或任一必要 CSV 檔，立即拋出 `FileNotFoundError` 或 `stop()` 中止流程，不沿用舊圖表冒充本次結果。
  * 若 `choices_3.0.csv` 缺少必要欄位，印出 `[WARN] choices_3.0 missing columns` 提醒並停止後續配對檢查。
  * 若遇到 Python 精簡快取環境無 `pip` 模組，優先使用 Python 內建模組（`csv`、`pathlib`）維持檢核不中斷。

## 7. 測試案例紀錄（含正常與異常／邊界案例）

### 測試案例 1：正常完整資料輸入（基準測試）
* **輸入條件**：使用專案內完整的 `data/v3.0/` 六張 CSV（每策略 `10,000` 筆，共 `30,000` 筆，`seed = 3000`），於 R Console 執行 `res_v3 <- run_qing_v3_pipeline()`。
* **預期結果**：六張 CSV 皆顯示 `[OK]`，機率總和為 `1.0000`，48 組 `(event, gender)` 配對皆完整（`incomplete A/B pairs: 0`），Console 印出雙變量檢定與羅吉斯回歸表，並在 `output/v3.0/` 生成三張圖檔。
* **實際驗證結果**：通過。成功完成六張 CSV 品質檢核、30,000 筆模擬與統計分析，並於 `output/v3.0/` 產出 `tier_strategy_mobility_rate_v3.0.png`、`trait_mobility_rate_v3.0.png` 與 `logistic_or_forest_v3.0.png`。

### 測試案例 2：異常／邊界輸入（缺少必要檔案）
* **輸入條件**：建立獨立測試目錄 `test_qing_bad`，複製 `v3.0.py` 與 `data/v3.0/` 後移除 `roles_3.0.csv`，並於 R Console 執行 `reticulate::source_python("~/Desktop/test_qing_bad/R script/v3.0.py")`。
* **預期結果**：缺少必要檔案時立即拋出 `FileNotFoundError` 中止執行，避免在缺漏參數下繼續跑分析。
* **實際驗證結果**：通過。執行後正確鎖定 `test_qing_bad/data/v3.0`，在完成 `eras_3.0.csv` 檢核後偵測缺少 `roles_3.0.csv`，隨即拋出 `FileNotFoundError: Missing required file: .../test_qing_bad/data/v3.0/roles_3.0.csv` 並中斷執行。

![測試案例 2 缺檔報錯截圖](assets/error_test_roles_missing.png)

## 8. 放置位置與啟用方法
* 放置位置：`docs/skills/qing-data-validation-and-mobility-pipeline/SKILL.md`，測試截圖放同層的 `assets/` 資料夾。
* 啟用方法：讓 AI Agent 讀取本 SKILL.md 與 `R script/v3.0.py`、`R script/analysis_v3.0.R`；當遇到第 2 節所述情境（修改參數表、調整翻身率規則、跨環境重現）時，依第 4 至 6 節的步驟與限制執行，並由研究者審核結果。（內容依呂思勤 12/10 提供之版本；使用的 AI 工具與實際操作方式待確認）