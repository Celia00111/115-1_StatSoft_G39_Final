# 重生到大清盛世：我命由我不由天

115-1 程式設計與統計軟體｜期末專題｜組別：G0?

以清代（康、雍、乾）為背景的機率人生遊戲，將朝代、性別、出生階級與特質設為變因，透過抽樣與模擬，比較不同設定與選擇策略下的「翻身」機率。

## 我們要回答的問題
不同的朝代、性別、特質與選擇策略，如何影響「翻身」的機率？（出生階級作為控制變數，同時比較各階級的翻身率。）
- **翻身**：最後的結局等級高於出生階級。夭折（END_0）與中途傾覆（END_5）算沒有翻身。
- **分析對象**：宮廷階級（G_PALACE）已是最高階級，無法再往上，所以排除；30,000 局中納入 28,455 局。
- 機率與分數的歷史考證仍在進行中，結果僅為模型內部比較，不代表歷史真實。

## 快速連結

[工作清單(Issues)](../../issues)｜[程式碼與資料](#資料夾說明)｜[如何執行](#如何執行)

## 成員與分工
| 工作角色 | 負責人 | 查證人 |
|---|---|---|
| ① 問題與統計設計 | 黃俞嘉 | 劉政鑫 |
| ② 資料與程式實作 | 呂思勤 | 黃俞嘉 |
| ③ 測試與 AI 協作 | 劉政鑫 | 謝佳渝 |
| ④ 整合與溝通 | 謝佳渝 | 呂思勤 |
> 注意:上表是各項工作的大致分配。每項工作實際由誰完成,以 [Issues](../../issues) 的認領與查證紀錄為準。

## 重要日期
| 日期 | 要完成的事 |
|---|---|
| 12/03 | AI workflow 圖、基準方法、第一個驗證案例 |
| 12/07 | 遊戲程式定稿 |
| 12/11 23:59 | AI skill 兩次使用案例、prompt 與修正紀錄 |
| 12/18 23:59 | 成果定稿（非作者獨立重跑、網站、簡報與影片草稿 final-v1.0） |
| 12/27 23:59 | 個人反思 |

## 目前進度

- [x] 決定主題與朝代變因
- [x] 第一版、第二版遊戲（R）
- [x] 第三版資料表（`data/v3.0/`，6 張）
- [x] 第三版遊戲（JavaScript）與後台遊玩紀錄
- [x] R 模擬與統計分析（三種策略 × 各 10,000 局）
- [x] Python 資料表檢核（`R script/v3.0.py`）
- [x] 非作者獨立重跑：R 分析、Python 檢核（見 `docs/repro_test_log.md`）
- [ ] 非作者獨立重跑：遊戲網站
- [ ] 歷史考證（資料表新增「歷史考證」欄）
- [ ] 報告、簡報、影片

## 資料夾說明

| 位置 | 放什麼 |
|---|---|
| `data/v1.0/` | 第一版遊戲的 6 張資料表（`*.csv`） |
| `data/v2.0/` | 第二版遊戲的 6 張資料表（`*_2.0.csv`） |
| `data/v3.0/` | 第三版（最終版）遊戲的 6 張資料表（`*_3.0.csv`） |
| `R script/` | R 與 Python 程式：`analysis _v3.0(No need installation).R`（最終版模擬與統計分析）、`analysis _v3.0.R`（需安裝套件的版本）、`v3.0.py`（Python 資料表檢核）、`game_v1.0.R`、`game_v2.0.R`（前兩版 R 遊戲，僅作版本紀錄） |
| `python/` | 說明檔（Python 檢核程式本體在 `R script/v3.0.py`） |
| `output/v1.0/`、`output/v2.0/`、`output/v3.0/` | 各版本的分析結果；v3.0 含 R 分析輸出的圖，以及資料表修正前後的 Python 檢核輸出（`python_check_before.txt`、`python_check_after.txt`） |
| `docs/` | 會議記錄、AI 使用紀錄（含 vibe coding)、分工表、資料字典、版本變更紀錄、重跑紀錄、GitHub 操作手冊，另有 `skills/` 放 AI skill 文件  |
| `report/` | 期末報告（Word 與 PDF） |
| `slides/` | 期末簡報（PPTX 與 PDF） |
| `video/` | 影片連結、字幕與文字稿 |

最終採用（v3.0）資料表的欄位說明請看 [`docs/data_dictionary.md`](docs/data_dictionary.md)，版本差異請看 [`docs/changelog.md`](docs/changelog.md)。

# 遊戲網站

- 遊戲網址：[點此開啟遊戲](https://sites.google.com/view/rebirth-to-the-qing-dynasty/full-page-embed)
- 遊戲程式：`game/`
- 後台遊玩紀錄：：遊戲會匿名記錄玩家每一關的選擇與結局，不記錄姓名、學號、帳號、IP 等個人資訊。資料僅供課堂探索分析，不屬於主要成果，樣本不具代表性。
- 後台位置與權限：＿＿（請呂思勤填寫）

## 環境與預期結果

### R 分析

| 項目 | Windows | Mac |
|---|---|---|
| 作業系統版本 | Windows ＿＿ | 未測試 |
| R 版本 | 4.6.2 | ＿＿ |
| 測試者 | 謝佳渝 | ＿＿ |
| 執行時間 | 約 ＿＿ 秒（含 Python 資料表檢核） | 約 ＿＿ 秒 |
| 測試結果 | 成功（N = 28,455、整體翻身率 44.09%） | ＿＿ |

### Python 資料表檢核

| 項目 | Windows | Mac |
|---|---|---|
| 作業系統版本 | Windows ＿＿ | 未測試 |
| Python 版本 | 3.13.18 | ＿＿ |
| 測試者 | 謝佳渝 | ＿＿ |
| 執行時間 | 約 ＿＿ 秒 | 約 ＿＿ 秒 |
| 測試結果 | 成功（6 張表 `empty_or_NA=0`） | ＿＿ |

### 遊戲網站

| 項目 | Windows | Mac |
|---|---|---|
| 作業系統與瀏覽器 | ＿＿（例如 Windows 11、Chrome） | ＿＿（例如 macOS 15、Safari） |
| 測試者 | ＿＿ | ＿＿ |
| 玩完一局時間 | 約 ＿＿ 分鐘 | 約 ＿＿ 分鐘 |
| 測試結果 | ＿＿ | ＿＿ |

### 預期結果

| 項目 | 照步驟執行後應該看到 |
|---|---|
| R 分析 | N = 28,455；整體翻身率 44.09%；策略翻身率 All_B 57.83%、Mixed_50 41.76%、All_A 32.72%；圖表輸出到 `output/v3.0/`（3 張） |
| Python 資料表檢核 | 6 張表都是 `[OK]`，`empty_or_NA=0`；各項機率加總為 1.0000；選項 A/B 不成對 0 組；勝率範圍 0.440 到 0.824 |
| 遊戲網站 | 能開啟並完整玩完一局，後台遊玩紀錄多出一筆 |

- **隨機種子**：`seed = 3000`；每種策略模擬 10,000 局（共 30,000 局）。
- 同一台電腦、相同 seed，重跑結果一致。不同作業系統理論上結果相同，若 Mac 的數字不同，請記錄在「已知問題」。

## 已知問題

- 歷史考證尚未完成（進行中），機率與分數目前為設計假設。
- 執行 R 分析時，程式會先清空 `output/v3.0/` 再重新輸出；若有手動放進去的檔案（例如檢核結果），重跑前請先備份。
- 部分雙變數組合未納入分析, 說明見報告的「限制」
- 分析程式有兩份：正式版為不用安裝套件版（`R script/analysis _v3.0(No need installation).R`）；另一份為最初版本（需安裝 dplyr、tidyr、ggplot2、reticulate），僅供對照，執行步驟見 [AI skill 文件](docs/skills/qing-data-validation-and-mobility-pipeline/SKILL.md)

## 如何執行

### 事前準備(只做一次)
1. 安裝 R 與 RStudio。
2. 在本頁按綠色 **Code → Download ZIP**，下載後**完整解壓縮**（Windows：右鍵 → 全部解壓縮；Mac：連點兩下）。**不要**直接在 ZIP 預覽視窗裡打開檔案，會找不到專案資料夾。
3. 打開解壓縮後的資料夾，確認看得到 `data/v3.0/`，裡面有 6 個檔案：
   `eras_3.0.csv`、`roles_3.0.csv`、`traits_pool_3.0.csv`、`events_3.0.csv`、`choices_3.0.csv`、`endings_3.0.csv`

### 一、資料表檢核（Python）

檢查 `data/v3.0/` 的 6 張 CSV：有沒有空白或缺漏、機率加總是否為 1、選項 A/B 是否成對。

1. 打開 RStudio，選單 **Session → Restart R**。
2. **Session → Set Working Directory → Choose Directory**，選到專案資料夾（`data` 等資料夾的上一層）。
3. 在 Console 輸入：
```r
reticulate::source_python("R script/v3.0.py")
```
4. 第一次執行時，reticulate 會自動下載 Python，需要網路，請等一下。
5. 成功時，每張表都顯示 `[OK]`，`empty_or_NA=0`。

### 二、模擬與統計分析（R）

這個程式會：
1. 讀取 `data/v3.0/` 的 6 張資料表，依遊戲規則模擬 30,000 局（All_B、Mixed_50、All_A 各 10,000 局）
2. 排除宮廷階級後，判定每一局是否「翻身」
3. 雙變數分析：策略、朝代、性別、出生階級、特質的翻身率，附卡方檢定、Cramér's V、95% 信賴區間
4. 邏輯式迴歸，計算各因素的勝算比（OR），並輸出 3 張圖

執行方式：
1. 進入 `R script` 資料夾，用 RStudio 開啟 `analysis _v3.0(No need installation).R`。
2. 按程式視窗右上角的 **Source**。
3. 等 Console 跑完（約 ＿＿ 秒），結果會印在 Console，圖表存到 `output/v3.0/`。

Console 應看到 `N = 28455`、`Effective mobility = 44.09%`、各因素的翻身率表、勝算比表，最後一行 `All v3.0 charts saved to: ...output\v3.0`。

這個檔案只用 R 內建功能，不需要安裝任何套件。它開頭會順便呼叫電腦裡的 Python 做一次「一、資料表檢核」；電腦沒有 Python 時會顯示 `Skip Python check`，分析照常執行。

> 想使用最初的需安裝套件版，請看 [AI skill 文件](docs/skills/qing-data-validation-and-mobility-pipeline/SKILL.md) 的「執行步驟」。

### 查看結果（在 `output/v3.0/`）

| 檔案 | 內容 |
|---|---|
| `tier_strategy_mobility_rate_v3.0.png` | 各階級、各策略的翻身率 |
| `trait_mobility_rate_v3.0.png` | 各特質的翻身率 |
| `logistic_or_forest_v3.0.png` | 邏輯式迴歸的勝算比（OR）森林圖 |

### 玩遊戲
遊戲為網頁版（JavaScript），請由[遊戲網站](#遊戲網站)的網址開啟。前兩版遊戲是 R 程式（`R script/game_v1.0.R`、`game_v2.0.R`），僅作為版本紀錄。

### 常見錯誤

| 看到的訊息 | 原因 | 怎麼辦 |
|---|---|---|
| `Cannot locate project root` | 在 ZIP 預覽視窗打開檔案，或工作資料夾選錯 | 先完整解壓縮，再從解壓縮後的資料夾打開 R 檔；或重做「選專案資料夾」 |
| 結果的 `Dir:` 路徑是舊資料夾 | 之前設定的 `QING_PROJECT_ROOT` 還留著 | 選單 **Session → Restart R**，再重新執行 |
| 資料表檢核的 `empty_or_NA` 不是 0 | CSV 有空白列或空欄 | 開啟該 CSV 刪除多餘的列或欄，存成 CSV UTF-8 後重跑 |

## 參數與資料說明

- 參數分兩類：「史料+出處」與「設計假設」。尚未查證的一律視為設計假設。

## 協作規則
1. 每項工作都有 Issue，認領後再做；完成後在 Issue 貼連結，由查證人留言確認再關閉。
2. 上傳時 Commit 說明要寫清楚做了什麼。
3. 不上傳密碼、個資、組內互評與個人反思；影片只放連結。
4. 每次使用 AI 都記錄到 docs 的 AI 使用紀錄。
5. 不確定的機率標為「假設」，有出處的附上來源。
