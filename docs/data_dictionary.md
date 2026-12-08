# 資料字典

說明 data/v3.0/ 六張資料表，每一個欄位分別代表意涵。（v1.0、v2.0 欄位不同，差異請看 changelog.md）

## 共通規則
- 檔案格式：CSV，UTF-8
- 性別：M＝男、F＝女
- 階級（tier_group）：G_COMMON＝平民、G_URBAN＝市井、G_ELITE＝士紳官宦、G_PALACE＝宮廷皇室
- 朝代（era_id）：KX＝康熙、YZ＝雍正、QL＝乾隆
- 每個人一生會經過 8 個關卡（stage_no 1–8），每關有 A、B 兩個選項

## eras_3.0.csv（朝代表）
| 欄位 | 意思 | 型態 | 備註 |
|---|---|---|---|
| era_id | 朝代代號 | 文字 | KX／YZ／QL |
| era_name | 朝代名稱 | 文字 | |
| prob | 投胎到這個朝代的機率 | 0 到 1 | 三朝加總 = 1（0.34＋0.33＋0.33） |
| desc | 朝代簡介 | 文字 | 遊戲畫面顯示用 |

## roles_3.0.csv（身分表）
| 欄位 | 意思 | 型態 | 備註 |
|---|---|---|---|
| role_id | 身分代號 | 文字 | R_M1 到 R_M8、R_F1 到 R_F8，共 16 個 |
| gender | 性別 | M／F | |
| tier_group | 出生階級 | 文字 | 見共通規則，每階級每性別 2 個身分 |
| role_name | 身分名稱 | 文字 | 具體的歷史身分 |
| init_status | 開局分數 | 整數 | 6 到 16，階級越高分數越高 |
| infant_death_prob | 襁褓夭折機率 | 0 到 1 | 抽中後有這個機率直接夭折（結局 END_0） |
| prob | 同性別中抽到此身分的機率 | 0 到 1 | 男、女各自加總 = 1 |

## traits_pool_3.0.csv（特質表）
| 欄位 | 意思 | 型態 | 備註 |
|---|---|---|---|
| trait_id | 特質代號 | 文字 | T1 到 T8 |
| trait_name | 特質名稱 | 文字 | |
| prob | 抽到此特質的機率 | 0 到 1 | 八種加總 = 1 |
| win_prob_mod | 勝率修正 | 小數 | 加在選項勝率上，例如 0.08 ＝ +8%、−0.10 ＝ −10% |
| gain_mod | 成功時分數修正 | 整數 | 正數＝成功時多得分 |
| loss_mod | 失敗時分數修正 | 整數 | 正數＝失敗時多扣分，負數＝少扣分 |
| early_out_shield | 保命金盾 | TRUE／FALSE | TRUE＝分數第一次歸零時保住 1 分，只有一次 |
| desc | 特質說明 | 文字 | 遊戲畫面顯示用 |

## events_3.0.csv（事件表）
| 欄位 | 意思 | 型態 | 備註 |
|---|---|---|---|
| event_id | 事件代號 | 文字 | 例如 KX_01，共 24 個（每朝 8 個） |
| era_id | 所屬朝代 | 文字 | |
| stage_no | 第幾關 | 整數 | 1 到 8，由易到難 |
| event_title | 事件標題 | 文字 | |
| event_desc | 事件劇情 | 文字 | 遊戲畫面顯示用 |

## choices_3.0.csv（選項表）
| 欄位 | 意思 | 型態 | 備註 |
|---|---|---|---|
| event_id | 對應的事件 | 文字 | 對到 events 表 |
| gender | 這組選項給哪個性別 | M／F | 同一事件男女各有一組 |
| choice_id | 選項代號 | A／B | 每組一定有 A 和 B |
| choice_text | 選項文字 | 文字 | |
| win_prob | 成功機率 | 0 到 1 | 範圍 0.44 到 0.824，加上特質的 win_prob_mod 後才是實際勝率 |
| win_delta | 成功時分數變化 | 整數 | 正數 |
| lose_delta | 失敗時分數變化 | 整數 | 負數 |
| win_narrative | 成功時顯示的劇情 | 文字 | |
| lose_narrative | 失敗時顯示的劇情 | 文字 | |

共 96 列＝24 事件 × 2 性別 × 2 選項。

## endings_3.0.csv（結局表）
| 欄位 | 意思 | 型態 | 備註 |
|---|---|---|---|
| ending_id | 結局代號 | 文字 | END_0 到 END_5，共 6 種 |
| min_score | 分數下限 | 整數 | |
| max_score | 分數上限 | 整數 | |
| early_out | 是否中途分數歸零 | TRUE／FALSE | TRUE＝END_5 |
| infant_death | 是否襁褓夭折 | TRUE／FALSE | TRUE＝END_0 |
| title | 結局標題 | 文字 | |
| desc | 結局說明 | 文字 | |

分數對應：END_4＝1 到 10、END_3＝11 到 20、END_2＝21 到 30、END_1＝31 以上（END_1 最好、END_4 最低）。END_0（夭折）、END_5（中途傾覆）不看分數，由 infant_death、early_out 判定。

## 分析時衍生的欄位（不在 CSV 裡，由 R 產生）
| 欄位 | 意思 | 備註 |
|---|---|---|
| mobility（翻身） | 結局等級高於出生階級 | END_0、END_5 算沒翻身；宮廷階級因為已是最高，不納入分析（排除 1,545 列） |