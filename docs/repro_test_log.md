# 非作者獨立重跑紀錄

## 第 1 次：12/09（Python 資料表檢核）

| 項目 | 內容 |
|---|---|
| 測試者 | 謝佳渝（非 Python 檢核程式作者） |
| 日期 | 12/09 |
| 作業系統與 R、Python 版本 | Windows 11；R 4.6.2；Python 3.13.18（經 R 的 reticulate 呼叫） |
| 下載的版本(ZIP 檔名或 commit) | 首次檢核讀到的是舊資料夾 115-1_StatSoft_G0-_Final-main (2)（資料表修正前版本）；修正後重新下載 115-1_StatSoft_G0-_Final-main (3).zip（12/09 下載，commit d8acc60）重跑 |
| 執行的指令 | 解壓縮 → Session → Restart R → Session → Set Working Directory → Choose Directory 選專案資料夾（點進去直到看得到 R script、data 等資料夾）→ 在Console輸入`reticulate::source_python("R script/v3.0.py")` |
| 結果(成功或哪裡失敗) | 成功執行，6 張表都讀到。檢核發現 endings_3.0.csv 有 11 列空白（empty_or_NA = 77）、events_3.0.csv 有 1 個空欄（empty_or_NA = 24）；修正後重跑，6 張表 empty_or_NA 全為 0 |
| 失敗後的修正 | 資料表修正（不影響 R 模擬結果）：刪除 endings_3.0.csv 多餘的 11 列空白、events_3.0.csv 多餘的空欄（6 欄→5 欄）。第 1 次上傳未成功刪除空白列，第 2 次上傳後重跑通過 |

## 第 2 次：12/09（R 模擬與分析）

| 項目 | 內容 |
|---|---|
| 測試者 | 謝佳渝（非 R 分析程式作者） |
| 日期 | 12/09 |
| 作業系統與 R、Python 版本 | Windows 11；R 4.6.2；Python 3.13.18（由 R 檔直接呼叫 python） |
| 下載的版本(ZIP 檔名或 commit) | 115-1_StatSoft_G0-_Final-main (3).zip（12/09 下載，commit d8acc60） |
| 執行的指令 | 解壓縮 → Session → Restart R → Session → Set Working Directory → Choose Directory 選專案資料夾（點進去直到看得到 R script、data 等資料夾）→ 在Console輸入`source("R script/analysis_v3.0(No need installation).R")` |
| 結果(成功或哪裡失敗) | 成功。Step 1 資料表檢核 6 張表 empty_or_NA 全為 0；Step 2 N = 28,455、整體翻身率 44.09%，與資料表修正前一致；圖表輸出到 output/v3.0/ |
| 失敗後的修正 | 第一次失敗：在 ZIP 預覽視窗直接打開 R 檔，找不到專案根資料夾 → 先完整解壓縮再執行。第二次失敗：舊的 QING_PROJECT_ROOT 還指到舊資料夾 → 重新啟動 R 後再執行 |

## 第 3 次：12/23（交件前最終版重跑）

| 項目 | 內容 |
|---|---|
| 測試者 | 謝佳渝（非 Python 檢核與 R 分析程式作者） |
| 日期 | 12/23 |
| 作業系統與 R、Python 版本 | Windows 11；R 4.6.2；Python 3.13.18（由 R 的 reticulate 呼叫） |
| 下載的版本(ZIP 檔名或 commit) | 115-1_StatSoft_G39_Final-main.zip（12/23 下載，commit a27afbf） |
| 執行的指令 | 解壓縮 → Session → Restart R → Set Working Directory 選專案資料夾 → 在 Console 輸入`reticulate::source_python("R script/v3.0.py")`，再輸入`source("R script/analysis_v3.0(No need installation).R")` |
| 結果(成功或哪裡失敗) | 成功。Python 檢核 6 張表 empty_or_NA 全為 0、機率加總皆為 1.0000、48 組 A/B 選項配對完整；R 分析 N = 28,455、整體翻身率 44.09%，與第 2 次一致；圖表輸出到 output/v3.0/ |
| 失敗後的修正 | 無（reticulate 顯示 Python 環境路徑提示 WARN，不影響執行結果） |

## 說明
- 要裝套件版（`analysis_v3.0.R`）由劉政鑫（非該版作者）重跑，並與不用安裝套件版比對結果一致（N = 28,455、整體翻身率 44.09%），比對過程見 `docs/ai_workflow.md`；未另留詳細執行紀錄。
- 對應的步驟：README 的「如何執行」章節（Python 檢核與 R 分析兩段）。
