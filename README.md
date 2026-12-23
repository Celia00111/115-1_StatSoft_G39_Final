# 重生到大清盛世：我命由我不由天

115-1 程式設計與統計軟體｜期末專題｜組別：G39(第39組)

以清代（康、雍、乾）為背景的機率人生遊戲，將朝代、性別、出生階級與特質設為變因，透過抽樣與模擬，比較不同設定與選擇策略下的「翻身」機率。

**功能範圍**：本專案包含三個部分：(1) 網頁版互動遊戲（JavaScript)；(2) 資料表檢核（Python）；(3) 模擬與統計分析（R）。

- **交件版本**：[final-v1.0](https://github.com/Celia00111/115-1_StatSoft_G39_Final/releases/tag/final-v1.0)（commit `2329e27`）

## 我們要回答的問題
不同的朝代、性別、特質與選擇策略，如何影響「翻身」的機率？（出生階級作為控制變數，同時比較各階級的翻身率。）
- **翻身**：最後的結局等級高於出生階級。夭折（END_0）與中途傾覆（END_5）算翻身失敗。
- **分析對象**：宮廷階級（G_PALACE）已是最高階級，無法再往上，所以排除；30,000 局中納入 28,455 局。

## 快速連結

[工作清單(Issues)](../../issues)｜[程式碼與資料](#資料夾說明)｜[如何執行](#如何執行)｜[使用說明](docs/user_manual.docx)

## 成員與分工
| 工作角色 | 負責人 | 查證人 |
|---|---|---|
| ① 問題與統計設計 | 黃俞嘉 | 劉政鑫 |
| ② 資料與程式實作 | 呂思勤 | 黃俞嘉 |
| ③ 測試與 AI 協作 | 劉政鑫 | 謝佳渝 |
| ④ 整合與溝通 | 謝佳渝 | 呂思勤 |
> 注意:上表是各項工作的大致分配。每項工作實際由誰完成,以 [Issues](../../issues) 的認領與查證紀錄為準。

## 重要日期（組內約定+期末報告指引規定）
| 日期 | 要完成的事 |
|---|---|
| 12/03 | AI workflow 圖、基準方法、第一個驗證案例 |
| 12/07 | （組內約定）遊戲程式定稿 |
| 12/11 23:59 | AI skill 兩次使用案例、prompt 與修正紀錄 |
| 12/17 | （組內約定）完整測試（獨立重跑、網站、簡報與影片草稿、權利檢查） |
| 12/18 23:59 | 成果定稿（完整成果包、同版 repo release final-v1.0、同意書） |
| 12/24 | 全班互評（含本組） |
| 12/27 23:59 | 個人反思 |

## 目前進度

- [x] 決定主題與朝代變因
- [x] 第一版、第二版遊戲（R）
- [x] 第三版資料表（`data/v3.0/`，6 張）
- [x] 第三版遊戲（JavaScript）與後台遊玩紀錄
- [x] R 模擬與統計分析（三種策略 × 各 10,000 局）
- [x] Python 資料表檢核（`R script/v3.0.py`）
- [x] 非作者獨立重跑：R 分析、Python 檢核（見 `docs/repro_test_log.md`）
- [x] 歷史考證（另以獨立 Excel 查證朝代、角色、事件、選項）
- [ ] 報告、簡報、影片

## 資料夾說明

| 位置 | 放什麼 |
|---|---|
| `data/v1.0/` | 第一版遊戲的 6 張資料表（`*.csv`） |
| `data/v2.0/` | 第二版遊戲的 6 張資料表（`*_2.0.csv`） |
| `data/v3.0/` | 第三版（最終版）遊戲的 6 張資料表（`*_3.0.csv`） |
| `R script/` | R 與 Python 程式：`analysis_v3.0(No need installation).R`（正式版，最終版模擬與統計分析）、`analysis_v3.0.R`（原始版，需安裝套件）、`v3.0.py`（Python 資料表檢核）、`game_v1.0.R`、`game_v2.0.R`（前兩版 R 遊戲，僅作版本紀錄） |
| `output/v1.0/`、`output/v2.0/`、`output/v3.0/` | 各版本的分析結果；v3.0 含 R 分析輸出的數據和圖，以及資料表修正前後的 Python 檢核輸出（`python_check_before.txt`、`python_check_after.txt`） |
| `docs/` | 使用說明（`user_manual.docx`）、會議記錄、AI 使用紀錄（含 vibe coding)、除錯紀錄、AI workflow、簡單基準與驗證案例、提案表、分工表、資料字典、資料表與程式版本變化、授權清單、重跑紀錄、GitHub 操作手冊、歷史考證 Excel，另有 `skills/` 放 AI skill 文件  |
| `report/` | 期末報告（Word 與 PDF） |
| `slides/` | 期末簡報（PPTX 與 PDF） |
| `video/` | 影片連結、字幕與文字稿 |
| `game/` | 第三版遊戲（`index.html`）與後台說明（`backend/`） |

最終採用（v3.0）資料表的欄位說明請看 [`docs/data_dictionary.md`](docs/data_dictionary.md)，資料表與程式版本變化請看 [`docs/changelog.md`](docs/changelog.md)。

## 遊戲網站

- 遊戲網址：[點此開啟遊戲](https://sites.google.com/view/rebirth-to-the-qing-dynasty/full-page-embed)
- 遊戲程式：`game/`
- 後台遊玩紀錄：遊戲會匿名記錄玩家每一關的選擇與結局，不記錄姓名、學號、帳號、IP 等個人資訊。資料僅供課堂探索分析，不屬於主要成果，樣本不具代表性。

## 交件版本

- 版本：`final-v1.0`
- Commit SHA：（建立 release 後填入）
- 下載：[final-v1.0 Release](../../releases/tag/final-v1.0)

## 環境與預期結果

### R 分析

| 項目 | Windows |
|---|---|
| 作業系統版本 | Windows 11 |
| R 版本 | 4.6.2 |
| 測試者 | 謝佳渝 |
| 執行時間 | 約 76 秒（含 Python 資料表檢核） |
| 測試結果 | 成功（N = 28,455、整體翻身率 44.09%） |

### Python 資料表檢核

| 項目 | Windows |
|---|---|
| 作業系統版本 | Windows 11 |
| Python 版本 | 3.13.18 |
| 測試者 | 謝佳渝 |
| 執行時間 | 約 6 秒 |
| 測試結果 | 成功（6 張表全部出現 OK，且 empty_or_NA=0） |

### 預期結果

| 項目 | 照步驟執行後應該看到 |
|---|---|
| R 分析 | N = 28,455；整體翻身率 44.09%；策略翻身率 All_B 57.83%、Mixed_50 41.76%、All_A 32.72%；圖表輸出到 `output/v3.0/`（3 張） |
| Python 資料表檢核 | 6 張表全部出現 `[OK]`，`empty_or_NA=0`；各項機率加總為 1.0000；選項 A/B 不成對 0 組；勝率範圍 0.440 到 0.824 |

- **隨機種子與亂數方法**：`seed = 3000`；每種策略模擬 10,000 局（共 30,000 局）。亂數方法為 R 預設（`Mersenne-Twister`、`Inversion`、`Rejection`），完整環境見 [`output/sessionInfo.txt`](output/sessionInfo.txt)。
- **數值容差**：相同 seed 與相同程式，在同一台電腦的結果完全一致。換電腦重跑時，以「翻身率到小數點後兩位與上表一致」為通過標準；我們只在 Windows 11、R 4.6.2 測試過。
- **成本與使用限制**：全部免費，不需要帳號或 API。遊戲與資料僅供課堂學習與展示。
- **離線備援**：
  - R 分析：ZIP 下載後不需要網路，可離線執行。
  - Python 檢核：第一次需要網路下載 Python。離線時可以改成：(1) 先在有網路的地方執行一次；或 (2) 先自行安裝 Python，再照「二、模擬與統計分析（R）」的步驟執行正式版 R，它會呼叫電腦裡的 Python 做檢核。電腦沒有 Python 時，檢核會被跳過，分析照常執行。
  - 結果對照：`output/v3.0/` 已附上我們跑出的圖，無法重跑時可以先對照。
  - 網頁遊戲：需要網路才能正常顯示。沒有網路時，可以看影片裡的遊戲畫面。
- **測試方法**：非作者以下載的 ZIP 依 README 重跑，包含 Python 資料表檢核（空值、機率加總、選項 A/B 配對）與 R 分析。
- **環境鎖定**：正式版（`analysis_v3.0(No need installation).R`）只用 R 內建功能，不需要安裝套件，所以沒有 R 的套件清單檔（`renv.lock`）；R 版本、作業系統與亂數方法記錄在 [`output/sessionInfo.txt`](output/sessionInfo.txt)。「一、資料表檢核」是在 R 裡用 reticulate 套件啟動 Python 程式，所以要先安裝 reticulate（安裝方式見該節）；Python 程式本身只用內建模組（`pathlib`、`csv`、`os`），不需要另外 `pip install`，說明見 [`requirements.txt`](requirements.txt)。

## 已知問題

- 執行 R 分析時，程式會先清空 `output/v3.0/` 再重新輸出；若有手動放進去的檔案，重跑前請先備份。
- 分析程式有兩份：正式版為不用安裝套件版（`R script/analysis_v3.0(No need installation).R`）；另一份為原始版（需安裝 dplyr、tidyr、ggplot2、reticulate），僅供對照，執行步驟見 [AI skill 文件](docs/skills/qing-data-validation-and-mobility-pipeline/SKILL.md)第 4 節「執行步驟」。

## 如何執行

> 第一次使用請先看 [使用說明](docs/user_manual.docx)：包含遊戲操作與程式執行步驟。

### 事前準備(只做一次)
1. 安裝 R 與 RStudio。
2. 在本頁按綠色 **Code → Download ZIP**，下載後**完整解壓縮**（Windows：右鍵 → 全部解壓縮；Mac：連點兩下）。**不要**直接在 ZIP 預覽視窗裡打開檔案，會找不到專案資料夾。
3. 打開解壓縮後的資料夾，確認看得到 `data/v3.0/`，裡面有 6 個檔案：
   `eras_3.0.csv`、`roles_3.0.csv`、`traits_pool_3.0.csv`、`events_3.0.csv`、`choices_3.0.csv`、`endings_3.0.csv`

> 下面的指令只複製文字本身，不要連反引號 ` 一起複製。

### 一、資料表檢核（Python）

檢查 `data/v3.0/` 的 6 張 CSV：有沒有空白或缺漏、機率加總是否為 1、選項 A/B 是否成對。

1. 打開 RStudio，選單 **Session → Restart R**。
2. **Session → Set Working Directory → Choose Directory**，選解壓縮後的專案資料夾（要點進去，直到看得到 `R script`、`data` 等資料夾才對）。
3. （第一次使用才需要）先在 Console 輸入 `install.packages("reticulate")`，安裝 reticulate 套件。
4. 在 Console 輸入並按 Enter：`reticulate::source_python("R script/v3.0.py")`
5. 第一次執行時，reticulate 會自動下載 Python，需要網路，請等一下。
6. 成功時，6 張表全部出現 `[OK]`，且 empty_or_NA=0。

### 二、模擬與統計分析（R）

這個程式會：
1. 讀取 `data/v3.0/` 的 6 張資料表，依遊戲規則模擬 30,000 局（All_B、Mixed_50、All_A 各 10,000 局）
2. 排除宮廷階級後，判定每一局是否「翻身」
3. 雙變數分析：策略、朝代、性別、出生階級、特質的翻身率，附卡方檢定、Cramér's V、95% 信賴區間
4. 邏輯式迴歸，計算各因素的勝算比（OR），並輸出 3 張圖

執行方式：
1. 選單 **Session → Restart R**。
2. **Session → Set Working Directory → Choose Directory**，選解壓縮後的專案資料夾（要點進去，直到看得到 `R script`、`data` 等資料夾才對）。
3. 在 Console 輸入並按 Enter：`source("R script/analysis_v3.0(No need installation).R")`
4. 等 Console 跑完（約 76 秒），結果會印在 Console，圖表存到 `output/v3.0/`。

Console 應看到 `N = 28455`、`Effective mobility = 44.09%`、各因素的翻身率表、勝算比表，最後一行 `All v3.0 charts saved to: ...output\v3.0`。

這個檔案只用 R 內建功能，不需要安裝任何套件。它開頭會順便呼叫電腦裡的 Python 做一次「一、資料表檢核」；電腦沒有 Python 時會顯示 `Skip Python check`，分析照常執行。

> 想使用原始版（需安裝套件），請看 [AI skill 文件](docs/skills/qing-data-validation-and-mobility-pipeline/SKILL.md) 第 4 節「執行步驟」。

### 查看結果（在 `output/v3.0/`）

| 檔案 | 內容 |
|---|---|
| `tier_strategy_mobility_rate_v3.0.png` | 各階級、各策略的翻身率 |
| `trait_mobility_rate_v3.0.png` | 各特質的翻身率 |
| `logistic_or_forest_v3.0.png` | 邏輯式迴歸的勝算比（OR）森林圖 |
| `run_qing_v3_pipeline_before_fix.pdf` | 第三版第一次完整執行的 Console 輸出（資料表修正前），結果分析依此撰寫。當時 `events_3.0.csv`、`endings_3.0.csv` 有空白欄位，修正後重跑，N 與翻身率不變；修正前後的檢核比較見 `python_check_before.txt`、`python_check_after.txt`。 |

### 玩遊戲
遊戲為網頁版（JavaScript），請由[遊戲網站](#遊戲網站)的網址開啟。前兩版遊戲是 R 程式（`R script/game_v1.0.R`、`game_v2.0.R`），僅作為版本紀錄。

### 常見錯誤

| 看到的訊息 | 原因 | 怎麼辦 |
|---|---|---|
| `Cannot locate project root` | 在 ZIP 預覽視窗打開檔案，或工作資料夾選錯 | 先完整解壓縮，再重新「Set Working Directory」選專案資料夾 |
| 結果裡 `Dir:` 顯示的路徑不是你現在的專案資料夾 | 之前跑過別份（舊的）專案，R 還記得舊資料夾的位置 | 選單 **Session → Restart R**，再從「設定工作目錄」那步重新做一次 |

## 資料來源與授權

- **授權**：程式碼採 MIT License；資料、圖表、報告、簡報採 CC BY-NC 4.0。
- 資料表（`data/v3.0/`）是遊戲用的參數，不是外部下載的資料集。內容由組員與 AI 協作產生：AI 協助產生劇情、選項與參數的草稿，組員依史實檢查與調整。AI 的使用紀錄見 [`docs/AI_usage_log.docx`](docs/AI_usage_log.docx)。
- 參數分兩類：「史料＋出處」與「設計假設」。史料出處（朝代、角色、事件、選項）整理成歷史考證資料，放在書面報告最後面（`report/`）；完整表格見 [`docs/historical_check.xlsx`](docs/historical_check.xlsx)。尚未查證的一律視為設計假設。
- 本專案使用的第三方素材與授權，見 [docs/license_list.docx](docs/license_list.docx)。
- 資料全部可公開，沒有受限資料，因此不需要另外提供取得程序或合成示例。

## 協作規則
1. 每項工作都有 Issue，認領後再做；完成後在 Issue 貼連結，由查證人留言確認再關閉。
2. 上傳時 Commit 說明要寫清楚做了什麼。
3. 不上傳密碼、個資、組內互評與個人反思；影片只放連結。
4. 每次使用 AI 都記錄到 docs 的 AI 使用紀錄。
