# ==============================================================================
# 1. 路徑程式（讀取 data/v2.0/*_2.0.csv 與建立 output/v2.0 輸出路徑）
# ==============================================================================

resolve_v2_paths <- function(data_dir = "data/v2.0", out_dir = "output/v2.0") {
  data_clean <- sub("/+$", "", data_dir)
  out_clean <- sub("/+$", "", out_dir)
  
  # 若使用者傳入的是上層 "data" 或 "output"，自動補上 "v2.0" 子資料夾
  if (basename(data_clean) != "v2.0") {
    data_clean <- file.path(data_clean, "v2.0")
  }
  if (basename(out_clean) != "v2.0") {
    out_clean <- file.path(out_clean, "v2.0")
  }
  
  list(data_dir = data_clean, out_dir = out_clean)
}

load_v2_data <- function(data_dir = "data/v2.0") {
  v2_dir <- resolve_v2_paths(data_dir = data_dir)$data_dir
  
  read_csv_safe <- function(path) {
    df <- tryCatch(
      read.csv(path, stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM"),
      error = function(e) {
        tryCatch(
          read.csv(path, stringsAsFactors = FALSE, fileEncoding = "UTF-8"),
          error = function(e2) read.csv(path, stringsAsFactors = FALSE)
        )
      }
    )
    names(df) <- trimws(names(df))
    df
  }
  
  roles <- read_csv_safe(file.path(v2_dir, "roles_2.0.csv"))
  traits <- read_csv_safe(file.path(v2_dir, "traits_pool_2.0.csv"))
  events <- read_csv_safe(file.path(v2_dir, "events_2.0.csv"))
  choices <- read_csv_safe(file.path(v2_dir, "choices_2.0.csv"))
  endings <- read_csv_safe(file.path(v2_dir, "endings_2.0.csv"))
  
  eras_path <- file.path(v2_dir, "eras_2.0.csv")
  if (file.exists(eras_path)) {
    eras <- read_csv_safe(eras_path)
  } else {
    eras <- data.frame(
      era_id = c("KX", "YZ", "QL"),
      era_name = c("康熙朝", "雍正朝", "乾隆朝"),
      prob = c(1 / 3, 1 / 3, 1 / 3),
      stringsAsFactors = FALSE
    )
  }
  
  roles$prob <- suppressWarnings(as.numeric(roles$prob))
  roles$init_status <- suppressWarnings(as.numeric(roles$init_status))
  roles$infant_death_prob <- suppressWarnings(as.numeric(roles$infant_death_prob))
  roles$infant_death_prob[is.na(roles$infant_death_prob)] <- 0
  
  traits$prob <- suppressWarnings(as.numeric(traits$prob))
  traits$win_prob_mod <- suppressWarnings(as.numeric(traits$win_prob_mod))
  traits$win_bonus <- suppressWarnings(as.numeric(traits$win_bonus))
  traits$lose_penalty_mod <- suppressWarnings(as.numeric(traits$lose_penalty_mod))
  traits$early_out_shield <- as.logical(toupper(as.character(traits$early_out_shield)))
  traits$early_out_shield[is.na(traits$early_out_shield)] <- FALSE
  
  events$stage_no <- suppressWarnings(as.numeric(events$stage_no))
  choices$win_prob <- suppressWarnings(as.numeric(choices$win_prob))
  choices$status_win <- suppressWarnings(as.numeric(choices$status_win))
  choices$status_lose <- suppressWarnings(as.numeric(choices$status_lose))
  
  endings$min_score <- suppressWarnings(as.numeric(endings$min_score))
  endings$max_score <- suppressWarnings(as.numeric(endings$max_score))
  
  list(
    eras = eras,
    roles = roles,
    traits = traits,
    events = events,
    choices = choices,
    endings = endings
  )
}


# ==============================================================================
# 2. 遊戲程式（結局判定、單關結算與手動遊玩 play_game）
# ==============================================================================

match_v2_ending <- function(score, early_out, infant_death, endings_df) {
  if (isTRUE(infant_death)) {
    row <- endings_df[endings_df$ending_id == "END_0", ]
    if (nrow(row) > 0) return(row[1, ])
    return(data.frame(
      ending_id = "END_0",
      ending_title = "襁褓夭折・未及見盛世",
      ending_desc = "尚未看清康雍乾的風雲變幻，便在幼年夭折於時代夾縫之中。",
      stringsAsFactors = FALSE
    ))
  }
  
  if (isTRUE(early_out) || score <= 0) {
    row <- endings_df[endings_df$ending_id == "END_5", ]
    if (nrow(row) > 0) return(row[1, ])
    return(data.frame(
      ending_id = "END_5",
      ending_title = "命途傾覆・中途折戟",
      ending_desc = "歷經風波卻在關卡中耗盡底氣，未及走到終局便已黯然退場。",
      stringsAsFactors = FALSE
    ))
  }
  
  comp_df <- endings_df[endings_df$ending_type == "COMPLETED" | grepl("^END_[1-4]$", endings_df$ending_id), ]
  for (i in seq_len(nrow(comp_df))) {
    lo <- comp_df$min_score[i]
    hi <- comp_df$max_score[i]
    if (!is.na(lo) && !is.na(hi) && score >= lo && score <= hi) {
      return(comp_df[i, ])
    }
  }
  
  data.frame(
    ending_id = "END_3",
    ending_title = "守成度日・平穩一生",
    ending_desc = "有驚無險走完八關，在盛世洪流中守住基本盤。",
    stringsAsFactors = FALSE
  )
}

step_v2_choice <- function(ev, gender, ans, score, shield_used, trait_row, choices_df) {
  opts <- choices_df[choices_df$event_id == ev$event_id & choices_df$gender == gender, ]
  if (nrow(opts) == 0) {
    opts <- choices_df[choices_df$event_id == ev$event_id, ]
  }
  sel <- opts[opts$choice_id == ans, ]
  if (nrow(sel) == 0) sel <- opts[1, ]
  sel <- sel[1, ]
  
  base_p <- if (!is.na(sel$win_prob[1])) sel$win_prob[1] else 0.5
  prob_mod <- if (!is.na(trait_row$win_prob_mod[1])) trait_row$win_prob_mod[1] else 0
  eff_p <- min(0.95, max(0.05, base_p + prob_mod))
  
  win_bonus <- if (!is.na(trait_row$win_bonus[1])) trait_row$win_bonus[1] else 0
  lose_mod <- if (!is.na(trait_row$lose_penalty_mod[1])) trait_row$lose_penalty_mod[1] else 0
  
  win_pts <- (if (!is.na(sel$status_win[1])) sel$status_win[1] else 1) + win_bonus
  lose_pts <- (if (!is.na(sel$status_lose[1])) sel$status_lose[1] else -1) + lose_mod
  
  exp_delta <- eff_p * win_pts + (1 - eff_p) * lose_pts
  is_win <- runif(1) <= eff_p
  delta <- if (is_win) win_pts else lose_pts
  new_score <- score + delta
  
  shield_triggered <- FALSE
  if (new_score <= 0) {
    if (isTRUE(trait_row$early_out_shield[1]) && !isTRUE(shield_used)) {
      new_score <- 1
      shield_used <- TRUE
      shield_triggered <- TRUE
    } else {
      new_score <- 0
    }
  }
  
  list(
    choice_id = as.character(sel$choice_id[1]),
    choice_label = as.character(sel$choice_label[1]),
    base_win_prob = base_p,
    eff_win_prob = eff_p,
    exp_delta = exp_delta,
    is_win = is_win,
    delta = delta,
    score = new_score,
    shield_used = shield_used,
    shield_triggered = shield_triggered,
    outcome_text = if (is_win) as.character(sel$win_text[1]) else as.character(sel$lose_text[1])
  )
}

play_game <- function(data_dir = "data/v2.0") {
  dat <- load_v2_data(data_dir)
  cat("\n================ 清代生存模擬 v2.0（三朝 × 8 關模式） ================\n")
  
  gender_in <- toupper(trimws(readline("請選擇性別（M = 男生, F = 女生，留白隨機）：")))
  if (!gender_in %in% c("M", "F")) {
    gender <- sample(c("M", "F"), 1, prob = c(0.51, 0.49))
  } else {
    gender <- gender_in
  }
  
  era_row <- dat$eras[sample(seq_len(nrow(dat$eras)), 1, prob = dat$eras$prob), ]
  role_pool <- dat$roles[dat$roles$gender == gender, ]
  if (nrow(role_pool) == 0) role_pool <- dat$roles
  role_row <- role_pool[sample(seq_len(nrow(role_pool)), 1, prob = role_pool$prob), ]
  trait_row <- dat$traits[sample(seq_len(nrow(dat$traits)), 1, prob = dat$traits$prob), ]
  
  cat(sprintf("\n【開局抽籤】朝代：%s（%s）｜性別：%s\n", era_row$era_name, era_row$era_id, gender))
  cat(sprintf("【身分】%s（階層：%s｜初始分數：%g｜開局夭折率：%.1f%%）\n",
              role_row$role_name, role_row$tier_group, role_row$init_status, role_row$infant_death_prob * 100))
  cat(sprintf("【特質】%s — %s\n", trait_row$trait_name, trait_row$flavor_desc))
  
  if (runif(1) <= role_row$infant_death_prob) {
    ed0 <- match_v2_ending(0, FALSE, TRUE, dat$endings)
    cat(sprintf("\n>>> 噩耗降臨：%s\n", role_row$death_reason))
    cat(sprintf("【最終結局】%s（%s）\n", ed0$ending_id, ed0$ending_title))
    return(invisible(list(ending_id = "END_0", role = role_row, trait = trait_row)))
  }
  
  score <- role_row$init_status
  shield_used <- FALSE
  early_out <- FALSE
  
  era_events <- dat$events[dat$events$era_id == era_row$era_id, ]
  era_events <- era_events[order(era_events$stage_no), ]
  if (nrow(era_events) > 8) era_events <- era_events[seq_len(8), ]
  
  for (i in seq_len(nrow(era_events))) {
    ev <- era_events[i, ]
    opts <- dat$choices[dat$choices$event_id == ev$event_id & dat$choices$gender == gender, ]
    opt_a <- opts[opts$choice_id == "A", ][1, ]
    opt_b <- opts[opts$choice_id == "B", ][1, ]
    
    cat(sprintf("\n--- 第 %d 關：%s（目前分數：%g）---\n", i, ev$event_title, score))
    cat(sprintf("%s\n", ev$event_desc))
    cat(sprintf("  [A]（激進）%s\n", opt_a$choice_label))
    cat(sprintf("  [B]（保守）%s\n", opt_b$choice_label))
    
    ans <- ""
    while (!ans %in% c("A", "B")) {
      ans <- toupper(trimws(readline("請輸入 A 或 B 抉擇：")))
    }
    
    res <- step_v2_choice(ev, gender, ans, score, shield_used, trait_row, dat$choices)
    score <- res$score
    shield_used <- res$shield_used
    
    cat(sprintf("  -> %s（%s｜變化 %+g 分｜目前分數：%g）\n",
                res$outcome_text, if (res$is_win) "成功" else "失敗", res$delta, score))
    if (isTRUE(res$shield_triggered)) {
      cat("  ★ 特質【銅牆鐵壁】發動！死撐在 1 分保住一命！\n")
    }
    
    if (score <= 0) {
      early_out <- TRUE
      break
    }
  }
  
  ed <- match_v2_ending(score, early_out, FALSE, dat$endings)
  cat(sprintf("\n================ 人生結算 ================\n"))
  cat(sprintf("最終分數：%g｜結局：%s — %s\n%s\n", score, ed$ending_id, ed$ending_title, ed$ending_desc))
  invisible(list(final_score = score, ending_id = ed$ending_id, role = role_row, trait = trait_row))
}

# ==============================================================================
# 3. 批量分析程式（批量模擬、統計表與 output/v2.0 六張圖表輸出）
# ==============================================================================

run_batch_sim <- function(n_sim = 10000, policies = c("aggressive", "conservative", "random"),
                          data_dir = "data/v2.0", out_dir = "output/v2.0", seed = 2026,
                          make_plots = TRUE, save_csv = FALSE, return_raw = FALSE) {
  paths <- resolve_v2_paths(data_dir = data_dir, out_dir = out_dir)
  v2_out_dir <- paths$out_dir
  dat <- load_v2_data(paths$data_dir)
  
  .sim_one_policy <- function(pol, pol_seed) {
    set.seed(pol_seed)
    out_list <- vector("list", n_sim)
    step_list <- vector("list", n_sim)
    
    for (s in seq_len(n_sim)) {
      gender <- sample(c("M", "F"), 1, prob = c(0.51, 0.49))
      era_row <- dat$eras[sample(seq_len(nrow(dat$eras)), 1, prob = dat$eras$prob), ]
      role_pool <- dat$roles[dat$roles$gender == gender, ]
      if (nrow(role_pool) == 0) role_pool <- dat$roles
      role_row <- role_pool[sample(seq_len(nrow(role_pool)), 1, prob = role_pool$prob), ]
      trait_row <- dat$traits[sample(seq_len(nrow(dat$traits)), 1, prob = dat$traits$prob), ]
      
      init_pts <- role_row$init_status[1]
      infant_death <- runif(1) <= role_row$infant_death_prob[1]
      
      if (isTRUE(infant_death)) {
        ed0 <- match_v2_ending(0, FALSE, TRUE, dat$endings)
        out_list[[s]] <- data.frame(
          sim_id = s,
          policy = pol,
          era_id = era_row$era_id[1],
          era_name = era_row$era_name[1],
          gender = gender,
          tier_group = role_row$tier_group[1],
          role_name = role_row$role_name[1],
          trait_name = trait_row$trait_name[1],
          infant_death = TRUE,
          early_out = FALSE,
          out_round = NA_integer_,
          init_pts = init_pts,
          final_score = 0,
          net_change = NA_real_,
          ending_id = as.character(ed0$ending_id[1]),
          stringsAsFactors = FALSE
        )
        next
      }
      
      score <- init_pts
      shield_used <- FALSE
      early_out <- FALSE
      out_round <- NA_integer_
      
      era_events <- dat$events[dat$events$era_id == era_row$era_id, ]
      era_events <- era_events[order(era_events$stage_no), ]
      if (nrow(era_events) > 8) era_events <- era_events[seq_len(8), ]
      
      s_rows <- vector("list", nrow(era_events))
      for (i in seq_len(nrow(era_events))) {
        ev <- era_events[i, ]
        ans <- switch(
          pol,
          "aggressive" = "A",
          "conservative" = "B",
          "random" = sample(c("A", "B"), 1),
          sample(c("A", "B"), 1)
        )
        st <- step_v2_choice(ev, gender, ans, score, shield_used, trait_row, dat$choices)
        score <- st$score
        shield_used <- st$shield_used
        
        s_rows[[i]] <- data.frame(
          policy = pol,
          era_name = era_row$era_name[1],
          gender = gender,
          stage_no = ev$stage_no[1],
          event_id = ev$event_id[1],
          event_title = ev$event_title[1],
          choice_id = st$choice_id,
          exp_delta = st$exp_delta,
          sim_win = as.numeric(st$is_win),
          sim_delta = st$delta,
          stringsAsFactors = FALSE
        )
        
        if (score <= 0) {
          early_out <- TRUE
          out_round <- i
          break
        }
      }
      
      ed <- match_v2_ending(score, early_out, FALSE, dat$endings)
      out_list[[s]] <- data.frame(
        sim_id = s,
        policy = pol,
        era_id = era_row$era_id[1],
        era_name = era_row$era_name[1],
        gender = gender,
        tier_group = role_row$tier_group[1],
        role_name = role_row$role_name[1],
        trait_name = trait_row$trait_name[1],
        infant_death = FALSE,
        early_out = early_out,
        out_round = out_round,
        init_pts = init_pts,
        final_score = score,
        net_change = score - init_pts,
        ending_id = as.character(ed$ending_id[1]),
        stringsAsFactors = FALSE
      )
      valid_s <- s_rows[!vapply(s_rows, is.null, logical(1))]
      if (length(valid_s) > 0) step_list[[s]] <- do.call(rbind, valid_s)
    }
    
    list(
      sim_df = do.call(rbind, out_list),
      step_df = do.call(rbind, step_list)
    )
  }
  
  target_pols <- unique(c(policies, "random"))
  res_list <- lapply(seq_along(target_pols), function(idx) {
    .sim_one_policy(target_pols[idx], seed + idx * 100)
  })
  names(res_list) <- target_pols
  
  all_sim <- do.call(rbind, lapply(res_list, function(x) x$sim_df))
  sim_R <- res_list[["random"]]$sim_df
  step_R <- res_list[["random"]]$step_df
  surv_R <- sim_R[!sim_R$infant_death, ]
  
  # [0] 開局抽到階級統計表（含開局夭折率與存活者淨分數變化）
  tier_f <- factor(sim_R$tier_group)
  tier_n <- as.vector(table(tier_f))
  surv_tier_f <- factor(surv_R$tier_group, levels = levels(tier_f))
  opening_tier_table <- data.frame(
    tier_group = levels(tier_f),
    drawn_n = tier_n,
    drawn_pct = round(tier_n / nrow(sim_R) * 100, 2),
    mean_init_pts = round(as.vector(tapply(sim_R$init_pts, tier_f, mean)), 2),
    infant_death_pct = round(as.vector(tapply(sim_R$infant_death, tier_f, mean)) * 100, 2),
    surv_mean_final = round(as.vector(tapply(surv_R$final_score, surv_tier_f, mean)), 2),
    surv_mean_net = round(as.vector(tapply(surv_R$net_change, surv_tier_f, mean)), 2),
    surv_median_net = round(as.vector(tapply(surv_R$net_change, surv_tier_f, median)), 2),
    stringsAsFactors = FALSE
  )
  
  # [1] 決策策略效應（END_0 ~ END_5）
  ending_lvls <- c("END_0", "END_1", "END_2", "END_3", "END_4", "END_5")
  pol_lvls <- c("aggressive", "conservative", "random")
  tbl_pol <- table(factor(all_sim$policy, levels = pol_lvls), factor(all_sim$ending_id, levels = ending_lvls))
  prop_pol <- round(prop.table(tbl_pol, margin = 1) * 100, 2)
  policy_table <- data.frame(
    policy = pol_lvls,
    prop_pol,
    surv_mean_final = round(as.vector(tapply(all_sim$final_score[!all_sim$infant_death],
                                             factor(all_sim$policy[!all_sim$infant_death], levels = pol_lvls), mean)), 2),
    early_out_pct = round(as.vector(tapply(all_sim$early_out[!all_sim$infant_death],
                                           factor(all_sim$policy[!all_sim$infant_death], levels = pol_lvls), mean)) * 100, 2),
    stringsAsFactors = FALSE
  )
  
  # [2] 朝代風險差異（存活進入關卡者）
  era_f <- factor(surv_R$era_name)
  era_table <- data.frame(
    era = levels(era_f),
    n_surv = as.vector(table(era_f)),
    mean_final = round(as.vector(tapply(surv_R$final_score, era_f, mean)), 2),
    median_final = round(as.vector(tapply(surv_R$final_score, era_f, median)), 2),
    sd_final = round(as.vector(tapply(surv_R$final_score, era_f, sd)), 2),
    mean_net = round(as.vector(tapply(surv_R$net_change, era_f, mean)), 2),
    early_out_pct = round(as.vector(tapply(surv_R$early_out, era_f, mean)) * 100, 2),
    stringsAsFactors = FALSE
  )
  
  # [3] 階層與性別結構
  grp_f <- factor(paste(surv_R$tier_group, surv_R$gender, sep = " / "))
  tier_gender_table <- data.frame(
    tier_gender = levels(grp_f),
    n_surv = as.vector(table(grp_f)),
    mean_init = round(as.vector(tapply(surv_R$init_pts, grp_f, mean)), 2),
    mean_final = round(as.vector(tapply(surv_R$final_score, grp_f, mean)), 2),
    mean_net = round(as.vector(tapply(surv_R$net_change, grp_f, mean)), 2),
    early_out_pct = round(as.vector(tapply(surv_R$early_out, grp_f, mean)) * 100, 2),
    stringsAsFactors = FALSE
  )
  
  # [4] 選項與事件敏感度
  opt_f <- factor(paste(step_R$event_id, step_R$gender, paste0("[", step_R$choice_id, "]"), sep = "_"))
  choice_table <- data.frame(
    event_gender_choice = levels(opt_f),
    picks = as.vector(table(opt_f)),
    sim_win_pct = round(as.vector(tapply(step_R$sim_win, opt_f, mean)) * 100, 1),
    exp_delta = round(as.vector(tapply(step_R$exp_delta, opt_f, mean)), 2),
    sim_delta = round(as.vector(tapply(step_R$sim_delta, opt_f, mean)), 2),
    stringsAsFactors = FALSE
  )
  choice_table <- choice_table[order(choice_table$exp_delta), ]
  
  # [5] 提前出局輪次分布（1~8 關）
  total_out <- sum(surv_R$early_out)
  round_f <- factor(surv_R$out_round[!is.na(surv_R$out_round)], levels = 1:8)
  round_cnt <- as.vector(table(round_f))
  balance_table <- data.frame(
    round = paste0("第 ", 1:8, " 關"),
    out_count = round_cnt,
    share_of_outs_pct = if (total_out > 0) round(round_cnt / total_out * 100, 2) else rep(0, 8),
    stringsAsFactors = FALSE
  )
  
  cat(sprintf("\n================ [0] 開局階級統計表（random, n = %d，淨變化限存活者） ================\n", n_sim))
  print(opening_tier_table, row.names = FALSE)
  cat(sprintf("\n================ [1] 決策策略效應（每策略 n = %d） ================\n", n_sim))
  print(policy_table, row.names = FALSE)
  cat(sprintf("\n================ [2] 朝代風險差異（random 存活者） ================\n"))
  print(era_table, row.names = FALSE)
  cat(sprintf("\n================ [3] 階層與性別結構（random 存活者） ================\n"))
  print(tier_gender_table, row.names = FALSE)
  cat(sprintf("\n================ [4] 選項期望值排序前 10 項（random） ================\n"))
  print(head(choice_table, 10), row.names = FALSE)
  cat(sprintf("\n================ [5] 第 1～8 關提前出局分布（總出局 %d / %d 存活者） ================\n",
              total_out, nrow(surv_R)))
  print(balance_table, row.names = FALSE)
  
  if (isTRUE(save_csv) || isTRUE(make_plots)) {
    if (!dir.exists(v2_out_dir)) dir.create(v2_out_dir, recursive = TRUE)
  }
  
  if (isTRUE(save_csv)) {
    write.csv(opening_tier_table, file.path(v2_out_dir, "table0_opening_tier_summary.csv"), row.names = FALSE, fileEncoding = "UTF-8")
    write.csv(policy_table, file.path(v2_out_dir, "table1_policy_summary.csv"), row.names = FALSE, fileEncoding = "UTF-8")
    write.csv(era_table, file.path(v2_out_dir, "table2_era_summary.csv"), row.names = FALSE, fileEncoding = "UTF-8")
    write.csv(tier_gender_table, file.path(v2_out_dir, "table3_tier_gender_summary.csv"), row.names = FALSE, fileEncoding = "UTF-8")
    write.csv(choice_table, file.path(v2_out_dir, "table4_choice_sensitivity.csv"), row.names = FALSE, fileEncoding = "UTF-8")
    write.csv(balance_table, file.path(v2_out_dir, "table5_round_dropout.csv"), row.names = FALSE, fileEncoding = "UTF-8")
  }
  
  if (isTRUE(make_plots)) {
    font_fam <- if (Sys.info()[["sysname"]] == "Darwin") "PingFang TC" else "sans"
    
    png(file.path(v2_out_dir, "plot0_opening_tier_dist.png"), width = 840, height = 520, res = 110)
    par(mar = c(6, 5, 4, 2), family = font_fam)
    bp0 <- barplot(opening_tier_table$drawn_pct, names.arg = opening_tier_table$tier_group, col = "#4e89ae",
                   main = sprintf("開局抽到各階層比例（%%，n = %s）", format(n_sim, big.mark = ",")),
                   ylab = "抽中比例（%）", ylim = c(0, max(opening_tier_table$drawn_pct) * 1.25))
    text(bp0, opening_tier_table$drawn_pct,
         labels = sprintf("%.1f%%\n(夭折%.1f%%)", opening_tier_table$drawn_pct, opening_tier_table$infant_death_pct),
         pos = 3, cex = 0.8)
    dev.off()
    
    png(file.path(v2_out_dir, "plot1_ending_by_policy.png"), width = 940, height = 540, res = 110)
    par(mar = c(5, 5, 4, 2), family = font_fam)
    barplot(t(prop_pol), beside = TRUE,
            col = c("#7f8c8d", "#2c5e8a", "#5b9bd5", "#a9c4d9", "#e69f00", "#c0392b"),
            names.arg = c("全選 A（激進）", "全選 B（保守）", "隨機選"),
            main = sprintf("不同策略結局分布（END_0～END_5，各 %s 筆）", format(n_sim, big.mark = ",")),
            ylab = "比例（%）", ylim = c(0, max(prop_pol) * 1.3),
            legend.text = c("END_0 夭折", "END_1 上上", "END_2 中上", "END_3 中平", "END_4 中下", "END_5 出局"),
            args.legend = list(x = "topright", bty = "n", cex = 0.8))
    dev.off()
    
    png(file.path(v2_out_dir, "plot2_score_by_era_random.png"), width = 820, height = 520, res = 110)
    par(mar = c(5, 5, 4, 2), family = font_fam)
    boxplot(final_score ~ era_name, data = surv_R, col = c("#dce8f2", "#e2efd9", "#fce4d6"),
            main = "康雍乾三朝最終分數分布（進入關卡者）", xlab = "朝代", ylab = "最終分數")
    points(seq_len(nrow(era_table)), era_table$mean_final, pch = 19, col = "#c0392b", cex = 1.2)
    dev.off()
    
    png(file.path(v2_out_dir, "plot3_tier_gender_net_and_out.png"), width = 1040, height = 540, res = 110)
    par(mfrow = c(1, 2), mar = c(5, 10, 4, 2), family = font_fam)
    tg_sub <- tier_gender_table[order(tier_gender_table$mean_net), ]
    barplot(tg_sub$mean_net, names.arg = tg_sub$tier_gender, horiz = TRUE, las = 1,
            col = ifelse(tg_sub$mean_net >= 0, "#4e89ae", "#d9534f"),
            main = "各階層×性別平均淨變化", xlab = "平均淨變化")
    abline(v = 0, lty = 2)
    par(mar = c(5, 4, 4, 2))
    bp3 <- barplot(tg_sub$early_out_pct, names.arg = rep("", nrow(tg_sub)), horiz = TRUE, las = 1,
                   col = "#e69f00", main = "各階層×性別提前出局率（%）", xlab = "提前出局率（%）")
    text(tg_sub$early_out_pct, bp3, labels = sprintf("%.1f%%", tg_sub$early_out_pct), pos = 4, cex = 0.8)
    dev.off()
    
    png(file.path(v2_out_dir, "plot4_choice_sensitivity.png"), width = 980, height = 620, res = 110)
    par(mar = c(5, 16, 4, 3), family = font_fam)
    n_ch <- nrow(choice_table)
    ch_sub <- choice_table[unique(c(seq_len(min(8, n_ch)), seq(max(1, n_ch - 7), n_ch))), ]
    bp4 <- barplot(ch_sub$exp_delta, names.arg = ch_sub$event_gender_choice, horiz = TRUE, las = 1, cex.names = 0.8,
                   col = ifelse(ch_sub$exp_delta >= 0, "#2e8b57", "#c0392b"),
                   main = "事件×性別×選項期望加減分排行", xlab = "期望分數變化（exp_delta）")
    abline(v = 0, lty = 2)
    text(ch_sub$exp_delta, bp4, labels = sprintf("%+.2f", ch_sub$exp_delta),
         pos = ifelse(ch_sub$exp_delta >= 0, 4, 2), cex = 0.8)
    dev.off()
    
    png(file.path(v2_out_dir, "plot5_round_dropout.png"), width = 840, height = 500, res = 110)
    par(mar = c(5, 5, 4, 2), family = font_fam)
    bp5 <- barplot(balance_table$share_of_outs_pct, names.arg = balance_table$round, col = "#c0392b",
                   main = "第 1～8 關提前出局者分布（%）", ylab = "占所有出局者比例（%）",
                   ylim = c(0, max(balance_table$share_of_outs_pct, 10) * 1.25))
    text(bp5, balance_table$share_of_outs_pct,
         labels = sprintf("%.1f%%\n(%d人)", balance_table$share_of_outs_pct, balance_table$out_count), pos = 3, cex = 0.8)
    dev.off()
  }
  
  cat(sprintf("\n完成！v2.0 圖表已輸出至 %s/ 資料夾。\n", v2_out_dir))
  
  summary_out <- list(
    opening_tier_table = opening_tier_table,
    policy_table = policy_table,
    era_table = era_table,
    tier_gender_table = tier_gender_table,
    choice_table = choice_table,
    balance_table = balance_table
  )
  
  if (isTRUE(return_raw)) return(list(all_sim = all_sim, step_R = step_R, summary = summary_out))
  invisible(summary_out)
}
