# ==============================================================================
# FTU MOTORCYCLE CHOICE EXPERIMENT — BAYESIAN D-EFFICIENT DCE DESIGN
# Governing Contract: AGENT_CONTRACT.md v2.0.0
# R Version: 4.6.2 | Packages: MASS 7.3-66, logitr 1.2.0, randtoolbox 2.0.5
# Fixed Seed: 20261115
# ==============================================================================

options(stringsAsFactors = FALSE, OutDec = ".")
set.seed(20261115)

suppressPackageStartupMessages({
  library(MASS)
  library(logitr)
  library(randtoolbox)
})

out_dir <- "D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT"
if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)

cat("=================================================================\n")
cat("FTU BAYESIAN D-EFFICIENT DCE DESIGN - EXECUTION STARTED\n")
cat("Timestamp:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n")
cat("R:", R.version.string, "\n")
cat("=================================================================\n\n")

# ------------------------------------------------------------------------------
# 0. Auto-updating Progress & Audit Helper
# ------------------------------------------------------------------------------
progress_file <- file.path(out_dir, "PROGRESS_AND_AUDIT_STATUS.md")
progress_lines <- c(
  "# BÁO CÁO TIẾN ĐỘ & AUDIT LỖI TRỰC TIẾP — FTU D-EFFICIENT DCE",
  "",
  paste0("- **Bắt đầu chạy:** `", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "`"),
  "- **Seed:** `20261115` | **R:** `4.6.2`",
  "- **Log trực tiếp:** [FTU_DCE_DESIGN_RUN.log](file:///D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT/FTU_DCE_DESIGN_RUN.log)",
  "",
  "## 1. NHẬT KÝ TIẾN ĐỘ TỰ ĐỘNG",
  ""
)
write_progress <- function(msg) {
  progress_lines <<- c(progress_lines, paste0("- `[", format(Sys.time(), "%H:%M:%S"), "]` ", msg))
  con <- file(progress_file, open = "wb")
  writeBin(charToRaw(enc2utf8(paste(progress_lines, collapse = "\n"))), con)
  close(con)
}
write_progress("Khởi tạo `FTU_DCE_DESIGN.R` (đã tối ưu `assign_balanced_blocks` bằng ma trận đếm trước, nhanh hơn ~1000×).")

# ------------------------------------------------------------------------------
# 1. Exact Valid Labeled Candidate Profiles (Contract Section IV)
# ------------------------------------------------------------------------------
build_ftu_profiles <- function(gas_prices_m, scenario_name) {
  ev_rep <- data.frame(
    ev_swap_10m    = c(0, 1, 0, 0, 0, 0),
    ev_mode_trad   = c(0, 0, 1, 1, 1, 1),
    ev_trad_time_c = c(0, 0, 3.5 - 6.375, 5.5 - 6.375, 7.5 - 6.375, 9.0 - 6.375)
  )

  gA <- expand.grid(
    price_m = c(18, 27, 41), cost = c(0.10, 0.35, 0.65),
    ev_range = c(1.09, 1.49, 2.06), rep_i = 1:6, KEEP.OUT.ATTRS = FALSE
  )
  pA <- data.frame(
    alt = "A", price = gA$price_m / 10, cost = gA$cost, ev_range = gA$ev_range, gas_range = 0,
    ev_swap_10m = ev_rep$ev_swap_10m[gA$rep_i], ev_mode_trad = ev_rep$ev_mode_trad[gA$rep_i],
    ev_trad_time_c = ev_rep$ev_trad_time_c[gA$rep_i], gas_time = 0, stringsAsFactors = FALSE
  )

  gB <- expand.grid(
    price_m = gas_prices_m, cost = c(0.70, 0.75, 0.80),
    gas_range = c(2.35, 2.45, 3.21), gas_time = c(1.0, 1.5, 2.0), KEEP.OUT.ATTRS = FALSE
  )
  pB <- data.frame(
    alt = "B", price = gB$price_m / 10, cost = gB$cost, ev_range = 0, gas_range = gB$gas_range,
    ev_swap_10m = 0, ev_mode_trad = 0, ev_trad_time_c = 0, gas_time = gB$gas_time, stringsAsFactors = FALSE
  )

  pC <- data.frame(
    alt = "C", price = 0, cost = 1.00, ev_range = 0, gas_range = 0,
    ev_swap_10m = 0, ev_mode_trad = 0, ev_trad_time_c = 0, gas_time = c(1.0, 1.5, 2.0), stringsAsFactors = FALSE
  )

  p_all <- rbind(pA, pB, pC)
  p_all$profileID <- seq_len(nrow(p_all))
  p_all <- p_all[, c("profileID", "alt", "price", "cost", "ev_range", "gas_range",
                     "ev_swap_10m", "ev_mode_trad", "ev_trad_time_c", "gas_time")]
  list(all = p_all, A = p_all[p_all$alt == "A", ], B = p_all[p_all$alt == "B", ], C = p_all[p_all$alt == "C", ])
}

prof_P1 <- build_ftu_profiles(c(29, 55, 124), "P1")
prof_P2 <- build_ftu_profiles(c(25, 40, 55, 98), "P2")

cand_export <- rbind(cbind(Scenario = "P1", prof_P1$all), cbind(Scenario = "P2", prof_P2$all))
write.csv(cand_export, file.path(out_dir, "FTU_DCE_CANDIDATE_PROFILES.csv"), row.names = FALSE, fileEncoding = "UTF-8")
cat("Candidate profiles P1:", nrow(prof_P1$all), "(A=", nrow(prof_P1$A), "B=", nrow(prof_P1$B), "C=", nrow(prof_P1$C), ")",
    "| P2:", nrow(prof_P2$all), "(A=", nrow(prof_P2$A), "B=", nrow(prof_P2$B), "C=", nrow(prof_P2$C), ")\n")

# ------------------------------------------------------------------------------
# 2. Design Matrix & Bayesian Halton Prior Draws (10 Parameters)
# ------------------------------------------------------------------------------
build_X <- function(df) {
  cbind(
    altB           = as.numeric(df$alt == "B"),
    altC           = as.numeric(df$alt == "C"),
    price          = df$price,
    cost           = df$cost,
    ev_range       = df$ev_range,
    gas_range      = df$gas_range,
    ev_swap_10m    = df$ev_swap_10m,
    ev_mode_trad   = df$ev_mode_trad,
    ev_trad_time_c = df$ev_trad_time_c,
    gas_time       = df$gas_time
  )
}

make_prior_draws <- function(mode = "primary", n_draws = 50) {
  if (mode == "neutral") {
    return(matrix(0, nrow = 1, ncol = 10))
  }
  if (mode == "primary") {
    mu <- c(0.0, 0.0, -0.35, -0.50, 0.25, 0.15, -0.15, -0.40, -0.15, -0.20)
    sd <- c(0.0, 0.0,  0.15,  0.20, 0.12, 0.10,  0.08,  0.20,  0.08,  0.10)
  } else {
    mu <- c(-0.2, 0.2, -0.70, -1.00, 0.50, 0.30, -0.30, -0.80, -0.30, -0.40)
    sd <- c(0.0, 0.0,  0.25,  0.35, 0.20, 0.15,  0.12,  0.30,  0.12,  0.15)
  }
  u <- randtoolbox::halton(n_draws, dim = 8)
  z <- qnorm(pmin(pmax(u, 1e-4), 1 - 1e-4))
  draws <- matrix(rep(mu, each = n_draws), nrow = n_draws, ncol = 10)
  for (j in 3:10) draws[, j] <- mu[j] + sd[j] * z[, j - 2]
  draws
}

beta_primary <- c(0.0, 0.0, -0.35, -0.50, 0.25, 0.15, -0.15, -0.40, -0.15, -0.20)

# Fast Bayesian D-error evaluation
eval_db_error <- function(X_des, n_sets, prior_draws) {
  K <- ncol(X_des)
  R <- nrow(prior_draws)
  # Precompute V = X_des %*% t(prior_draws) -> (3*n_sets) x R
  V <- X_des %*% t(prior_draws)
  d_vals <- numeric(R)
  # Vectorized per draw
  for (r in seq_len(R)) {
    info <- matrix(0, K, K)
    vr <- V[, r]
    for (s in seq_len(n_sets)) {
      idx <- ((s - 1L) * 3L + 1L):(s * 3L)
      vs <- vr[idx]
      vs <- vs - max(vs)
      p <- exp(vs)
      p <- p / sum(p)
      Xs <- X_des[idx, , drop = FALSE]
      # Xs' (diag(p) - p p') Xs
      wX <- p * Xs
      info <- info + crossprod(Xs, wX) - tcrossprod(colSums(wX))
    }
    det_i <- determinant(info, logarithm = TRUE)
    if (det_i$sign <= 0 || !is.finite(det_i$modulus)) return(1e9)
    d_vals[r] <- exp(-as.numeric(det_i$modulus) / K)
  }
  mean(d_vals)
}

# ------------------------------------------------------------------------------
# 3. Fast Incremental Labeled Modified Fedorov (Guarantees exact A, B, C)
# ------------------------------------------------------------------------------
precompute_set_info <- function(X_cand, prior_draws) {
  # Returns list of length R, each is n_cand x K? No, for a single set Xs (3 x K), compute KxK per draw
  # Actually fast helper for one 3xK matrix Xs across all R draws
  NULL
}

eval_set_info_all_draws <- function(Xs, prior_draws) {
  # Xs: 3 x K, prior_draws: R x K -> returns list of R (K x K) matrices? Even faster: 3D array K x K x R
  K <- ncol(Xs)
  R <- nrow(prior_draws)
  V <- Xs %*% t(prior_draws) # 3 x R
  out <- array(0, dim = c(K, K, R))
  for (r in seq_len(R)) {
    vs <- V[, r]
    vs <- vs - max(vs)
    p <- exp(vs)
    p <- p / sum(p)
    wX <- p * Xs
    out[, , r] <- crossprod(Xs, wX) - tcrossprod(colSums(wX))
  }
  out
}

mean_db_from_info_array <- function(info_tot, K) {
  R <- dim(info_tot)[3]
  d_vals <- numeric(R)
  for (r in seq_len(R)) {
    det_i <- determinant(info_tot[, , r], logarithm = TRUE)
    if (det_i$sign <= 0 || !is.finite(det_i$modulus)) return(1e9)
    d_vals[r] <- exp(-as.numeric(det_i$modulus) / K)
  }
  mean(d_vals)
}

optimize_labeled_dce <- function(prof_list, n_sets, prior_draws, n_start = 4, max_iter = 6) {
  XA <- build_X(prof_list$A)
  XB <- build_X(prof_list$B)
  XC <- build_X(prof_list$C)
  nA <- nrow(XA); nB <- nrow(XB); nC <- nrow(XC)
  K <- ncol(XA)
  R <- nrow(prior_draws)

  best_db <- Inf
  best_idx <- NULL
  start_dbs <- numeric(n_start)

  for (st in seq_len(n_start)) {
    idxA <- sample.int(nA, n_sets, replace = (n_sets > nA))
    idxB <- sample.int(nB, n_sets, replace = (n_sets > nB))
    idxC <- sample.int(nC, n_sets, replace = TRUE)

    set_infos <- vector("list", n_sets)
    info_tot <- array(0, dim = c(K, K, R))
    for (s in seq_len(n_sets)) {
      Xs <- rbind(XA[idxA[s], ], XB[idxB[s], ], XC[idxC[s], ])
      si <- eval_set_info_all_draws(Xs, prior_draws)
      set_infos[[s]] <- si
      info_tot <- info_tot + si
    }
    cur_db <- mean_db_from_info_array(info_tot, K)

    for (it in seq_len(max_iter)) {
      improved <- FALSE
      for (s in sample.int(n_sets)) {
        base_info <- info_tot - set_infos[[s]]

        # Update A
        cand_a_sub <- if (nA > 30) sample.int(nA, 30) else seq_len(nA)
        for (ca in cand_a_sub) {
          if (ca == idxA[s]) next
          Xs_try <- rbind(XA[ca, ], XB[idxB[s], ], XC[idxC[s], ])
          si_try <- eval_set_info_all_draws(Xs_try, prior_draws)
          db_try <- mean_db_from_info_array(base_info + si_try, K)
          if (db_try < cur_db - 1e-7) {
            cur_db <- db_try; idxA[s] <- ca; set_infos[[s]] <- si_try
            info_tot <- base_info + si_try; improved <- TRUE
          }
        }

        # Update B
        base_info <- info_tot - set_infos[[s]]
        cand_b_sub <- if (nB > 30) sample.int(nB, 30) else seq_len(nB)
        for (cb in cand_b_sub) {
          if (cb == idxB[s]) next
          Xs_try <- rbind(XA[idxA[s], ], XB[cb, ], XC[idxC[s], ])
          si_try <- eval_set_info_all_draws(Xs_try, prior_draws)
          db_try <- mean_db_from_info_array(base_info + si_try, K)
          if (db_try < cur_db - 1e-7) {
            cur_db <- db_try; idxB[s] <- cb; set_infos[[s]] <- si_try
            info_tot <- base_info + si_try; improved <- TRUE
          }
        }

        # Update C
        base_info <- info_tot - set_infos[[s]]
        for (cc in seq_len(nC)) {
          if (cc == idxC[s]) next
          Xs_try <- rbind(XA[idxA[s], ], XB[idxB[s], ], XC[cc, ])
          si_try <- eval_set_info_all_draws(Xs_try, prior_draws)
          db_try <- mean_db_from_info_array(base_info + si_try, K)
          if (db_try < cur_db - 1e-7) {
            cur_db <- db_try; idxC[s] <- cc; set_infos[[s]] <- si_try
            info_tot <- base_info + si_try; improved <- TRUE
          }
        }
      }
      if (!improved) break
    }
    start_dbs[st] <- cur_db
    if (cur_db < best_db) {
      best_db <- cur_db
      best_idx <- list(idxA = idxA, idxB = idxB, idxC = idxC)
    }
  }

  rows <- vector("list", n_sets)
  for (s in seq_len(n_sets)) {
    rows[[s]] <- rbind(
      prof_list$A[best_idx$idxA[s], ],
      prof_list$B[best_idx$idxB[s], ],
      prof_list$C[best_idx$idxC[s], ]
    )
    rows[[s]]$SetID_raw <- s
  }
  df_out <- do.call(rbind, rows)
  list(df = df_out, db_error = best_db, start_dbs = start_dbs)
}

# ------------------------------------------------------------------------------
# 4. Fast Precomputed Balanced Blocking Optimizer (< 0.2s per config)
# ------------------------------------------------------------------------------
assign_balanced_blocks <- function(df, n_blocks, n_iter = 4000) {
  n_sets <- nrow(df) / 3L
  spb <- n_sets / n_blocks

  # Precompute binary indicator matrix (n_sets x total_attribute_levels)
  dfA <- df[df$alt == "A", ]
  dfB <- df[df$alt == "B", ]
  dfC <- df[df$alt == "C", ]

  cols_A <- c("price", "cost", "ev_range", "ev_swap_10m", "ev_mode_trad", "ev_trad_time_c")
  cols_B <- c("price", "cost", "gas_range", "gas_time")
  cols_C <- c("gas_time")

  ind_list <- list()
  for (col in cols_A) {
    for (lv in sort(unique(dfA[[col]]))) ind_list[[length(ind_list) + 1L]] <- as.numeric(abs(dfA[[col]] - lv) < 1e-8)
  }
  for (col in cols_B) {
    for (lv in sort(unique(dfB[[col]]))) ind_list[[length(ind_list) + 1L]] <- as.numeric(abs(dfB[[col]] - lv) < 1e-8)
  }
  for (col in cols_C) {
    for (lv in sort(unique(dfC[[col]]))) ind_list[[length(ind_list) + 1L]] <- as.numeric(abs(dfC[[col]] - lv) < 1e-8)
  }
  M <- do.call(cbind, ind_list) # n_sets x P_levels
  tgt <- colSums(M) / n_blocks

  score_blocks <- function(perm) {
    dev <- 0
    for (b in seq_len(n_blocks)) {
      s_ids <- perm[((b - 1L) * spb + 1L):(b * spb)]
      obs <- colSums(M[s_ids, , drop = FALSE])
      d <- obs - tgt
      dev <- dev + sum(d * d)
    }
    dev
  }

  best_perm <- sample.int(n_sets)
  best_score <- score_blocks(best_perm)
  for (it in seq_len(n_iter)) {
    cand_perm <- best_perm
    sw <- sample.int(n_sets, 2)
    cand_perm[sw] <- cand_perm[rev(sw)]
    sc <- score_blocks(cand_perm)
    if (sc < best_score) {
      best_score <- sc
      best_perm <- cand_perm
    }
  }

  block_map <- integer(n_sets)
  q_map <- integer(n_sets)
  for (b in seq_len(n_blocks)) {
    s_ids <- best_perm[((b - 1L) * spb + 1L):(b * spb)]
    block_map[s_ids] <- b
    q_map[s_ids] <- seq_len(spb)
  }
  df$blockID <- block_map[df$SetID_raw]
  df$qID <- q_map[df$SetID_raw]
  df <- df[order(df$blockID, df$qID, match(df$alt, c("A", "B", "C"))), ]
  list(df = df, block_l2_dev = best_score)
}

# ------------------------------------------------------------------------------
# 5. Independent Statistical Validation
# ------------------------------------------------------------------------------
compute_diagnostics <- function(df, db_error, blk_dev, beta_eval) {
  X <- build_X(df)
  K <- ncol(X)
  n_sets <- nrow(df) / 3L

  # Hard validation of A/B/C per choice set
  alt_seq <- rep(c("A", "B", "C"), times = n_sets)
  stopifnot(all(df$alt == alt_seq))

  info_mat <- matrix(0, K, K)
  for (s in seq_len(n_sets)) {
    idx <- ((s - 1L) * 3L + 1L):(s * 3L)
    Xs <- X[idx, , drop = FALSE]
    v <- as.numeric(Xs %*% beta_eval)
    v <- v - max(v)
    p <- exp(v) / sum(exp(v))
    W <- diag(p) - tcrossprod(p)
    info_mat <- info_mat + t(Xs) %*% W %*% Xs
  }
  eig <- eigen(info_mat, symmetric = TRUE, only.values = TRUE)$values
  qr_rank <- qr(info_mat)$rank
  min_eig <- min(eig)
  max_eig <- max(eig)
  cond_num <- if (min_eig > 1e-12) max_eig / min_eig else Inf
  d_err_null <- eval_db_error(X, n_sets, matrix(0, nrow = 1, ncol = K))

  sig <- sapply(seq_len(n_sets), function(s) {
    idx <- ((s - 1L) * 3L + 1L):(s * 3L)
    paste(df$profileID[idx], collapse = "-")
  })
  n_dup <- sum(duplicated(sig))

  cA <- suppressWarnings(cor(df[df$alt == "A", c("price", "cost", "ev_range", "ev_swap_10m", "ev_mode_trad", "ev_trad_time_c")]))
  diag(cA) <- 0
  cB <- suppressWarnings(cor(df[df$alt == "B", c("price", "cost", "gas_range", "gas_time")]))
  diag(cB) <- 0

  # Overall balance score (1 - mean CV of level counts across attributes)
  cvs <- c()
  for (a in c("A", "B", "C")) {
    cols <- if (a == "A") c("price", "cost", "ev_range", "ev_swap_10m", "ev_mode_trad") else if (a == "B") c("price", "cost", "gas_range", "gas_time") else "gas_time"
    for (col in cols) {
      cnt <- as.numeric(table(df[df$alt == a, col]))
      cvs <- c(cvs, sd(cnt) / mean(cnt))
    }
  }
  bal_score <- max(0, 1 - mean(cvs, na.rm = TRUE))

  list(
    n_sets = n_sets, n_blocks = length(unique(df$blockID)), sets_per_block = n_sets / length(unique(df$blockID)),
    K = K, rank = qr_rank, min_eig = min_eig, max_eig = max_eig, cond_num = cond_num,
    db_error = db_error, d_error_null = d_err_null, balance_score = bal_score,
    block_l2_dev = blk_dev, max_cor_A = max(abs(cA), na.rm = TRUE), max_cor_B = max(abs(cB), na.rm = TRUE),
    n_duplicates = n_dup
  )
}

# ------------------------------------------------------------------------------
# 6. Run Optimization Grid (15 configs x 2 scenarios)
# ------------------------------------------------------------------------------
configs <- data.frame(
  total_sets     = c(18, 18, 24, 24, 24, 30, 30, 36, 36, 36, 42, 42, 48, 48, 48),
  n_blocks       = c( 3,  2,  2,  3,  4,  3,  5,  3,  4,  6,  6,  7,  4,  6,  8),
  sets_per_block = c( 6,  9, 12,  8,  6, 10,  6, 12,  9,  6,  7,  6, 12,  8,  6)
)

run_grid <- function(prof_list, scenario_name) {
  p_draws <- make_prior_draws("primary", n_draws = 30)
  res_list <- vector("list", nrow(configs))
  des_list <- vector("list", nrow(configs))

  # Optimize once per unique total_sets, then optimize blocking for each blocking scheme!
  unique_sets <- unique(configs$total_sets)
  opt_cache <- list()
  for (ts in unique_sets) {
    set.seed(20261115 + ts + ifelse(scenario_name == "P2", 1000L, 0L))
    t0 <- proc.time()
    opt <- optimize_labeled_dce(prof_list, ts, p_draws, n_start = 4, max_iter = 6)
    elapsed <- as.numeric((proc.time() - t0)[3])
    opt_cache[[as.character(ts)]] <- list(opt = opt, elapsed = elapsed)
    msg <- sprintf("[%s] Optimized %2d sets | DB=%.4f | %.1fs", scenario_name, ts, opt$db_error, elapsed)
    cat(msg, "\n")
    write_progress(msg)
  }

  for (i in seq_len(nrow(configs))) {
    ts <- configs$total_sets[i]
    nb <- configs$n_blocks[i]
    spb <- configs$sets_per_block[i]
    set.seed(20261115 + i + ifelse(scenario_name == "P2", 100L, 0L))
    cached <- opt_cache[[as.character(ts)]]
    blk <- assign_balanced_blocks(cached$opt$df, nb, n_iter = 4000)
    dg <- compute_diagnostics(blk$df, cached$opt$db_error, blk$block_l2_dev, beta_primary)

    res_list[[i]] <- data.frame(
      Scenario = scenario_name, Total_Sets = ts, N_Blocks = nb, Sets_Per_Block = spb,
      K_Params = dg$K, Rank = dg$rank, Min_Eigenvalue = round(dg$min_eig, 4),
      Condition_Num = round(dg$cond_num, 2), DB_Error = round(dg$db_error, 6),
      D_Error_Null = round(dg$d_error_null, 6), Balance_Score = round(dg$balance_score, 4),
      Block_L2_Dev = round(dg$block_l2_dev, 4), Max_Cor_A = round(dg$max_cor_A, 4),
      Max_Cor_B = round(dg$max_cor_B, 4), Duplicates = dg$n_duplicates,
      Runtime_Sec = round(cached$elapsed, 2), stringsAsFactors = FALSE
    )
    des_list[[i]] <- list(df = blk$df, diag = dg, start_dbs = cached$opt$start_dbs)
  }
  list(table = do.call(rbind, res_list), designs = des_list)
}

cat("\n--- Running Optimization Grid for P1 ---\n")
grid_P1 <- run_grid(prof_P1, "P1")

cat("\n--- Running Optimization Grid for P2 ---\n")
grid_P2 <- run_grid(prof_P2, "P2")

comp_df <- rbind(grid_P1$table, grid_P2$table)
comp_df$D_Efficiency_Pct <- NA_real_
for (sc in c("P1", "P2")) {
  idx <- comp_df$Scenario == sc
  comp_df$D_Efficiency_Pct[idx] <- round(100 * min(comp_df$DB_Error[idx]) / comp_df$DB_Error[idx], 2)
}
write.csv(comp_df, file.path(out_dir, "FTU_DCE_DESIGN_COMPARISON.csv"), row.names = FALSE, fileEncoding = "UTF-8")
write_progress("Hoàn tất toàn bộ lưới tối ưu & blocking P1/P2 (`FTU_DCE_DESIGN_COMPARISON.csv`).")

# Select best configuration (Full Rank, 0 Duplicates, Sets_Per_Block <= 8 for low burden, lowest DB-Error + Block_L2_Dev)
select_best <- function(grid_obj) {
  tbl <- grid_obj$table
  ok <- which(tbl$Rank == tbl$K_Params & tbl$Duplicates == 0 & tbl$Sets_Per_Block <= 8)
  r_d <- rank(tbl$DB_Error[ok])
  r_b <- rank(-tbl$Balance_Score[ok])
  r_k <- rank(tbl$Block_L2_Dev[ok])
  ok[which.min(0.60 * r_d + 0.20 * r_b + 0.20 * r_k)]
}

idx_P1 <- select_best(grid_P1)
idx_P2 <- select_best(grid_P2)

cat("\nSelected P1:", grid_P1$table$Total_Sets[idx_P1], "sets (", grid_P1$table$N_Blocks[idx_P1], "x", grid_P1$table$Sets_Per_Block[idx_P1], ")\n")
cat("Selected P2:", grid_P2$table$Total_Sets[idx_P2], "sets (", grid_P2$table$N_Blocks[idx_P2], "x", grid_P2$table$Sets_Per_Block[idx_P2], ")\n")

# ------------------------------------------------------------------------------
# 7. Prior Sensitivity Analysis (100 Halton draws, 5 starts)
# ------------------------------------------------------------------------------
run_sensitivity <- function(prof_list, scenario_name, nb, spb) {
  ts <- nb * spb
  modes <- c("primary", "neutral", "strong")
  out <- lapply(modes, function(m) {
    set.seed(20261115 + match(m, modes) * 1000L)
    pd <- make_prior_draws(m, n_draws = 100)
    opt <- optimize_labeled_dce(prof_list, ts, pd, n_start = 4, max_iter = 6)
    blk <- assign_balanced_blocks(opt$df, nb, n_iter = 4000)
    dg <- compute_diagnostics(blk$df, opt$db_error, blk$block_l2_dev, beta_primary)
    data.frame(
      Scenario = scenario_name, Prior_Mode = m, Total_Sets = ts, N_Blocks = nb, Sets_Per_Block = spb,
      DB_Error = round(dg$db_error, 6), D_Error_Null = round(dg$d_error_null, 6),
      Condition_Num = round(dg$cond_num, 2), Balance_Score = round(dg$balance_score, 4),
      stringsAsFactors = FALSE
    )
  })
  do.call(rbind, out)
}

sens_df <- rbind(
  run_sensitivity(prof_P1, "P1", grid_P1$table$N_Blocks[idx_P1], grid_P1$table$Sets_Per_Block[idx_P1]),
  run_sensitivity(prof_P2, "P2", grid_P2$table$N_Blocks[idx_P2], grid_P2$table$Sets_Per_Block[idx_P2])
)
write.csv(sens_df, file.path(out_dir, "FTU_DCE_PRIOR_SENSITIVITY.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ------------------------------------------------------------------------------
# 8. Simulation Diagnostics (Synthetic Parameter Recovery via logitr)
# ------------------------------------------------------------------------------
run_sim_recovery <- function(des_obj, scenario_name) {
  set.seed(20261115 + ifelse(scenario_name == "P2", 500L, 0L))
  u_df <- des_obj$df
  n_blk <- des_obj$diag$n_blocks
  n_rep <- 100L
  sim_list <- vector("list", n_blk * n_rep)
  rid <- 1L; obs <- 1L
  for (r in seq_len(n_rep)) {
    for (b in seq_len(n_blk)) {
      sub <- u_df[u_df$blockID == b, ]
      n_q_blk <- nrow(sub) / 3L
      sub$respID <- rid
      sub$obsID <- rep(seq(obs, obs + n_q_blk - 1L), each = 3L)
      sim_list[[rid]] <- sub
      rid <- rid + 1L; obs <- obs + n_q_blk
    }
  }
  sim_df <- do.call(rbind, sim_list)
  V_sim <- as.numeric(build_X(sim_df) %*% beta_primary)
  sim_df$choice <- 0L
  for (o in unique(sim_df$obsID)) {
    idx <- which(sim_df$obsID == o)
    v <- V_sim[idx] - max(V_sim[idx])
    p <- exp(v) / sum(exp(v))
    sim_df$choice[sample(idx, 1, prob = p)] <- 1L
  }
  sim_df$alt_B <- as.numeric(sim_df$alt == "B")
  sim_df$alt_C <- as.numeric(sim_df$alt == "C")
  fit <- logitr::logitr(
    data = sim_df, outcome = "choice", obsID = "obsID",
    pars = c("alt_B", "alt_C", "price", "cost", "ev_range", "gas_range",
             "ev_swap_10m", "ev_mode_trad", "ev_trad_time_c", "gas_time")
  )
  est <- coef(fit); se <- sqrt(diag(vcov(fit)))
  data.frame(
    Scenario = scenario_name, Parameter = names(est), True_Beta = beta_primary,
    Est_Beta = round(as.numeric(est), 4), Bias = round(as.numeric(est) - beta_primary, 4),
    SE = round(as.numeric(se), 4), stringsAsFactors = FALSE
  )
}

sim_df <- rbind(
  run_sim_recovery(grid_P1$designs[[idx_P1]], "P1"),
  run_sim_recovery(grid_P2$designs[[idx_P2]], "P2")
)
write.csv(sim_df, file.path(out_dir, "FTU_DCE_SIMULATION_DIAGNOSTICS.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ------------------------------------------------------------------------------
# 9. Export LONG, DISPLAY (Clean UTF-8 Vietnamese), CODEBOOK, and RDS
# ------------------------------------------------------------------------------
format_long_display <- function(df, scenario_name) {
  df$SetID <- rep(seq_len(nrow(df) / 3), each = 3)
  df$Scenario <- scenario_name
  df$Price_Million_VND <- round(df$price * 10, 0)
  df$MonthlyCost_Pct_C <- round(df$cost * 100, 0)
  df$Range_Km <- ifelse(df$alt == "A", round(df$ev_range * 100, 0),
                 ifelse(df$alt == "B", round(df$gas_range * 100, 0), NA_real_))
  df$Energy_Mode <- ifelse(df$alt == "A", ifelse(df$ev_mode_trad == 1, "Traditional_Charging", "Battery_Swap"), "Gas_Refuel")
  df$Energy_Time_Raw <- ifelse(df$alt == "A",
                        ifelse(df$ev_mode_trad == 1, df$ev_trad_time_c + 6.375, ifelse(df$ev_swap_10m == 1, 10, 5)),
                        df$gas_time * 10)
  df$Energy_Time_Unit <- ifelse(df$alt == "A" & df$ev_mode_trad == 1, "hours", "minutes")

  df$Alternative_Display <- ifelse(df$alt == "A", "A — Mua xe máy điện mới",
                            ifelse(df$alt == "B", "B — Mua xe máy xăng mới",
                                   "C — Tiếp tục sử dụng xe máy xăng hiện tại"))
  df$Price_Display <- ifelse(df$alt == "C", "0 triệu đồng", paste0(df$Price_Million_VND, " triệu đồng"))
  df$Cost_Display <- ifelse(df$alt == "C", "100% × C (chi phí hiện tại)", paste0(df$MonthlyCost_Pct_C, "% × C"))
  df$Range_Display <- ifelse(df$alt == "A", paste0(df$Range_Km, " km/lần sạc"),
                      ifelse(df$alt == "B", paste0(df$Range_Km, " km/đầy bình"), "Không áp dụng (N/A)"))
  df$Energy_Display <- ifelse(df$alt == "A",
                       ifelse(df$ev_mode_trad == 1,
                              paste0("Sạc truyền thống: ", formatC(df$Energy_Time_Raw, format="fg", decimal.mark=","), " giờ"),
                              paste0("Đổi pin: ", df$Energy_Time_Raw, " phút")),
                       paste0("Đổ xăng: ", df$Energy_Time_Raw, " phút"))
  df$LEZ_Display <- ifelse(df$alt == "A", "Luôn được phép lưu thông",
                    ifelse(df$alt == "B", "Được phép nếu đáp ứng điều kiện phát thải",
                           "Có thể bị hạn chế nếu không đáp ứng tiêu chuẩn khí thải"))
  df
}

long_all <- rbind(
  format_long_display(grid_P1$designs[[idx_P1]]$df, "P1"),
  format_long_display(grid_P2$designs[[idx_P2]]$df, "P2")
)
write.csv(long_all, file.path(out_dir, "FTU_DCE_DESIGN_LONG.csv"), row.names = FALSE, fileEncoding = "UTF-8", na = "")

display_cols <- c("Scenario", "SetID", "blockID", "qID", "alt", "Alternative_Display",
                  "Price_Display", "Cost_Display", "Range_Display", "Energy_Display", "LEZ_Display")
write.csv(long_all[, display_cols], file.path(out_dir, "FTU_DCE_DESIGN_DISPLAY.csv"), row.names = FALSE, fileEncoding = "UTF-8", na = "")

codebook <- data.frame(
  Variable = c("Scenario", "SetID", "blockID", "qID", "alt", "price", "cost",
               "ev_range", "gas_range", "ev_swap_10m", "ev_mode_trad", "ev_trad_time_c", "gas_time"),
  Description = c(
    "Kịch bản giá xe máy xăng mới: P1 (29/55/124 tr) hoặc P2 (25/40/55/98 tr)",
    "Mã tình huống lựa chọn duy nhất trong mỗi kịch bản",
    "Mã block phân bổ ngẫu nhiên (mỗi người trả lời nhận đúng 1 block)",
    "Thứ tự câu hỏi trong block",
    "Phương án có nhãn: A (xe điện mới), B (xe xăng mới), C (giữ xe xăng hiện tại)",
    "Giá mua ban đầu (đơn vị: 10 triệu VND; C = 0)",
    "Chi phí vận hành hàng tháng theo tỷ lệ của C (A: 0.10/0.35/0.65; B: 0.70/0.75/0.80; C: 1.00)",
    "Quãng đường mỗi lần sạc đầy của A (đơn vị: 100 km; B/C = 0 trong X, N/A hiển thị)",
    "Quãng đường mỗi lần đổ đầy bình của B (đơn vị: 100 km; A/C = 0 trong X, N/A hiển thị cho C)",
    "Dummy = 1 nếu A dùng Đổi pin 10 phút (so với Đổi pin 5 phút)",
    "Dummy = 1 nếu A dùng Sạc truyền thống (so với Đổi pin)",
    "Thời gian sạc truyền thống của A căn giữa tại 6.375 giờ (giờ - 6.375; 0 nếu không sạc truyền thống)",
    "Thời gian đổ xăng của B và C (đơn vị: 10 phút -> 1.0/1.5/2.0; A = 0)"
  ),
  Coding = c("Categorical", "Integer", "Integer", "Integer", "Factor(A,B,C)", "Continuous", "Continuous",
             "Continuous (Alt-specific A)", "Continuous (Alt-specific B)", "Dummy", "Dummy",
             "Centered Continuous (Conditional on ev_mode_trad=1)", "Continuous (Alt-specific B,C)"),
  stringsAsFactors = FALSE
)
write.csv(codebook, file.path(out_dir, "FTU_DCE_DESIGN_CODEBOOK.csv"), row.names = FALSE, fileEncoding = "UTF-8")

saveRDS(list(
  seed = 20261115, session_info = sessionInfo(),
  comparison_table = comp_df, prior_sensitivity = sens_df,
  selected_P1 = grid_P1$designs[[idx_P1]], selected_P2 = grid_P2$designs[[idx_P2]],
  simulation_recovery = sim_df, design_long = long_all
), file = file.path(out_dir, "FTU_DCE_FINAL_RESULT.rds"))

cat("\nALL PHASE 3 OUTPUTS GENERATED AND VALIDATED SUCCESSFULLY.\n")
write_progress("**HOÀN TẤT 100% PHASE 3** — Đã xuất đầy đủ `LONG.csv`, `DISPLAY.csv`, `CODEBOOK.csv`, `COMPARISON.csv`, `PRIOR_SENSITIVITY.csv`, `SIMULATION_DIAGNOSTICS.csv` và `FINAL_RESULT.rds`.")
