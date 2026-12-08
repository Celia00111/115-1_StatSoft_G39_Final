library(dplyr)
library(tidyr)
library(ggplot2)
library(reticulate)

resolve_qing_project_dir <- function(project_dir = NULL) {
  if (!is.null(project_dir) && nzchar(project_dir)) {
    cand <- normalizePath(project_dir, mustWork = TRUE)
    if (file.exists(file.path(cand, "data", "v3.0", "eras_3.0.csv"))) {
      return(cand)
    }
    stop("Provided project_dir does not contain data/v3.0/eras_3.0.csv")
  }
  
  # 1. 從目前工作目錄往上找專案根目錄（同時相容工作目錄在根目錄或 R script/ 底下）
  curr <- normalizePath(getwd(), mustWork = TRUE)
  repeat {
    if (file.exists(file.path(curr, "data", "v3.0", "eras_3.0.csv"))) {
      return(curr)
    }
    parent <- dirname(curr)
    if (identical(parent, curr)) break
    curr <- parent
  }
  
  # 2. 若工作目錄在更上層，往下尋找包含 data/v3.0/eras_3.0.csv 的目錄
  hits <- list.files(
    getwd(),
    pattern = "^eras_3\\.0\\.csv$",
    recursive = TRUE,
    full.names = TRUE
  )
  hits <- hits[basename(dirname(hits)) == "v3.0" & basename(dirname(dirname(hits))) == "data"]
  if (length(hits) > 0) {
    return(normalizePath(dirname(dirname(dirname(hits[1]))), mustWork = TRUE))
  }
  
  stop("Cannot locate project root containing data/v3.0/eras_3.0.csv. Please setwd() to the project folder or R script folder.")
}

run_qing_v3_pipeline <- function(n_per_strategy = 10000, seed = 3000, project_dir = NULL) {
  root_dir <- resolve_qing_project_dir(project_dir)
  py_file  <- file.path(root_dir, "R script", "v3.0.py")
  csv_dir  <- file.path(root_dir, "data", "v3.0")
  out_dir  <- file.path(root_dir, "output", "v3.0")
  
  if (!file.exists(py_file)) {
    stop("Cannot find R script/v3.0.py under project root: ", root_dir)
  }
  
  Sys.setenv(QING_PROJECT_ROOT = root_dir)
  
  cat(">>> Step 1: Running Python CSV quality check (R script/v3.0.py)...\n")
  reticulate::source_python(py_file)
  
  cat("\n>>> Step 2: Running R simulation & statistical analysis...\n")
  read_utf8_csv <- function(filename) {
    filepath <- file.path(csv_dir, filename)
    tryCatch(
      read.csv(filepath, fileEncoding = "UTF-8-BOM", stringsAsFactors = FALSE),
      error = function(e) read.csv(filepath, fileEncoding = "UTF-8", stringsAsFactors = FALSE)
    )
  }
  
  eras_3.0        <- read_utf8_csv("eras_3.0.csv") %>% mutate(prob = as.numeric(prob))
  roles_3.0       <- read_utf8_csv("roles_3.0.csv") %>%
    mutate(
      init_status       = as.numeric(init_status),
      infant_death_prob = as.numeric(infant_death_prob),
      prob              = as.numeric(prob)
    )
  traits_pool_3.0 <- read_utf8_csv("traits_pool_3.0.csv") %>%
    mutate(
      prob             = as.numeric(prob),
      win_prob_mod     = as.numeric(win_prob_mod),
      gain_mod         = as.numeric(gain_mod),
      loss_mod         = as.numeric(loss_mod),
      early_out_shield = as.logical(toupper(as.character(early_out_shield)))
    )
  events_3.0      <- read_utf8_csv("events_3.0.csv") %>%
    mutate(stage_no = as.integer(stage_no))
  choices_3.0     <- read_utf8_csv("choices_3.0.csv") %>%
    mutate(
      choice_id  = toupper(trimws(choice_id)),
      win_prob   = as.numeric(win_prob),
      win_delta  = as.numeric(win_delta),
      lose_delta = as.numeric(lose_delta)
    )
  endings_3.0     <- read_utf8_csv("endings_3.0.csv") %>%
    mutate(
      min_score    = as.numeric(min_score),
      max_score    = as.numeric(max_score),
      early_out    = as.logical(toupper(as.character(early_out))),
      infant_death = as.logical(toupper(as.character(infant_death)))
    )
  
  set.seed(seed)
  events_by_era      <- split(events_3.0[order(events_3.0$stage_no), ], events_3.0$era_id)
  roles_by_gender    <- split(roles_3.0, roles_3.0$gender)
  choice_lookup      <- choices_3.0 %>% mutate(key = paste(event_id, gender, choice_id, sep = "_"))
  choice_map         <- split(choice_lookup, choice_lookup$key)
  normal_endings_3.0 <- endings_3.0 %>% filter(!infant_death & !early_out) %>% arrange(desc(min_score))
  
  simulate_one_v3 <- function(strategy_label, p_choose_A) {
    gender <- ifelse(runif(1) < 0.51, "M", "F")
    era    <- eras_3.0[sample.int(nrow(eras_3.0), 1, prob = eras_3.0$prob), ]
    r_sub  <- roles_by_gender[[gender]]
    role   <- r_sub[sample.int(nrow(r_sub), 1, prob = r_sub$prob), ]
    trait  <- traits_pool_3.0[sample.int(nrow(traits_pool_3.0), 1, prob = traits_pool_3.0$prob), ]
    
    init_pts <- role$init_status
    if (runif(1) <= role$infant_death_prob) {
      return(data.frame(
        version = "3.0", strategy = strategy_label,
        era_id = era$era_id, era_name = era$era_name,
        gender = gender, tier_group = role$tier_group, role_name = role$role_name,
        trait_id = trait$trait_id, trait_name = trait$trait_name,
        init_pts = init_pts, final_score = 0L, ending_id = "END_0",
        stringsAsFactors = FALSE
      ))
    }
    
    score <- init_pts
    shield_used <- FALSE
    early_out <- FALSE
    era_evs <- events_by_era[[era$era_id]]
    
    for (i in seq_len(nrow(era_evs))) {
      ev_id <- era_evs$event_id[i]
      pick  <- ifelse(runif(1) < p_choose_A, "A", "B")
      ch    <- choice_map[[paste(ev_id, gender, pick, sep = "_")]]
      
      eff_prob <- min(0.95, max(0.05, ch$win_prob + trait$win_prob_mod))
      is_win   <- runif(1) <= eff_prob
      
      if (is_win) {
        delta <- max(1, ch$win_delta + trait$gain_mod)
      } else {
        delta <- min(-1, ch$lose_delta - trait$loss_mod)
      }
      
      score <- score + delta
      if (score <= 0) {
        if (isTRUE(trait$early_out_shield) && !shield_used) {
          score <- 1
          shield_used <- TRUE
        } else {
          score <- 0
          early_out <- TRUE
          break
        }
      }
    }
    
    ending_id <- if (early_out || score <= 0) {
      "END_5"
    } else {
      idx <- which(score >= normal_endings_3.0$min_score & score <= normal_endings_3.0$max_score)[1]
      normal_endings_3.0$ending_id[idx]
    }
    
    data.frame(
      version = "3.0", strategy = strategy_label,
      era_id = era$era_id, era_name = era$era_name,
      gender = gender, tier_group = role$tier_group, role_name = role$role_name,
      trait_id = trait$trait_id, trait_name = trait$trait_name,
      init_pts = init_pts, final_score = as.integer(score), ending_id = ending_id,
      stringsAsFactors = FALSE
    )
  }
  
  df_raw_3.0 <- bind_rows(
    replicate(n_per_strategy, simulate_one_v3("All_B", 0.0), simplify = FALSE),
    replicate(n_per_strategy, simulate_one_v3("Mixed_50", 0.5), simplify = FALSE),
    replicate(n_per_strategy, simulate_one_v3("All_A", 1.0), simplify = FALSE)
  )
  
  tier_rank_map   <- c(G_COMMON = 1L, G_URBAN = 2L, G_ELITE = 3L, G_PALACE = 4L)
  ending_rank_map <- c(END_4 = 1L, END_3 = 2L, END_2 = 3L, END_1 = 4L, END_5 = 0L, END_0 = 0L)
  
  df_all_3.0 <- df_raw_3.0 %>%
    mutate(
      origin_rank   = unname(tier_rank_map[tier_group]),
      ending_rank   = unname(ending_rank_map[ending_id]),
      upward_mobile = as.integer(ending_rank > origin_rank)
    )
  
  df_eligible_3.0 <- df_all_3.0 %>%
    filter(tier_group != "G_PALACE") %>%
    mutate(
      strategy   = factor(strategy, levels = c("All_B", "Mixed_50", "All_A")),
      era_id     = factor(era_id, levels = eras_3.0$era_id),
      gender     = factor(gender, levels = c("M", "F")),
      tier_group = factor(tier_group, levels = c("G_COMMON", "G_URBAN", "G_ELITE")),
      trait_id   = factor(trait_id, levels = traits_pool_3.0$trait_id)
    )
  
  cat("====================================================================\n")
  cat(sprintf("【大清生存模擬 3.0】翻身率總覽（每策略 %d 筆，共 %d 筆）\n",
              n_per_strategy, nrow(df_raw_3.0)))
  cat("====================================================================\n")
  cat(sprintf("1. 全體開局人口 (含 G_PALACE) N = %d，總體翻身比例 = %.2f%%\n",
              nrow(df_all_3.0), mean(df_all_3.0$upward_mobile) * 100))
  cat(sprintf("2. 翻身分析母體 (排除 G_PALACE，含 END_0 與 END_5) N = %d，有效翻身率 = %.2f%%\n\n",
              nrow(df_eligible_3.0), mean(df_eligible_3.0$upward_mobile) * 100))
  
  cramers_v <- function(tab) {
    chi <- suppressWarnings(chisq.test(tab, correct = FALSE))
    n <- sum(tab)
    k <- min(nrow(tab), ncol(tab))
    sqrt(as.numeric(chi$statistic) / (n * (k - 1)))
  }
  
  analyze_bivariate_3.0 <- function(data, var_name) {
    tbl <- data %>%
      group_by(.data[[var_name]]) %>%
      summarise(
        n = n(),
        n_mobile = sum(upward_mobile),
        rate_pct = round(mean(upward_mobile) * 100, 2),
        ci_low_pct = round(pmax(0, mean(upward_mobile) - 1.96 * sqrt(mean(upward_mobile)*(1-mean(upward_mobile))/n())) * 100, 2),
        ci_high_pct = round(pmin(1, mean(upward_mobile) + 1.96 * sqrt(mean(upward_mobile)*(1-mean(upward_mobile))/n())) * 100, 2),
        .groups = "drop"
      )
    ct  <- table(data[[var_name]], data$upward_mobile)
    chi <- suppressWarnings(chisq.test(ct))
    cv  <- cramers_v(ct)
    
    cat(sprintf("--- %s | chi2(%.0f) = %.2f, p = %.4g, Cramer's V = %.3f ---\n",
                var_name, chi$parameter, chi$statistic, chi$p.value, cv))
    print(as.data.frame(tbl), row.names = FALSE)
    cat("\n")
    invisible(tbl)
  }
  
  tbl_strategy <- analyze_bivariate_3.0(df_eligible_3.0, "strategy")
  tbl_era      <- analyze_bivariate_3.0(df_eligible_3.0, "era_id")
  tbl_gender   <- analyze_bivariate_3.0(df_eligible_3.0, "gender")
  tbl_tier     <- analyze_bivariate_3.0(df_eligible_3.0, "tier_group")
  tbl_trait    <- analyze_bivariate_3.0(df_eligible_3.0, "trait_id")
  
  logit_3.0 <- glm(
    upward_mobile ~ strategy + era_id + gender + tier_group + trait_id,
    data = df_eligible_3.0,
    family = binomial(link = "logit")
  )
  
  coef_mat <- summary(logit_3.0)$coefficients
  or_results_3.0 <- data.frame(
    term = rownames(coef_mat),
    estimate = round(coef_mat[, "Estimate"], 3),
    odds_ratio = round(exp(coef_mat[, "Estimate"]), 3),
    or_ci_low = round(exp(coef_mat[, "Estimate"] - 1.96 * coef_mat[, "Std. Error"]), 3),
    or_ci_high = round(exp(coef_mat[, "Estimate"] + 1.96 * coef_mat[, "Std. Error"]), 3),
    p_value = signif(coef_mat[, "Pr(>|z|)"], 4),
    sig = ifelse(coef_mat[, "Pr(>|z|)"] < 0.001, "***",
                 ifelse(coef_mat[, "Pr(>|z|)"] < 0.01, "**",
                        ifelse(coef_mat[, "Pr(>|z|)"] < 0.05, "*", ""))),
    row.names = NULL
  )
  
  cat("=== 二元羅吉斯回歸結果（Odds Ratio > 1 代表提高翻身勝算） ===\n")
  print(or_results_3.0, row.names = FALSE)
  
  if (dir.exists(out_dir)) unlink(out_dir, recursive = TRUE, force = TRUE)
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  
  tbl_tier_strat <- df_eligible_3.0 %>%
    group_by(tier_group, strategy) %>%
    summarise(
      n = n(),
      rate_pct = mean(upward_mobile) * 100,
      se_pct = sqrt(mean(upward_mobile) * (1 - mean(upward_mobile)) / n()) * 100,
      .groups = "drop"
    )
  
  p_tier_strat <- ggplot(tbl_tier_strat, aes(x = tier_group, y = rate_pct, fill = strategy)) +
    geom_col(position = position_dodge(width = 0.7), width = 0.6) +
    geom_errorbar(
      aes(ymin = pmax(0, rate_pct - 1.96 * se_pct), ymax = pmin(100, rate_pct + 1.96 * se_pct)),
      position = position_dodge(width = 0.7), width = 0.2
    ) +
    labs(
      title = sprintf("v3.0 Upward Mobility Rate by tier_group and strategy (n = %d each)", n_per_strategy),
      subtitle = "Excludes G_PALACE; includes END_0 and END_5; error bars = 95% CI",
      x = "tier_group",
      y = "upward_mobile Rate (%)",
      fill = "strategy"
    ) +
    theme_minimal(base_size = 12)
  
  p_trait <- ggplot(tbl_trait, aes(x = trait_id, y = rate_pct, fill = trait_id)) +
    geom_col(width = 0.6, show.legend = FALSE) +
    geom_errorbar(aes(ymin = ci_low_pct, ymax = ci_high_pct), width = 0.2) +
    labs(
      title = "v3.0 Upward Mobility Rate by trait_id (T1-T8)",
      subtitle = "Excludes G_PALACE; includes END_0 and END_5; error bars = 95% CI",
      x = "trait_id",
      y = "upward_mobile Rate (%)"
    ) +
    theme_minimal(base_size = 12)
  
  or_plot_df <- or_results_3.0 %>% filter(term != "(Intercept)")
  p_forest <- ggplot(or_plot_df, aes(x = reorder(term, odds_ratio), y = odds_ratio)) +
    geom_hline(yintercept = 1, linetype = "dashed", color = "#9e2a22") +
    geom_point(size = 2.5) +
    geom_errorbar(aes(ymin = or_ci_low, ymax = or_ci_high), width = 0.2) +
    coord_flip() +
    labs(
      title = "v3.0 Logistic Regression Odds Ratio (OR) for upward_mobile",
      subtitle = "Dashed line at OR = 1; 95% CI not crossing 1 indicates statistical significance",
      x = "Predictors",
      y = "Odds Ratio (95% CI)"
    ) +
    theme_minimal(base_size = 12)
  
  ggsave(file.path(out_dir, "tier_strategy_mobility_rate_v3.0.png"), p_tier_strat, width = 8, height = 5, dpi = 300)
  ggsave(file.path(out_dir, "trait_mobility_rate_v3.0.png"), p_trait, width = 8, height = 5, dpi = 300)
  ggsave(file.path(out_dir, "logistic_or_forest_v3.0.png"), p_forest, width = 8, height = 6, dpi = 300)
  
  cat(sprintf("\nAll v3.0 charts saved to: %s\n", normalizePath(out_dir, mustWork = FALSE)))
  
  invisible(list(
    project_dir   = root_dir,
    all_data      = df_all_3.0,
    eligible_data = df_eligible_3.0,
    logit_model   = logit_3.0,
    or_table      = or_results_3.0
  ))
}
