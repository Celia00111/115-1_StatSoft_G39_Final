resolve_qing_project_dir <- function(project_dir = NULL) {
  if (!is.null(project_dir) && nzchar(project_dir)) {
    cand <- normalizePath(project_dir, mustWork = TRUE);
    if (file.exists(file.path(cand, "data", "v3.0", "eras_3.0.csv"))) {
      return(cand);
    }
    stop("Provided project_dir does not contain data/v3.0/eras_3.0.csv");
  }
  curr <- normalizePath(getwd(), mustWork = TRUE);
  repeat {
    if (file.exists(file.path(curr, "data", "v3.0", "eras_3.0.csv"))) {
      return(curr);
    }
    parent <- dirname(curr);
    if (identical(parent, curr)) break;
    curr <- parent;
  }
  hits <- list.files(
    getwd(),
    pattern = "^eras_3\\.0\\.csv$",
    recursive = TRUE,
    full.names = TRUE
  );
  hits <- hits[basename(dirname(hits)) == "v3.0" & basename(dirname(dirname(hits))) == "data"];
  if (length(hits) > 0) {
    return(normalizePath(dirname(dirname(dirname(hits[1]))), mustWork = TRUE));
  }
  stop("Cannot locate project root containing data/v3.0/eras_3.0.csv.");
}

run_qing_v3_pipeline <- function(n_per_strategy = 10000, seed = 3000, project_dir = NULL) {
  root_dir <- resolve_qing_project_dir(project_dir);
  py_file  <- file.path(root_dir, "R script", "v3.0.py");
  csv_dir  <- file.path(root_dir, "data", "v3.0");
  out_dir  <- file.path(root_dir, "output", "v3.0");
  
  Sys.setenv(QING_PROJECT_ROOT = root_dir);
  
  cat(">>> Step 1: Checking Python CSV quality check (R script/v3.0.py)...\n");
  py_cmd <- Sys.which("python");
  if (nzchar(py_cmd) && file.exists(py_file)) {
    try(system2(py_cmd, args = shQuote(py_file)), silent = TRUE);
  } else {
    cat("(Skip Python check, starting R simulation directly)\n");
  }
  
  cat("\n>>> Step 2: Running R simulation & statistical analysis...\n");
  read_utf8_csv <- function(filename) {
    filepath <- file.path(csv_dir, filename);
    tryCatch(
      read.csv(filepath, fileEncoding = "UTF-8-BOM", stringsAsFactors = FALSE),
      error = function(e) read.csv(filepath, fileEncoding = "UTF-8", stringsAsFactors = FALSE)
    );
  };
  
  eras_3.0 <- read_utf8_csv("eras_3.0.csv");
  eras_3.0$prob <- as.numeric(eras_3.0$prob);
  
  roles_3.0 <- read_utf8_csv("roles_3.0.csv");
  roles_3.0$init_status       <- as.numeric(roles_3.0$init_status);
  roles_3.0$infant_death_prob <- as.numeric(roles_3.0$infant_death_prob);
  roles_3.0$prob              <- as.numeric(roles_3.0$prob);
  
  traits_pool_3.0 <- read_utf8_csv("traits_pool_3.0.csv");
  traits_pool_3.0$prob             <- as.numeric(traits_pool_3.0$prob);
  traits_pool_3.0$win_prob_mod     <- as.numeric(traits_pool_3.0$win_prob_mod);
  traits_pool_3.0$gain_mod         <- as.numeric(traits_pool_3.0$gain_mod);
  traits_pool_3.0$loss_mod         <- as.numeric(traits_pool_3.0$loss_mod);
  traits_pool_3.0$early_out_shield <- as.logical(toupper(as.character(traits_pool_3.0$early_out_shield)));
  
  events_3.0 <- read_utf8_csv("events_3.0.csv");
  events_3.0$stage_no <- as.integer(events_3.0$stage_no);
  
  choices_3.0 <- read_utf8_csv("choices_3.0.csv");
  choices_3.0$choice_id  <- toupper(trimws(choices_3.0$choice_id));
  choices_3.0$win_prob   <- as.numeric(choices_3.0$win_prob);
  choices_3.0$win_delta  <- as.numeric(choices_3.0$win_delta);
  choices_3.0$lose_delta <- as.numeric(choices_3.0$lose_delta);
  
  endings_3.0 <- read_utf8_csv("endings_3.0.csv");
  endings_3.0$min_score    <- as.numeric(endings_3.0$min_score);
  endings_3.0$max_score    <- as.numeric(endings_3.0$max_score);
  endings_3.0$early_out    <- as.logical(toupper(as.character(endings_3.0$early_out)));
  endings_3.0$infant_death <- as.logical(toupper(as.character(endings_3.0$infant_death)));
  
  set.seed(seed);
  events_by_era   <- split(events_3.0[order(events_3.0$stage_no), ], events_3.0$era_id);
  roles_by_gender <- split(roles_3.0, roles_3.0$gender);
  choices_3.0$key <- paste(choices_3.0$event_id, choices_3.0$gender, choices_3.0$choice_id, sep = "_");
  choice_map      <- split(choices_3.0, choices_3.0$key);
  
  normal_endings_3.0 <- endings_3.0[!endings_3.0$infant_death & !endings_3.0$early_out, ];
  normal_endings_3.0 <- normal_endings_3.0[order(-normal_endings_3.0$min_score), ];
  
  simulate_one_v3 <- function(strategy_label, p_choose_A) {
    gender <- ifelse(runif(1) < 0.51, "M", "F");
    era    <- eras_3.0[sample.int(nrow(eras_3.0), 1, prob = eras_3.0$prob), ];
    r_sub  <- roles_by_gender[[gender]];
    role   <- r_sub[sample.int(nrow(r_sub), 1, prob = r_sub$prob), ];
    trait  <- traits_pool_3.0[sample.int(nrow(traits_pool_3.0), 1, prob = traits_pool_3.0$prob), ];
    
    init_pts <- role$init_status;
    if (runif(1) <= role$infant_death_prob) {
      return(data.frame(
        version = "3.0", strategy = strategy_label,
        era_id = era$era_id, era_name = era$era_name,
        gender = gender, tier_group = role$tier_group, role_name = role$role_name,
        trait_id = trait$trait_id, trait_name = trait$trait_name,
        init_pts = init_pts, final_score = 0L, ending_id = "END_0",
        stringsAsFactors = FALSE
      ));
    }
    
    score <- init_pts;
    shield_used <- FALSE;
    early_out <- FALSE;
    era_evs <- events_by_era[[era$era_id]];
    
    for (i in seq_len(nrow(era_evs))) {
      ev_id <- era_evs$event_id[i];
      pick  <- ifelse(runif(1) < p_choose_A, "A", "B");
      ch    <- choice_map[[paste(ev_id, gender, pick, sep = "_")]];
      
      eff_prob <- min(0.95, max(0.05, ch$win_prob + trait$win_prob_mod));
      is_win   <- runif(1) <= eff_prob;
      
      if (is_win) {
        delta <- max(1, ch$win_delta + trait$gain_mod);
      } else {
        delta <- min(-1, ch$lose_delta - trait$loss_mod);
      }
      
      score <- score + delta;
      if (score <= 0) {
        if (isTRUE(trait$early_out_shield) && !shield_used) {
          score <- 1;
          shield_used <- TRUE;
        } else {
          score <- 0;
          early_out <- TRUE;
          break;
        }
      }
    }
    
    if (early_out || score <= 0) {
      ending_id <- "END_5";
    } else {
      idx <- which(score >= normal_endings_3.0$min_score & score <= normal_endings_3.0$max_score)[1];
      ending_id <- normal_endings_3.0$ending_id[idx];
    }
    
    data.frame(
      version = "3.0", strategy = strategy_label,
      era_id = era$era_id, era_name = era$era_name,
      gender = gender, tier_group = role$tier_group, role_name = role$role_name,
      trait_id = trait$trait_id, trait_name = trait$trait_name,
      init_pts = init_pts, final_score = as.integer(score), ending_id = ending_id,
      stringsAsFactors = FALSE
    );
  };
  
  df_raw_3.0 <- do.call(rbind, c(
    replicate(n_per_strategy, simulate_one_v3("All_B", 0.0), simplify = FALSE),
    replicate(n_per_strategy, simulate_one_v3("Mixed_50", 0.5), simplify = FALSE),
    replicate(n_per_strategy, simulate_one_v3("All_A", 1.0), simplify = FALSE)
  ));
  
  tier_rank_map   <- c(G_COMMON = 1L, G_URBAN = 2L, G_ELITE = 3L, G_PALACE = 4L);
  ending_rank_map <- c(END_4 = 1L, END_3 = 2L, END_2 = 3L, END_1 = 4L, END_5 = 0L, END_0 = 0L);
  
  df_all_3.0 <- df_raw_3.0;
  df_all_3.0$origin_rank   <- unname(tier_rank_map[df_all_3.0$tier_group]);
  df_all_3.0$ending_rank   <- unname(ending_rank_map[df_all_3.0$ending_id]);
  df_all_3.0$upward_mobile <- as.integer(df_all_3.0$ending_rank > df_all_3.0$origin_rank);
  
  df_eligible_3.0 <- df_all_3.0[df_all_3.0$tier_group != "G_PALACE", ];
  df_eligible_3.0$strategy   <- factor(df_eligible_3.0$strategy, levels = c("All_B", "Mixed_50", "All_A"));
  df_eligible_3.0$era_id     <- factor(df_eligible_3.0$era_id, levels = eras_3.0$era_id);
  df_eligible_3.0$gender     <- factor(df_eligible_3.0$gender, levels = c("M", "F"));
  df_eligible_3.0$tier_group <- factor(df_eligible_3.0$tier_group, levels = c("G_COMMON", "G_URBAN", "G_ELITE"));
  df_eligible_3.0$trait_id   <- factor(df_eligible_3.0$trait_id, levels = traits_pool_3.0$trait_id);
  
  cat("====================================================================\n");
  cat(sprintf("[Qing Survival Simulation 3.0] Summary (%d per strategy, %d total)\n",
              n_per_strategy, nrow(df_raw_3.0)));
  cat("====================================================================\n");
  cat(sprintf("1. All population (incl. G_PALACE) N = %d, Overall upward mobility = %.2f%%\n",
              nrow(df_all_3.0), mean(df_all_3.0$upward_mobile) * 100));
  cat(sprintf("2. Eligible population (excl. G_PALACE, incl. END_0 & END_5) N = %d, Effective mobility = %.2f%%\n\n",
              nrow(df_eligible_3.0), mean(df_eligible_3.0$upward_mobile) * 100));
  
  cramers_v <- function(tab) {
    chi <- suppressWarnings(chisq.test(tab, correct = FALSE));
    n <- sum(tab);
    k <- min(nrow(tab), ncol(tab));
    sqrt(as.numeric(chi$statistic) / (n * (k - 1)));
  };
  
  analyze_bivariate_3.0 <- function(data, var_name) {
    lvls <- levels(data[[var_name]]);
    rows <- lapply(lvls, function(lv) {
      sub <- data[data[[var_name]] == lv, ];
      n_sub <- nrow(sub);
      p_hat <- mean(sub$upward_mobile);
      se    <- sqrt(p_hat * (1 - p_hat) / n_sub);
      data.frame(
        level       = lv,
        n           = n_sub,
        n_mobile    = sum(sub$upward_mobile),
        rate_pct    = round(p_hat * 100, 2),
        ci_low_pct  = round(pmax(0, p_hat - 1.96 * se) * 100, 2),
        ci_high_pct = round(pmin(1, p_hat + 1.96 * se) * 100, 2),
        stringsAsFactors = FALSE
      );
    });
    tbl <- do.call(rbind, rows);
    names(tbl)[1] <- var_name;
    
    ct  <- table(data[[var_name]], data$upward_mobile);
    chi <- suppressWarnings(chisq.test(ct));
    cv  <- cramers_v(ct);
    
    cat(sprintf("--- %s | chi2(%.0f) = %.2f, p = %.4g, Cramer's V = %.3f ---\n",
                var_name, chi$parameter, chi$statistic, chi$p.value, cv));
    print(tbl, row.names = FALSE);
    cat("\n");
    invisible(tbl);
  };
  
  tbl_strategy <- analyze_bivariate_3.0(df_eligible_3.0, "strategy");
  tbl_era      <- analyze_bivariate_3.0(df_eligible_3.0, "era_id");
  tbl_gender   <- analyze_bivariate_3.0(df_eligible_3.0, "gender");
  tbl_tier     <- analyze_bivariate_3.0(df_eligible_3.0, "tier_group");
  tbl_trait    <- analyze_bivariate_3.0(df_eligible_3.0, "trait_id");
  
  logit_3.0 <- glm(
    upward_mobile ~ strategy + era_id + gender + tier_group + trait_id,
    data = df_eligible_3.0,
    family = binomial(link = "logit")
  );
  
  coef_mat <- summary(logit_3.0)$coefficients;
  or_results_3.0 <- data.frame(
    term       = rownames(coef_mat),
    estimate   = round(coef_mat[, "Estimate"], 3),
    odds_ratio = round(exp(coef_mat[, "Estimate"]), 3),
    or_ci_low  = round(exp(coef_mat[, "Estimate"] - 1.96 * coef_mat[, "Std. Error"]), 3),
    or_ci_high = round(exp(coef_mat[, "Estimate"] + 1.96 * coef_mat[, "Std. Error"]), 3),
    p_value    = signif(coef_mat[, "Pr(>|z|)"], 4),
    sig        = ifelse(coef_mat[, "Pr(>|z|)"] < 0.001, "***",
                        ifelse(coef_mat[, "Pr(>|z|)"] < 0.01, "**",
                               ifelse(coef_mat[, "Pr(>|z|)"] < 0.05, "*", ""))),
    row.names  = NULL,
    stringsAsFactors = FALSE
  );
  
  cat("=== Logistic Regression Results (Odds Ratio > 1 increases upward mobility odds) ===\n");
  print(or_results_3.0, row.names = FALSE);
  
  if (dir.exists(out_dir)) unlink(out_dir, recursive = TRUE, force = TRUE);
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE);
  
  strat_lvls <- levels(df_eligible_3.0$strategy);
  tier_lvls  <- levels(df_eligible_3.0$tier_group);
  grid_ts <- expand.grid(strategy = strat_lvls, tier_group = tier_lvls, stringsAsFactors = FALSE);
  ts_stats <- lapply(seq_len(nrow(grid_ts)), function(i) {
    sub <- df_eligible_3.0[df_eligible_3.0$strategy == grid_ts$strategy[i] &
                             df_eligible_3.0$tier_group == grid_ts$tier_group[i], ];
    p_hat <- mean(sub$upward_mobile);
    se    <- sqrt(p_hat * (1 - p_hat) / nrow(sub));
    c(rate = p_hat * 100, low = max(0, (p_hat - 1.96 * se) * 100), high = min(100, (p_hat + 1.96 * se) * 100));
  });
  ts_mat  <- do.call(rbind, ts_stats);
  rate_m  <- matrix(ts_mat[, "rate"], nrow = length(strat_lvls), ncol = length(tier_lvls));
  low_m   <- matrix(ts_mat[, "low"],  nrow = length(strat_lvls), ncol = length(tier_lvls));
  high_m  <- matrix(ts_mat[, "high"], nrow = length(strat_lvls), ncol = length(tier_lvls));
  
  png(file.path(out_dir, "tier_strategy_mobility_rate_v3.0.png"), width = 2400, height = 1500, res = 300);
  par(mar = c(5, 5, 4.5, 2));
  cols_strat <- c("#2B5C8F", "#6BAED6", "#D95F02");
  bp1 <- barplot(
    rate_m, beside = TRUE, names.arg = tier_lvls, col = cols_strat, border = NA,
    ylim = c(0, max(high_m, na.rm = TRUE) * 1.18),
    xlab = "tier_group", ylab = "upward_mobile Rate (%)",
    main = sprintf("v3.0 Upward Mobility Rate by tier_group and strategy (n = %d each)", n_per_strategy)
  );
  arrows(bp1, low_m, bp1, high_m, angle = 90, code = 3, length = 0.04, lwd = 1.2);
  mtext("Excludes G_PALACE; includes END_0 and END_5; error bars = 95% CI", side = 3, line = 0.3, cex = 0.85, col = "#444444");
  legend("topright", legend = strat_lvls, fill = cols_strat, bty = "n", title = "strategy");
  grid(nx = NA, ny = NULL, col = "#E0E0E0", lty = "dotted");
  dev.off();
  
  png(file.path(out_dir, "trait_mobility_rate_v3.0.png"), width = 2400, height = 1500, res = 300);
  par(mar = c(5, 5, 4.5, 2));
  cols_trait <- c("#1B9E77", "#D95F02", "#7570B3", "#E7298A", "#66A61E", "#E6AB02", "#A6761D", "#666666");
  bp2 <- barplot(
    tbl_trait$rate_pct, names.arg = tbl_trait$trait_id, col = cols_trait[seq_len(nrow(tbl_trait))], border = NA,
    ylim = c(0, max(tbl_trait$ci_high_pct, na.rm = TRUE) * 1.15),
    xlab = "trait_id", ylab = "upward_mobile Rate (%)",
    main = "v3.0 Upward Mobility Rate by trait_id (T1-T8)"
  );
  arrows(bp2, tbl_trait$ci_low_pct, bp2, tbl_trait$ci_high_pct, angle = 90, code = 3, length = 0.05, lwd = 1.2);
  mtext("Excludes G_PALACE; includes END_0 and END_5; error bars = 95% CI", side = 3, line = 0.3, cex = 0.85, col = "#444444");
  grid(nx = NA, ny = NULL, col = "#E0E0E0", lty = "dotted");
  dev.off();
  
  or_plot_df <- or_results_3.0[or_results_3.0$term != "(Intercept)", ];
  or_plot_df <- or_plot_df[order(or_plot_df$odds_ratio), ];
  y_pos <- seq_len(nrow(or_plot_df));
  x_min <- min(or_plot_df$or_ci_low, 0.8, na.rm = TRUE) * 0.9;
  x_max <- max(or_plot_df$or_ci_high, 1.2, na.rm = TRUE) * 1.05;
  
  png(file.path(out_dir, "logistic_or_forest_v3.0.png"), width = 2400, height = 1800, res = 300);
  par(mar = c(5, 11, 4.5, 2));
  plot(
    or_plot_df$odds_ratio, y_pos,
    xlim = c(x_min, x_max), ylim = c(0.5, nrow(or_plot_df) + 0.5),
    yaxt = "n", pch = 16, cex = 1.2, col = "#1F4E79",
    xlab = "Odds Ratio (95% CI)", ylab = "",
    main = "v3.0 Logistic Regression Odds Ratio (OR) for upward_mobile"
  );
  grid(col = "#E0E0E0", lty = "dotted");
  abline(v = 1, lty = 2, col = "#9e2a22", lwd = 1.5);
  arrows(or_plot_df$or_ci_low, y_pos, or_plot_df$or_ci_high, y_pos, angle = 90, code = 3, length = 0.04, lwd = 1.2);
  axis(2, at = y_pos, labels = or_plot_df$term, las = 1, cex.axis = 0.85);
  mtext("Dashed line at OR = 1; 95% CI not crossing 1 indicates statistical significance", side = 3, line = 0.3, cex = 0.85, col = "#444444");
  dev.off();
  
  cat(sprintf("\nAll v3.0 charts saved to: %s\n", normalizePath(out_dir, mustWork = FALSE)));
  
  invisible(list(
    project_dir   = root_dir,
    all_data      = df_all_3.0,
    eligible_data = df_eligible_3.0,
    logit_model   = logit_3.0,
    or_table      = or_results_3.0
  ));
}

res <- run_qing_v3_pipeline(n_per_strategy = 10000);
