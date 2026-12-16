# AI Agent Workflow 設計與執行歷程

## 一、工作流架構與協作定位

在本專案《重生到大清盛世：我命由我不由天》v3.0 中，AI Agent 並非單次問答的工具，而是作為自動化檢核、管線串接與測試驗證的協作節點，與研究者（人工）形成分工：

- **AI 負責的任務**：依據自然語言需求與規格產生或修改資料品質檢核腳本（`v3.0.py`）、管線串接與統計分析腳本（`analysis_v3.0.R`）、技能規格書（`SKILL.md`），並在測試階段協助定位問題與提出修正方案。
- **人工把關的任務**：構思專案腳本細節、掌握研究問題與統計定義（如翻身率 `upward_mobile` 母體排除 `G_PALACE`、保留 `END_0` 與 `END_5`）、審核跨環境路徑與防呆邏輯、決定測試隔離方式，並對最終分析結論與研究限制負責。

### 流程圖

```mermaid
flowchart TD
    P["① 規劃（Plan）<br/>AI：草擬 Python 檢核＋R 模擬的分工與 SKILL.md 規格<br/>人工決策：翻身率計算口徑、先檢核後模擬"]
    R["② 審查（Review）<br/>AI：找出寫死路徑、依賴外部套件的風險<br/>人工決策：改用相對路徑、Python 只用內建模組"]
    C["③ 實作（Code）<br/>AI：產生 v3.0.py、analysis_v3.0.R、SKILL.md<br/>人工決策：收斂為單一入口、檢視網頁呈現"]
    T{"④ 測試（Test）<br/>正常完整資料＋缺檔異常<br/>結果符合預期？"}
    F["⑤ 修正（Reflect）<br/>AI：協助定位問題、提出修正方案<br/>人工決策：判斷原因、調整根目錄解析順序"]
    O["產出證據<br/>output/v3.0 三張圖、缺檔測試截圖"]
    P --> R --> C --> T
    T -- 否 --> F --> C
    T -- 是 --> O
```

## 二、五階段執行流程與人工決策點

### 1. 規劃（Plan）

- **執行內容**：確立 v3.0 管線採雙語言分工——由 Python 執行六張參數 CSV（`eras_3.0.csv`、`roles_3.0.csv`、`traits_pool_3.0.csv`、`events_3.0.csv`、`choices_3.0.csv`、`endings_3.0.csv`）的前置品質檢核，通過後再由 R 執行 30,000 筆 Monte Carlo 模擬、雙變量關聯檢定（卡方檢定與 Cramér's V）、多變量二元羅吉斯回歸與圖表匯出，並規劃 `SKILL.md` 規格。
- **人工決策點**：拍板翻身率計算口徑（排除開局即頂層的 `G_PALACE`，將 `END_0` 幼年夭折與 `END_5` 中途歸零納入未翻身），並確立「先檢核、後模擬」的防呆先後順序，避免髒資料直接進入統計模型。

### 2. 審查（Review）

- **執行內容**：檢視跨電腦執行與環境相依性風險，排查原本寫死本機絕對路徑或依賴外部套件可能導致的執行失敗。
- **人工決策點**：決定全面改用相對路徑定位專案根目錄，並要求 `v3.0.py` 僅使用 Python 內建模組（`csv`、`pathlib`、`os`），降低在不同電腦或精簡環境下因缺套件而卡關的風險。

### 3. 實作（Code）

- **執行內容**：實作 `resolve_project_root()` 與 `validate_v3_datasets()` 完成缺檔中斷、空值統計、機率總和與 `(event_id, gender)` 選項 A/B 配對檢查；在 R 端以 `run_qing_v3_pipeline()` 透過 reticulate 呼叫 Python 檢核後銜接模擬與畫圖，並同步更新網頁首頁 UI 文案與 `SKILL.md` 第 1～8 節內容。
- **人工決策點**：要求將檢核、模擬與出圖收斂為單一入口呼叫，並親自檢視網頁首頁呈現，決定精簡頁尾文字以維持介面乾淨。

### 4. 測試（Test）

- **執行內容**：設計並執行兩組測試案例——正常完整資料基準測試（`n_per_strategy = 10000`、`seed = 3000`）與缺檔異常邊界測試（在隔離目錄移除 `roles_3.0.csv` 後執行檢核）。
- **人工決策點**：刻意建立獨立測試資料夾 `test_qing_bad` 進行缺檔測試，而不是直接在正式 `data/v3.0/` 刪檔，確保正式資料與輸出不被破壞。

### 5. 修正（Reflect）

- **執行內容**：針對測試過程中出現的路徑搜尋誤判正式專案目錄、以及 RStudio Console 停留在 Python `>>>` 模式或 `Browse[1]>` 除錯狀態造成的指令誤植進行調整與重測。
- **人工決策點**：從報錯輸出路徑察覺目錄搜尋優先序問題後，決定調整根目錄解析順序；完成異常測試截圖存證後，清理暫存測試目錄並重新執行正常管線確認最終產出完整。

## 三、產出證據清單

| 對應階段 | 產出證據名稱／位置 | 證據說明 |
|---|---|---|
| 規劃與規範 | `docs/skills/qing-data-validation-and-mobility-pipeline/SKILL.md`（第 1～8 節） | 定義技能用途、適用情境、放置位置、啟用方式、限制禁止事項、失敗處理與測試紀錄 |
| 審查與實作 | `R script/v3.0.py` | 實作專案根目錄解析與六張 CSV 品質檢核，缺檔時拋出 `FileNotFoundError` |
| 審查與實作 | `R script/analysis_v3.0.R` | 實作 `resolve_qing_project_dir()` 與 `run_qing_v3_pipeline()` 串接檢核、模擬、統計與出圖 |
| 實作 | `R script/game_v1.0.R`、`R script/game_v2.0.R`、`game/index.html` | 提出不同版本的程式碼，並逐版擴寫和改進，最終提出 html 版互動遊戲 |
| 測試與修正 | `output/v3.0/python_check_before.txt`、`output/v3.0/python_check_after.txt` | Python 檢核發現 `events_3.0.csv`、`endings_3.0.csv` 有空白欄位；修正資料表後重新檢核，全部 `empty_or_NA=0` |
| 測試與修正 | `docs/skills/qing-data-validation-and-mobility-pipeline/assets/error_test_roles_missing.png` | 缺檔異常測試實際報錯截圖，證明遇到缺檔會立即中斷流程 |
| 測試與修正 | `output/v3.0/*.png` | 正常基準測試產出的三張統計圖表（`tier_strategy_mobility_rate_v3.0.png`、`trait_mobility_rate_v3.0.png`、`logistic_or_forest_v3.0.png`） |
| 修正 | `R script/analysis_v3.0(No need installation).R` | 以 AI 協助將原始版改寫為只用 R 內建功能的正式版（直接呼叫電腦中的 Python 做檢核），降低他人重跑時的安裝門檻；人工比對兩版結果一致（N＝28,455、翻身率 44.09%） |
