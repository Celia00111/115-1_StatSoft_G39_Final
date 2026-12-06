# ==============================================================================
# qing_game_and_sim.R
# 對接工作表：era_settings, role_pool, status_pool, events, choices_outcomes, endings
# ==============================================================================

# 內建備援資料（確保尚未放齊 .csv 時也能先跑通）
fallback_data <- function() {
  eras <- data.frame(
    era_id = c("KX", "YZ", "QL"),
    era_name = c("康熙朝", "雍正朝", "乾隆朝"),
    start_year = c(1662, 1723, 1736),
    end_year = c(1722, 1735, 1795),
    prob = c(0.35, 0.25, 0.40),
    era_intro = c(
      "康熙年間，平定三藩、收復台灣，開創盛世氣象；然晚年九子奪嫡暗潮洶湧，前朝與後宮皆如履薄冰。",
      "雍正年間，帝王勵精圖治、嚴查虧空與推行攤丁入畝，吏治雷厲風行，朝野上下容錯率極低。",
      "乾隆年間，人口突破三億、十全武功鼎盛，然文字獄酷烈、土地兼併加劇，繁華底下暗藏重重危機。"
    ),
    stringsAsFactors = FALSE
  )
  
  roles <- data.frame(
    role_id = c(
      "M_EMP", "M_ROY", "M_OFF", "M_SCH", "M_MER", "M_SOL", "M_ART", "M_PEA", "M_SER", "M_PRI",
      "F_EMP", "F_ROY", "F_NOB", "F_MER", "F_ART", "F_PEA", "F_SER", "F_PRI"
    ),
    gender = c(rep("M", 10), rep("F", 8)),
    tier_group = c(
      "G_PALACE", "G_PALACE", "G_ELITE", "G_ELITE", "G_URBAN",
      "G_COMMON", "G_URBAN", "G_COMMON", "G_COMMON", "G_COMMON",
      "G_PALACE", "G_PALACE", "G_ELITE", "G_URBAN", "G_URBAN",
      "G_COMMON", "G_COMMON", "G_COMMON"
    ),
    role_name = c(
      "皇帝", "皇子／宗室王公", "朝廷命官（京官／地方官）", "舉人／秀才／落第書生",
      "大商人（鹽商／行商）", "八旗兵丁／綠營兵", "工匠／小販／店夥",
      "自耕農／佃農", "家奴／長工／流民", "在押重犯／死刑犯",
      "皇太后／皇后／嬪妃", "公主／格格", "朝臣之女／命婦",
      "富商之女／商賈正妻", "市井民女／織工", "農家女／村婦",
      "官婢／大戶丫鬟／妾室", "罪臣女眷（發配為奴）"
    ),
    prob = c(
      0.001, 0.004, 0.025, 0.050, 0.060, 0.080, 0.180, 0.520, 0.070, 0.010,
      0.002, 0.005, 0.033, 0.060, 0.180, 0.580, 0.110, 0.030
    ),
    init_status = c(5, 5, 4, 3, 3, 4, 3, 2, 2, 1, 5, 5, 4, 3, 3, 2, 2, 1),
    stringsAsFactors = FALSE
  )
  
  status_pool <- data.frame(
    status_id = c(5, 4, 3, 2, 1),
    status_name = c(
      "錦繡榮華／權傾一時", "小康安穩／尚算體面", "拮据受困／步履維艱",
      "危殆纏身／朝不保夕", "戴罪流放／沒入為奴"
    ),
    status_desc = c(
      "身處權力或財富頂端，表面風光無限，實則伴君如伴虎，無數雙眼睛盯著你的一舉一動。",
      "衣食無憂、戶籍清白，暫時未受時代重擊，但這份平靜隨時可能被政局或變故打破。",
      "生計吃緊、賦稅與規矩壓得喘不過氣，只能在體制與人情夾縫中小心求生。",
      "已被徵召赴前線、捲入官場與文字獄風波，或身陷家族政爭漩渦，一步走錯便是萬劫不復。",
      "功名盡削、家產抄沒，被發配邊疆或貶為官婢家奴，在封建體制下極難翻身。"
    ),
    stringsAsFactors = FALSE
  )
  
  events <- data.frame(
    event_id = c(
      "E_KX_P1", "E_KX_P2", "E_KX_P3", "E_KX_P4", "E_KX_P5",
      "E_YZ_P1", "E_YZ_P2", "E_YZ_P3", "E_YZ_P4", "E_YZ_P5",
      "E_QL_P1", "E_QL_P2", "E_QL_P3", "E_QL_P4", "E_QL_P5"
    ),
    era_id = c(rep("KX", 5), rep("YZ", 5), rep("QL", 5)),
    event_type = rep(c("時疫痘疫", "戰亂", "政治動盪清查", "家庭抉擇", "平淡事件"), 3),
    year_min = c(
      1662, 1673, 1708, 1690, 1684,
      1723, 1724, 1723, 1725, 1728,
      1740, 1747, 1773, 1750, 1751
    ),
    year_max = c(
      1675, 1681, 1712, 1705, 1700,
      1730, 1734, 1728, 1735, 1735,
      1790, 1795, 1795, 1790, 1784
    ),
    gender_req = rep("ALL", 15),
    group_req = rep("ALL", 15),
    status_req = rep("ANY", 15),
    title = c(
      "天花痘疫肆虐與避痘禁令", "三藩之亂與烽火波及", "兩廢太子與皇子黨爭清算",
      "宗族分家、婚嫁與養老安排", "清平年間的歲時節令與生計",
      "地方瘟疫流行與施藥賑濟", "改土歸流與西北準噶爾用兵", "清查虧空、密摺告發與權臣案",
      "節儉家風下的聘嫁、繼嗣與生計", "吏治整頓下的日常差事與田畝",
      "盛世人口稠密下的疫病與荒疫", "大小金川、邊疆用兵與動盪", "文字獄查禁與官場清查風聲",
      "家族興衰、選秀聯姻與分產", "盛世巡遊與市井日常小抉擇"
    ),
    story = rep("歷史洪流悄然推移，你的抉擇將影響接下來的命運走向。", 15),
    stringsAsFactors = FALSE
  )
  
  choices <- data.frame(
    event_id = rep(events$event_id, each = 2),
    choice_id = rep(c("A", "B"), times = nrow(events)),
    choice_text = rep(c("採取進取／應變行動", "採取穩健／自保行動"), times = nrow(events)),
    win_prob = rep(c(0.50, 0.75), times = nrow(events)),
    status_win = rep(c(2, 1), times = nrow(events)),
    status_lose = rep(c(-3, -2), times = nrow(events)),
    text_win = rep("應對得宜，處境有所撐住或改善。", 30),
    text_lose = rep("局勢不如預期，承受了相應代價。", 30),
    stringsAsFactors = FALSE
  )
  
  endings <- data.frame(
    ending_id = c("END_1", "END_2", "END_3", "END_4", "END_5"),
    ending_tier = c("上上籤", "中上籤", "中平籤", "中下籤", "下下籤"),
    ending_name = c("功成身退・福壽雙全", "平安終老・小康持家", "隨波逐流・平淡一生", "家道中落・飄零異鄉", "命喪時代・無聲塵埃"),
    trigger_rule = c(">=16", "10~15", "5~9", "1~4", "<=0"),
    ending_story = c(
      "你在大清盛世的權力與財富浪潮中審時度勢、進退有度，得以全身而退、安享晚年。",
      "雖未站上權力之巔，但你在時代變局中守住了本分與家人，平平穩穩地走完了這一生。",
      "如同史書裡沒有留下姓名的億萬普通人，你一生為生計、賦稅與家務奔波，平淡度過大清盛世。",
      "受戰事、天災、官場傾軋或家族變故波及，失去原有地位與安穩，在困頓中艱難活了下來。",
      "在無情的戰場刀兵、酷烈法網、荒年飢饉或深宮內宅壓迫下未能熬過，成為盛世背影裡的塵埃。"
    ),
    stringsAsFactors = FALSE
  )
  
  list(
    eras = eras,
    roles = roles,
    status_pool = status_pool,
    events = events,
    choices = choices,
    endings = endings
  )
}

# 讀取 data/ 下的六個 CSV；若缺檔則自動用內建備援
load_sheet_data <- function(data_dir = "data") {
  fb <- fallback_data()
  read_or_fallback <- function(fname, default_df) {
    fpath <- file.path(data_dir, fname)
    if (file.exists(fpath)) {
      df <- read.csv(fpath, fileEncoding = "UTF-8", stringsAsFactors = FALSE)
      return(df)
    } else {
      message(sprintf("找不到 %s，暫時使用內建資料。", fpath))
      return(default_df)
    }
  }
  
  list(
    eras = read_or_fallback("era_settings.csv", fb$eras),
    roles = read_or_fallback("role_pool.csv", fb$roles),
    status_pool = read_or_fallback("status_pool.csv", fb$status_pool),
    events = read_or_fallback("events.csv", fb$events),
    choices = read_or_fallback("choices_outcomes.csv", fb$choices),
    endings = read_or_fallback("endings.csv", fb$endings)
  )
}

# 依分數對照 endings 工作表的 trigger_rule 區間
match_ending <- function(score, endings_df) {
  if (score <= 0) {
    idx <- which(endings_df$ending_id == "END_5")
  } else if (score >= 16) {
    idx <- which(endings_df$ending_id == "END_1")
  } else if (score >= 10) {
    idx <- which(endings_df$ending_id == "END_2")
  } else if (score >= 5) {
    idx <- which(endings_df$ending_id == "END_3")
  } else {
    idx <- which(endings_df$ending_id == "END_4")
  }
  if (length(idx) == 0) idx <- nrow(endings_df)
  endings_df[idx[1], ]
}

# 1. 單局互動遊玩函式
play_game <- function(data_dir = "data", seed = NULL) {
  if (!is.null(seed)) set.seed(seed)
  dat <- load_sheet_data(data_dir)
  
  gender <- sample(c("M", "F"), size = 1, prob = c(0.51, 0.49))
  era_row <- dat$eras[sample(seq_len(nrow(dat$eras)), size = 1, prob = dat$eras$prob), ]
  role_pool <- dat$roles[dat$roles$gender == gender, ]
  role_row <- role_pool[sample(seq_len(nrow(role_pool)), size = 1, prob = role_pool$prob), ]
  
  score <- as.numeric(role_row$init_status)
  yr <- sample(seq(as.numeric(era_row$start_year), as.numeric(era_row$end_year)), size = 1)
  
  cat("\n========================================\n")
  cat("重生到大清盛世：我命由我不由天\n")
  cat("========================================\n")
  cat(sprintf("朝代：%s（起始年份：%d）\n", era_row$era_name, yr))
  cat(era_row$era_intro, "\n\n")
  cat(sprintf("性別：%s｜身分：%s（%s）\n",
              ifelse(gender == "M", "男", "女"), role_row$role_name, role_row$tier_group))
  cat(sprintf("起始點數：%d 分\n\n", score))
  
  pool <- subset(dat$events, era_id == era_row$era_id & (gender_req == "ALL" | gender_req == gender))
  if (nrow(pool) < 5) pool <- subset(dat$events, gender_req == "ALL" | gender_req == gender)
  picked <- pool[sample(seq_len(nrow(pool)), size = min(5, nrow(pool)), replace = FALSE), ]
  
  for (i in seq_len(nrow(picked))) {
    ev <- picked[i, ]
    yr <- min(as.numeric(era_row$end_year), yr + sample(1:4, 1))
    opts <- subset(dat$choices, event_id == ev$event_id)
    
    cat(sprintf("--- 第 %d 輪（%d 年｜%s）---\n", i, yr, ev$event_type))
    cat(sprintf("事件：%s\n", ev$title))
    if ("story" %in% names(ev) && !is.na(ev$story)) cat(ev$story, "\n")
    
    for (k in seq_len(nrow(opts))) {
      cat(sprintf("  [%s] %s（勝率 %.0f%%｜勝 %+d / 敗 %+d）\n",
                  opts$choice_id[k], opts$choice_text[k],
                  as.numeric(opts$win_prob[k]) * 100,
                  as.numeric(opts$status_win[k]),
                  as.numeric(opts$status_lose[k])))
    }
    
    ans <- ""
    while (!ans %in% c("A", "B")) {
      ans <- toupper(trimws(readline("請輸入選擇（A 或 B）：")))
    }
    
    sel <- opts[opts$choice_id == ans, ][1, ]
    is_win <- runif(1) <= as.numeric(sel$win_prob)
    delta <- ifelse(is_win, as.numeric(sel$status_win), as.numeric(sel$status_lose))
    score <- score + delta
    
    cat(ifelse(is_win, "【成功】", "【受挫】"),
        ifelse(is_win, sel$text_win, sel$text_lose),
        sprintf("（點數 %+d → 目前 %d 分）\n\n", delta, score))
    
    if (score <= 0) {
      score <- 0
      cat("點數歸零，提前結束這一生！\n\n")
      break
    }
  }
  
  ed <- match_ending(score, dat$endings)
  cat("========================================\n")
  cat(sprintf("最終分數：%d 分\n", score))
  cat(sprintf("結局：%s（%s）— %s\n", ed$ending_id, ed$ending_name, ed$ending_story))
  cat("========================================\n")
}

# 2. 批量模擬函式
run_batch_sim <- function(n_sim = 10000, policies = c("aggressive", "conservative", "random"),
                          data_dir = "data", out_dir = "output", seed = 2026,
                          make_plots = TRUE, save_csv = TRUE, return_raw = FALSE) {
  .sim_single_policy <- function(pol, pol_seed) {
    set.seed(pol_seed)
    dat <- load_sheet_data(data_dir)
    out_list <- vector("list", n_sim)
    log_list <- vector("list", n_sim)
    valid_event_ids <- unique(dat$choices$event_id)
    
    for (s in seq_len(n_sim)) {
      gender <- sample(c("M", "F"), size = 1, prob = c(0.51, 0.49))
      era_row <- dat$eras[sample(seq_len(nrow(dat$eras)), size = 1, prob = dat$eras$prob), ]
      role_pool <- dat$roles[dat$roles$gender == gender, ]
      if (nrow(role_pool) == 0) role_pool <- dat$roles
      role_row <- role_pool[sample(seq_len(nrow(role_pool)), size = 1, prob = role_pool$prob), ]
      
      init_pts <- suppressWarnings(as.numeric(role_row$init_status[1]))
      if (is.na(init_pts)) init_pts <- 5
      score <- init_pts
      early_out <- FALSE
      out_round <- NA_integer_
      
      pool <- dat$events[
        dat$events$era_id == era_row$era_id &
          (dat$events$gender_req == "ALL" | dat$events$gender_req == gender) &
          dat$events$event_id %in% valid_event_ids,
      ]
      if (nrow(pool) < 5) {
        pool <- dat$events[
          (dat$events$gender_req == "ALL" | dat$events$gender_req == gender) &
            dat$events$event_id %in% valid_event_ids,
        ]
      }
      if (nrow(pool) == 0) pool <- dat$events[dat$events$event_id %in% valid_event_ids, ]
      picked <- pool[sample(seq_len(nrow(pool)), size = min(5, nrow(pool)), replace = FALSE), ]
      
      step_rows <- vector("list", nrow(picked))
      for (i in seq_len(nrow(picked))) {
        ev <- picked[i, ]
        opts <- dat$choices[dat$choices$event_id == ev$event_id, ]
        if (nrow(opts) == 0) next
        
        ans <- switch(
          pol,
          "aggressive" = "A",
          "conservative" = "B",
          "random" = sample(c("A", "B"), 1),
          sample(c("A", "B"), 1)
        )
        sel <- opts[opts$choice_id == ans, ]
        if (nrow(sel) == 0) sel <- opts[1, ]
        sel <- sel[1, ]
        
        win_p <- suppressWarnings(as.numeric(sel$win_prob[1]))
        win_pts <- suppressWarnings(as.numeric(sel$status_win[1]))
        lose_pts <- suppressWarnings(as.numeric(sel$status_lose[1]))
        if (is.na(win_p)) win_p <- 0.5
        if (is.na(win_pts)) win_pts <- 1
        if (is.na(lose_pts)) lose_pts <- -1
        
        is_win <- runif(1) <= win_p
        delta <- ifelse(is_win, win_pts, lose_pts)
        score <- score + delta
        
        ev_title <- if (!is.null(ev$event_title) && length(ev$event_title) > 0 && !is.na(ev$event_title[1])) {
          as.character(ev$event_title[1])
        } else {
          as.character(ev$event_id[1])
        }
        
        step_rows[[i]] <- data.frame(
          policy = pol,
          event_id = as.character(ev$event_id[1]),
          event_title = ev_title,
          choice_id = as.character(sel$choice_id[1]),
          set_win_prob = win_p,
          exp_delta = win_p * win_pts + (1 - win_p) * lose_pts,
          sim_win = as.numeric(is_win),
          sim_delta = delta,
          stringsAsFactors = FALSE
        )
        
        if (score <= 0) {
          score <- 0
          early_out <- TRUE
          out_round <- i
          break
        }
      }
      
      ed <- match_ending(score, dat$endings)
      out_list[[s]] <- data.frame(
        sim_id = s,
        policy = pol,
        era_name = as.character(era_row$era_name[1]),
        gender = as.character(gender[1]),
        tier_group = as.character(role_row$tier_group[1]),
        role_name = as.character(role_row$role_name[1]),
        init_pts = init_pts,
        final_score = score,
        net_change = score - init_pts,
        early_out = early_out,
        out_round = out_round,
        ending_id = as.character(ed$ending_id[1]),
        stringsAsFactors = FALSE
      )
      valid_steps <- step_rows[!vapply(step_rows, is.null, logical(1))]
      if (length(valid_steps) > 0) log_list[[s]] <- do.call(rbind, valid_steps)
    }
    
    list(
      sim_df = do.call(rbind, out_list),
      step_df = do.call(rbind, log_list)
    )
  }
  
  target_policies <- unique(c(policies, "random"))
  res_by_pol <- lapply(seq_along(target_policies), function(idx) {
    .sim_single_policy(target_policies[idx], seed + idx * 100)
  })
  names(res_by_pol) <- target_policies
  
  all_sim_df <- do.call(rbind, lapply(res_by_pol, function(x) x$sim_df))
  all_step_df <- do.call(rbind, lapply(res_by_pol, function(x) x$step_df))
  sim_R <- res_by_pol[["random"]]$sim_df
  step_R <- res_by_pol[["random"]]$step_df
  
  tier_f <- factor(sim_R$tier_group)
  tier_counts <- as.vector(table(tier_f))
  opening_tier_table <- data.frame(
    tier_group = levels(tier_f),
    drawn_n = tier_counts,
    drawn_pct = round(tier_counts / nrow(sim_R) * 100, 2),
    mean_init_pts = round(as.vector(tapply(sim_R$init_pts, tier_f, mean)), 2),
    random_mean_final = round(as.vector(tapply(sim_R$final_score, tier_f, mean)), 2),
    random_early_out_pct = round(as.vector(tapply(sim_R$early_out, tier_f, mean)) * 100, 2),
    stringsAsFactors = FALSE
  )
  
  ending_levels <- c("END_1", "END_2", "END_3", "END_4", "END_5")
  pol_levels <- c("aggressive", "conservative", "random")
  tbl_pol_end <- table(
    factor(all_sim_df$policy, levels = pol_levels),
    factor(all_sim_df$ending_id, levels = ending_levels)
  )
  prop_pol_end <- round(prop.table(tbl_pol_end, margin = 1) * 100, 2)
  policy_table <- data.frame(
    policy = pol_levels,
    prop_pol_end,
    mean_final = round(as.vector(tapply(all_sim_df$final_score, factor(all_sim_df$policy, levels = pol_levels), mean)), 2),
    early_out_pct = round(as.vector(tapply(all_sim_df$early_out, factor(all_sim_df$policy, levels = pol_levels), mean)) * 100, 2),
    stringsAsFactors = FALSE
  )
  
  era_f <- factor(sim_R$era_name)
  era_table <- data.frame(
    era = levels(era_f),
    n = as.vector(table(era_f)),
    mean_final = round(as.vector(tapply(sim_R$final_score, era_f, mean)), 2),
    median_final = round(as.vector(tapply(sim_R$final_score, era_f, median)), 2),
    sd_final = round(as.vector(tapply(sim_R$final_score, era_f, sd)), 2),
    mean_net = round(as.vector(tapply(sim_R$net_change, era_f, mean)), 2),
    early_out_pct = round(as.vector(tapply(sim_R$early_out, era_f, mean)) * 100, 2),
    stringsAsFactors = FALSE
  )
  
  grp_f <- factor(paste(sim_R$tier_group, sim_R$gender, sep = " / "))
  tier_gender_table <- data.frame(
    tier_gender = levels(grp_f),
    n = as.vector(table(grp_f)),
    mean_init = round(as.vector(tapply(sim_R$init_pts, grp_f, mean)), 2),
    mean_final = round(as.vector(tapply(sim_R$final_score, grp_f, mean)), 2),
    mean_net = round(as.vector(tapply(sim_R$net_change, grp_f, mean)), 2),
    early_out_pct = round(as.vector(tapply(sim_R$early_out, grp_f, mean)) * 100, 2),
    stringsAsFactors = FALSE
  )
  
  opt_f <- factor(paste(step_R$event_id, step_R$event_title, paste0("[", step_R$choice_id, "]"), sep = " - "))
  choice_table <- data.frame(
    event_choice = levels(opt_f),
    picks = as.vector(table(opt_f)),
    set_win_pct = round(as.vector(tapply(step_R$set_win_prob, opt_f, mean)) * 100, 1),
    sim_win_pct = round(as.vector(tapply(step_R$sim_win, opt_f, mean)) * 100, 1),
    exp_delta = round(as.vector(tapply(step_R$exp_delta, opt_f, mean)), 2),
    sim_delta = round(as.vector(tapply(step_R$sim_delta, opt_f, mean)), 2),
    stringsAsFactors = FALSE
  )
  choice_table <- choice_table[order(choice_table$exp_delta), ]
  
  total_out <- sum(sim_R$early_out)
  round_f <- factor(sim_R$out_round[!is.na(sim_R$out_round)], levels = 1:5)
  round_counts <- as.vector(table(round_f))
  round_share <- if (total_out > 0) round(round_counts / total_out * 100, 2) else rep(0, 5)
  balance_table <- data.frame(
    round = paste0("第 ", 1:5, " 輪"),
    out_count = round_counts,
    share_of_outs_pct = round_share,
    stringsAsFactors = FALSE
  )
  
  if (isTRUE(save_csv) || isTRUE(make_plots)) {
    if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)
  }
  
  if (isTRUE(save_csv)) {
    write.csv(opening_tier_table, file.path(out_dir, "table0_opening_tier_summary.csv"), row.names = FALSE, fileEncoding = "UTF-8")
    write.csv(policy_table, file.path(out_dir, "table1_policy_summary.csv"), row.names = FALSE, fileEncoding = "UTF-8")
    write.csv(era_table, file.path(out_dir, "table2_era_summary.csv"), row.names = FALSE, fileEncoding = "UTF-8")
    write.csv(tier_gender_table, file.path(out_dir, "table3_tier_gender_summary.csv"), row.names = FALSE, fileEncoding = "UTF-8")
    write.csv(choice_table, file.path(out_dir, "table4_choice_sensitivity.csv"), row.names = FALSE, fileEncoding = "UTF-8")
    write.csv(balance_table, file.path(out_dir, "table5_round_dropout.csv"), row.names = FALSE, fileEncoding = "UTF-8")
  }
  
  if (isTRUE(make_plots)) {
    font_fam <- if (Sys.info()[["sysname"]] == "Darwin") "PingFang TC" else "sans"
    
    png(file.path(out_dir, "plot0_opening_tier_dist.png"), width = 840, height = 520, res = 110)
    par(mar = c(6, 5, 4, 2), family = font_fam)
    bp0 <- barplot(
      opening_tier_table$drawn_pct,
      names.arg = opening_tier_table$tier_group,
      col = "#4e89ae",
      main = sprintf("開局抽到各生活圈階級比例（%%，n = %s）", format(n_sim, big.mark = ",")),
      xlab = "生活圈階級（tier_group）",
      ylab = "抽中比例（%）",
      ylim = c(0, max(opening_tier_table$drawn_pct) * 1.25)
    )
    text(bp0, opening_tier_table$drawn_pct,
         labels = sprintf("%.1f%%\n(起點%.1f)", opening_tier_table$drawn_pct, opening_tier_table$mean_init_pts),
         pos = 3, cex = 0.85)
    dev.off()
    
    png(file.path(out_dir, "plot1_ending_by_policy.png"), width = 880, height = 540, res = 110)
    par(mar = c(5, 5, 4, 2), family = font_fam)
    barplot(
      t(prop_pol_end),
      beside = TRUE,
      col = c("#2c5e8a", "#5b9bd5", "#a9c4d9", "#e69f00", "#c0392b"),
      names.arg = c("全選 A（進取）", "全選 B（保守）", "隨機選"),
      main = sprintf("不同決策策略的結局分布比例（%%，各 %s 筆）", format(n_sim, big.mark = ",")),
      ylab = "比例（%）",
      ylim = c(0, max(prop_pol_end) * 1.28),
      legend.text = c("END_1 上上籤", "END_2 中上籤", "END_3 中平籤", "END_4 中下籤", "END_5 提前出局"),
      args.legend = list(x = "topright", bty = "n", cex = 0.85)
    )
    dev.off()
    
    png(file.path(out_dir, "plot2_score_by_era_random.png"), width = 820, height = 520, res = 110)
    par(mar = c(5, 5, 4, 2), family = font_fam)
    boxplot(
      final_score ~ era_name,
      data = sim_R,
      col = c("#dce8f2", "#e2efd9", "#fce4d6"),
      main = sprintf("康雍乾三朝最終分數分布（random，n = %s）", format(n_sim, big.mark = ",")),
      xlab = "朝代",
      ylab = "最終分數（0 = 提前出局）"
    )
    points(seq_len(nrow(era_table)), era_table$mean_final, pch = 19, col = "#c0392b", cex = 1.2)
    legend("topright", legend = "紅點 = 平均最終分數", pch = 19, col = "#c0392b", bty = "n", cex = 0.85)
    dev.off()
    
    png(file.path(out_dir, "plot3_tier_gender_net_and_out.png"), width = 1040, height = 540, res = 110)
    par(mfrow = c(1, 2), mar = c(5, 10, 4, 2), family = font_fam)
    ord_tg <- order(tier_gender_table$mean_net)
    tg_sub <- tier_gender_table[ord_tg, ]
    barplot(
      tg_sub$mean_net,
      names.arg = tg_sub$tier_gender,
      horiz = TRUE,
      las = 1,
      col = ifelse(tg_sub$mean_net >= 0, "#4e89ae", "#d9534f"),
      main = "各階層×性別平均淨變化分數",
      xlab = "平均淨變化（最終 - 起始）",
      xlim = c(min(tg_sub$mean_net, 0) - 1, max(tg_sub$mean_net, 0) + 1)
    )
    abline(v = 0, lty = 2)
    
    par(mar = c(5, 4, 4, 2))
    bp3 <- barplot(
      tg_sub$early_out_pct,
      names.arg = rep("", nrow(tg_sub)),
      horiz = TRUE,
      las = 1,
      col = "#e69f00",
      main = "各階層×性別提前出局率（%）",
      xlab = "提前出局率（%）",
      xlim = c(0, max(tg_sub$early_out_pct) * 1.2)
    )
    text(tg_sub$early_out_pct, bp3, labels = sprintf("%.1f%%", tg_sub$early_out_pct), pos = 4, cex = 0.8)
    dev.off()
    
    png(file.path(out_dir, "plot4_choice_sensitivity.png"), width = 980, height = 620, res = 110)
    par(mar = c(5, 18, 4, 3), family = font_fam)
    n_ch <- nrow(choice_table)
    pick_idx <- unique(c(seq_len(min(8, n_ch)), seq(max(1, n_ch - 7), n_ch)))
    ch_sub <- choice_table[pick_idx, ]
    bp4 <- barplot(
      ch_sub$exp_delta,
      names.arg = ch_sub$event_choice,
      horiz = TRUE,
      las = 1,
      cex.names = 0.78,
      col = ifelse(ch_sub$exp_delta >= 0, "#2e8b57", "#c0392b"),
      main = "事件選項期望加減分排行（最危險 vs 最賺分）",
      xlab = "理論期望分數變化（exp_delta）",
      xlim = c(min(ch_sub$exp_delta, 0) - 0.8, max(ch_sub$exp_delta, 0) + 0.8)
    )
    abline(v = 0, lty = 2)
    text(ch_sub$exp_delta, bp4, labels = sprintf("%+.2f", ch_sub$exp_delta),
         pos = ifelse(ch_sub$exp_delta >= 0, 4, 2), cex = 0.78)
    dev.off()
    
    png(file.path(out_dir, "plot5_round_dropout.png"), width = 820, height = 500, res = 110)
    par(mar = c(5, 5, 4, 2), family = font_fam)
    bp5 <- barplot(
      balance_table$share_of_outs_pct,
      names.arg = balance_table$round,
      col = "#c0392b",
      main = sprintf("提前出局者輪次分布（總出局率 %.1f%%）", total_out / n_sim * 100),
      xlab = "出局發生回合",
      ylab = "占所有出局者比例（%）",
      ylim = c(0, max(balance_table$share_of_outs_pct, 10) * 1.25)
    )
    text(bp5, balance_table$share_of_outs_pct,
         labels = sprintf("%.1f%%\n(%d人)", balance_table$share_of_outs_pct, balance_table$out_count),
         pos = 3, cex = 0.85)
    dev.off()
  }
  
  cat(sprintf("\n完成！已將 6 張統計圖表輸出至 %s/ 資料夾。\n", out_dir))
  summary_out <- list(
    opening_tier_table = opening_tier_table,
    policy_table = policy_table,
    era_table = era_table,
    tier_gender_table = tier_gender_table,
    choice_table = choice_table,
    balance_table = balance_table
  )
  
  if (isTRUE(return_raw)) {
    return(list(all_sim_df = all_sim_df, all_step_df = all_step_df, summary = summary_out))
  }
  invisible(summary_out)
}
