# ==============================================================================
# FTU MOTORCYCLE CHOICE EXPERIMENT — V3 POST-AUDIT SCRIPT
# Preserves V2 design matrix byte-for-byte; adds C1-C6 diagnostics & what-if power
# Root Seed: 20261115
# ==============================================================================

options(stringsAsFactors = FALSE, OutDec = ".")
ROOT_SEED <- 20261115L
set.seed(ROOT_SEED)

suppressPackageStartupMessages({
  library(logitr)
})

v3_dir <- if (file.exists("FTU_DCE_DESIGN_V3.R")) {
  "."
} else if (dir.exists("FTU_DCE_D_EFFICIENT_OUTPUT_V3")) {
  "FTU_DCE_D_EFFICIENT_OUTPUT_V3"
} else {
  stop("Please run from FTU_DCE_D_EFFICIENT_OUTPUT_V3/ (or repo root).")
}
v3_data_dir <- file.path(v3_dir, "data")
v2_dir <- file.path(v3_data_dir, "v2_base")
if (!dir.exists(v3_data_dir)) dir.create(v3_data_dir, recursive = TRUE)

t0 <- proc.time()
rds_v2  <- readRDS(file.path(v2_dir, "FTU_DCE_FINAL_RESULT_V2.rds"))
long_v2 <- read.csv(file.path(v2_dir, "FTU_DCE_DESIGN_LONG_V2.csv"))
comp_v2 <- read.csv(file.path(v2_dir, "FTU_DCE_DESIGN_COMPARISON_V2.csv"))
pow_v2  <- read.csv(file.path(v2_dir, "FTU_DCE_POWER_SIMULATION_V2.csv"))

# ------------------------------------------------------------------------------
# 1. C3: Clean COMPARISON_V3 (remove D_Eff_Within_Size_Pct)
# ------------------------------------------------------------------------------
comp_v3 <- comp_v2[, setdiff(names(comp_v2), "D_Eff_Within_Size_Pct")]
write.csv(comp_v3, file.path(v3_data_dir, "FTU_DCE_DESIGN_COMPARISON_V3.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ------------------------------------------------------------------------------
# 2. C1: Extract Exact Final Metrics directly from RDS selected_P1 & selected_P2
# ------------------------------------------------------------------------------
extract_final_metrics <- function(obj, sc) {
  d <- obj$diag
  df <- obj$df
  dB <- df[df$alt == "B", ]
  cor_B <- c(
    cor(dB$price, dB$cost),
    cor(dB$price, dB$gas_range),
    cor(dB$price, dB$gas_time)
  )
  data.frame(
    Scenario = sc,
    Total_Sets = d$n_sets, N_Blocks = d$n_blocks, Sets_Per_Block = d$sets_per_block,
    DB_Error = round(d$db_error, 6), D_Error_Null = round(d$d_err_null, 6),
    DB_Norm_Per_Set = round(d$db_norm_per_set, 4),
    Min_Eig_Zero = round(d$min_eig_zero, 6), Cond_Zero = round(d$cond_zero, 2),
    Rank = d$rank_zero, Rank_NL = d$rank_nl,
    Global_Balance = round(d$global_balance, 4), Block_Balance = round(d$block_balance, 4),
    Min_B_Combs = d$min_B_combs, Max_Abs_Cor_B = round(max(abs(cor_B)), 4),
    Duplicates = d$n_duplicates, Block_Miss_Count = d$block_miss_count,
    stringsAsFactors = FALSE
  )
}
exact_metrics <- rbind(
  extract_final_metrics(rds_v2$selected_P1, "P1"),
  extract_final_metrics(rds_v2$selected_P2, "P2")
)
write.csv(exact_metrics, file.path(v3_data_dir, "FTU_DCE_FINAL_EXACT_METRICS_V3.csv"), row.names = FALSE, fileEncoding = "UTF-8")
print(exact_metrics)

# ------------------------------------------------------------------------------
# 3. C4: Quantitative Collinearity / VIF Diagnostic for Cost_A / Cost_B Model
# ------------------------------------------------------------------------------
df_p1 <- rds_v2$selected_P1$df
df_p1$alt_B  <- as.numeric(df_p1$alt == "B")
df_p1$alt_C  <- as.numeric(df_p1$alt == "C")
df_p1$cost_A <- df_p1$cost * as.numeric(df_p1$alt == "A")
df_p1$cost_B <- df_p1$cost * as.numeric(df_p1$alt == "B")

cor_costB_altB <- cor(df_p1$cost_B, df_p1$alt_B)
X_altc <- df_p1[, c("alt_B", "alt_C", "price", "cost_A", "cost_B", "ev_range", "gas_range",
                    "ev_swap_10m", "ev_mode_trad", "ev_trad_time_c", "gas_time")]
r2_costB <- summary(lm(cost_B ~ ., data = X_altc))$r.squared
r2_altB  <- summary(lm(alt_B ~ ., data = X_altc))$r.squared
vif_costB <- 1 / (1 - r2_costB)
vif_altB  <- 1 / (1 - r2_altB)

c4_diag <- data.frame(
  Metric = c("cor(cost_B, alt_B)", "VIF(cost_B) in Alt-Specific Cost Model", "VIF(alt_B) in Alt-Specific Cost Model",
             "Pooled Cost D-Error", "Pooled Cost SE(cost)", "Alt-Specific Cost D-Error", "Alt-Specific Cost SE(cost_A)", "Alt-Specific Cost SE(cost_B)"),
  Value = round(c(cor_costB_altB, vif_costB, vif_altB,
                  rds_v2$c8_cost_diagnostic$pooled$d_err, rds_v2$c8_cost_diagnostic$pooled$se["cost"],
                  rds_v2$c8_cost_diagnostic$alt_specific$d_err, rds_v2$c8_cost_diagnostic$alt_specific$se["cost_A"],
                  rds_v2$c8_cost_diagnostic$alt_specific$se["cost_B"]), 4),
  stringsAsFactors = FALSE
)
write.csv(c4_diag, file.path(v3_data_dir, "FTU_DCE_C4_COLLINEARITY_V3.csv"), row.names = FALSE, fileEncoding = "UTF-8")
print(c4_diag)

# ------------------------------------------------------------------------------
# 4. C2 & C5: Monte Carlo Power Simulations (Baseline N=600,900 + What-Ifs)
# ------------------------------------------------------------------------------
build_X <- function(df) {
  cbind(
    altB = as.numeric(df$alt == "B"), altC = as.numeric(df$alt == "C"),
    price = df$price, cost = df$cost, ev_range = df$ev_range, gas_range = df$gas_range,
    ev_swap_10m = df$ev_swap_10m, ev_mode_trad = df$ev_mode_trad,
    ev_trad_time_c = df$ev_trad_time_c, gas_time = df$gas_time
  )
}

build_X_nl <- function(df) {
  isA <- as.numeric(df$alt == "A"); isB <- as.numeric(df$alt == "B"); isBC <- as.numeric(df$alt %in% c("B", "C"))
  cbind(
    build_X(df),
    price_sq     = (df$price - 3.5)^2 * as.numeric(df$alt != "C"),
    cost_A_sq    = (df$cost - 0.35)^2 * isA,
    ev_range_sq  = (df$ev_range - 1.5)^2 * isA,
    gas_range_sq = (df$gas_range - 2.6)^2 * isB,
    ev_trad_sq   = (df$ev_trad_time_c)^2 * df$ev_mode_trad,
    gas_time_sq  = (df$gas_time - 1.5)^2 * isBC
  )
}

run_mc_generic <- function(u_df, X_u, beta_true, par_names, sample_sizes, n_mc = 200L, scenario_label = "Baseline") {
  n_blk <- 6L
  n_sets <- nrow(u_df) / 3L
  V_u <- as.numeric(X_u %*% beta_true)
  probs_u <- matrix(0, nrow = n_sets, ncol = 3L)
  for (s in seq_len(n_sets)) {
    v <- V_u[((s-1)*3+1):(s*3)]; v <- v - max(v); probs_u[s, ] <- exp(v)/sum(exp(v))
  }
  # Attach columns from X_u into u_df for logitr
  df_base <- as.data.frame(X_u)
  out_list <- list()

  for (N_tot in sample_sizes) {
    n_rpb <- round(N_tot / n_blk)
    N_act <- n_rpb * n_blk
    rep_df <- df_base[rep(seq_len(nrow(df_base)), times = n_rpb), ]
    rep_df$obsID <- rep(seq_len(n_sets * n_rpb), each = 3L)
    K <- length(par_names)
    ests <- matrix(NA_real_, nrow = n_mc, ncol = K)
    ses  <- matrix(NA_real_, nrow = n_mc, ncol = K)
    set.seed(ROOT_SEED + N_act + nchar(scenario_label) * 17L)

    for (m in seq_len(n_mc)) {
      ch <- integer(nrow(rep_df))
      p_mat <- probs_u[rep(seq_len(n_sets), times = n_rpb), ]
      u_r <- runif(nrow(p_mat))
      pick <- ifelse(u_r <= p_mat[,1], 1L, ifelse(u_r <= p_mat[,1] + p_mat[,2], 2L, 3L))
      ch[(seq_len(nrow(p_mat)) - 1L) * 3L + pick] <- 1L
      rep_df$choice <- ch
      fit <- suppressMessages(tryCatch(logitr::logitr(data = rep_df, outcome = "choice", obsID = "obsID", pars = par_names), error = function(e) NULL))
      if (!is.null(fit)) {
        ests[m, ] <- as.numeric(coef(fit)); ses[m, ] <- as.numeric(sqrt(diag(vcov(fit))))
      }
    }
    ok <- complete.cases(ests, ses)
    ests <- ests[ok, , drop = FALSE]; ses <- ses[ok, , drop = FALSE]
    for (j in seq_len(K)) {
      tb <- beta_true[j]; mse <- mean(ses[, j])
      min_n <- if (abs(tb) > 1e-6) ceiling(N_act * (2.8016 * mse / abs(tb))^2) else NA_integer_
      out_list[[length(out_list) + 1L]] <- data.frame(
        Sample_Target = N_tot, N_Resp_Per_Block = n_rpb, N_Actual = N_act,
        N_MC_Valid = nrow(ests), Parameter = par_names[j], True_Beta = tb,
        Mean_Est = round(mean(ests[, j]), 4), Mean_Bias = round(mean(ests[, j] - tb), 4),
        RMSE = round(sqrt(mean((ests[, j] - tb)^2)), 4), Mean_SE = round(mse, 4),
        Coverage_95 = round(mean(abs(ests[, j] - tb) <= 1.96 * ses[, j]), 4),
        Power_Pct = round(100 * mean(abs(ests[, j] / ses[, j]) > 1.96), 2),
        Est_Min_N_Power80 = min_n, Scenario_WhatIf = scenario_label,
        stringsAsFactors = FALSE
      )
    }
    cat(sprintf("[%s] N=%d (%d reps) done.\n", scenario_label, N_act, nrow(ests)))
  }
  do.call(rbind, out_list)
}

par_lin <- c("altB", "altC", "price", "cost", "ev_range", "gas_range", "ev_swap_10m", "ev_mode_trad", "ev_trad_time_c", "gas_time")
beta_base <- c(0.0, 0.0, -0.35, -0.50, 0.25, 0.15, -0.15, -0.40, -0.15, -0.20)
beta_dbl  <- c(0.0, 0.0, -0.35, -0.50, 0.25, 0.30, -0.30, -0.40, -0.15, -0.20)

# Keep V2 baseline rows (with Scenario_WhatIf = "Baseline"), add N=600 & N=900
pow_v2$Scenario_WhatIf <- "Baseline"
pow_v2_extra <- run_mc_generic(df_p1, build_X(df_p1), beta_base, par_lin, c(600L, 900L), 200L, "Baseline")
pow_v2_extra$Parameter <- ifelse(pow_v2_extra$Parameter == "altB", "alt_B",
                          ifelse(pow_v2_extra$Parameter == "altC", "alt_C", pow_v2_extra$Parameter))

# What-If 1: Double effect on gas_range (+0.30) & ev_swap_10m (-0.30)
pow_dbl <- run_mc_generic(df_p1, build_X(df_p1), beta_dbl, par_lin, c(300L, 498L, 600L, 798L, 900L), 200L, "WhatIf_Double_Swap_GasRange")
pow_dbl$Parameter <- ifelse(pow_dbl$Parameter == "altB", "alt_B",
                     ifelse(pow_dbl$Parameter == "altC", "alt_C", pow_dbl$Parameter))

# What-If 2: 16-param Nonlinear Quadratic Model at N=498, 798, 900
X_nl <- build_X_nl(df_p1)
par_nl <- colnames(X_nl)
beta_nl <- c(beta_base, price_sq = 0.03, cost_A_sq = 0.40, ev_range_sq = -0.25, gas_range_sq = -0.20, ev_trad_sq = 0.02, gas_time_sq = -0.15)
pow_nl <- run_mc_generic(df_p1, X_nl, beta_nl, par_nl, c(498L, 798L, 900L), 200L, "WhatIf_Nonlinear_16Params")

pow_v3 <- rbind(pow_v2, pow_v2_extra, pow_dbl, pow_nl)
write.csv(pow_v3, file.path(v3_data_dir, "FTU_DCE_POWER_SIMULATION_V3.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ------------------------------------------------------------------------------
# 5. D1 & E3: Update Cost_Display in LONG_V3 & DISPLAY_V3 (Design matrix 100% identical!)
# ------------------------------------------------------------------------------
map_cost_pipe <- function(pct) {
  ifelse(pct == 10,  "10% × C (≈ ${e://Field/C_A10_TEXT})",
  ifelse(pct == 35,  "35% × C (≈ ${e://Field/C_A35_TEXT})",
  ifelse(pct == 65,  "65% × C (≈ ${e://Field/C_A65_TEXT})",
  ifelse(pct == 70,  "70% × C (≈ ${e://Field/C_B70_TEXT})",
  ifelse(pct == 75,  "75% × C (≈ ${e://Field/C_B75_TEXT})",
  ifelse(pct == 80,  "80% × C (≈ ${e://Field/C_B80_TEXT})",
         "100% × C (≈ ${e://Field/C_C100_TEXT})"))))))
}

long_v3 <- long_v2
long_v3$Cost_Display <- map_cost_pipe(long_v3$MonthlyCost_Pct_C)

# Verify design matrix columns are byte-for-byte identical to V2
mat_cols <- c("price", "cost", "ev_range", "gas_range", "ev_swap_10m", "ev_mode_trad", "ev_trad_time_c", "gas_time")
stopifnot(identical(long_v3[, mat_cols], long_v2[, mat_cols]))

write.csv(long_v3, file.path(v3_data_dir, "FTU_DCE_DESIGN_LONG_V3.csv"), row.names = FALSE, fileEncoding = "UTF-8", na = "")

disp_cols <- c("Scenario", "SetID", "blockID", "qID", "alt", "Alternative_Display",
               "Price_Display", "Cost_Display", "Range_Display", "Energy_Display", "LEZ_Display", "DCE_SetKey")
write.csv(long_v3[, disp_cols], file.path(v3_data_dir, "FTU_DCE_DESIGN_DISPLAY_V3.csv"), row.names = FALSE, fileEncoding = "UTF-8", na = "")

# E1: Updated Codebook V3
cb_v2 <- read.csv(file.path(v2_dir, "FTU_DCE_DESIGN_CODEBOOK_V2.csv"))
cb_v2$Description[cb_v2$Variable == "MonthlyCost_Pct_C"] <- paste0(
  cb_v2$Description[cb_v2$Variable == "MonthlyCost_Pct_C"],
  " | Lưu ý QSF V3: tính sẵn số tiền ước tính từ C_MID (giả định C_MID = 900.000 VNĐ cho khoảng >= 800.000 VNĐ/tháng; luôn lưu mã khoảng QID23 để phân tích độ nhạy)."
)
cb_v3 <- rbind(cb_v2, data.frame(
  Variable = "DB_Norm_Per_Set (in COMPARISON_V3)",
  Description = "Chỉ số chuẩn hóa theo số choice sets: DB_Norm_Per_Set = DB_Error * Total_Sets (thay thế D_Eff_Within_Size_Pct ở V2).",
  stringsAsFactors = FALSE
))
write.csv(cb_v3, file.path(v3_data_dir, "FTU_DCE_DESIGN_CODEBOOK_V3.csv"), row.names = FALSE, fileEncoding = "UTF-8")

saveRDS(list(
  seed = ROOT_SEED,
  session_info = sessionInfo(),
  comparison_table = comp_v3,
  selected_P1 = rds_v2$selected_P1,
  selected_P2 = rds_v2$selected_P2,
  exact_metrics = exact_metrics,
  c4_collinearity = c4_diag,
  power_simulation = pow_v3,
  design_long = long_v3
), file = file.path(v3_data_dir, "FTU_DCE_FINAL_RESULT_V3.rds"))

cat(sprintf("\nV3 R PIPELINE COMPLETED IN %.1f SECONDS.\n", as.numeric((proc.time() - t0)[3])))
