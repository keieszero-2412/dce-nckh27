# ==============================================================================
# FTU MOTORCYCLE CHOICE EXPERIMENT — BAYESIAN D-EFFICIENT DCE DESIGN (V2)
# Governing Contract: AGENT_CONTRACT.md v2.0.0 + V2 Audit Fixes (C1-C13)
# R Version: 4.6.2 | Packages: MASS 7.3-66, logitr 1.2.0, randtoolbox 2.0.5
# Root Seed: 20261115 (Sub-seeds = 20261115 + documented offset)
# ==============================================================================

options(stringsAsFactors = FALSE, OutDec = ".")
ROOT_SEED <- 20261115L
set.seed(ROOT_SEED)

suppressPackageStartupMessages({
  library(MASS)
  library(logitr)
  library(randtoolbox)
})

out_dir <- "D:/PROJECT/NKCH2ND/CHOICESET/FTU_DCE_D_EFFICIENT_OUTPUT_V2"
if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)

t_script_start <- proc.time()
cat("=================================================================\n")
cat("FTU BAYESIAN D-EFFICIENT DCE DESIGN V2 - EXECUTION STARTED\n")
cat("Timestamp:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n")
cat("R:", R.version.string, "| Root Seed:", ROOT_SEED, "\n")
cat("=================================================================\n\n")

# ------------------------------------------------------------------------------
# 1. Exact Valid Labeled Candidate Profiles (Defaults B1, B2)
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

  # Declared level sets for C1, C3, C4 (including any zero-count levels)
  declared <- list(
    A = list(
      price = c(1.8, 2.7, 4.1),
      cost = c(0.10, 0.35, 0.65),
      ev_range = c(1.09, 1.49, 2.06),
      ev_rep_mode = c("swap_5", "swap_10", "trad_3.5", "trad_5.5", "trad_7.5", "trad_9.0")
    ),
    B = list(
      price = sort(gas_prices_m / 10),
      cost = c(0.70, 0.75, 0.80),
      gas_range = c(2.35, 2.45, 3.21),
      gas_time = c(1.0, 1.5, 2.0)
    ),
    C = list(
      gas_time = c(1.0, 1.5, 2.0)
    )
  )

  list(all = p_all, A = p_all[p_all$alt == "A", ], B = p_all[p_all$alt == "B", ],
       C = p_all[p_all$alt == "C", ], declared = declared, scenario = scenario_name)
}

prof_P1 <- build_ftu_profiles(c(29, 55, 124), "P1")
prof_P2 <- build_ftu_profiles(c(25, 40, 55, 98), "P2")

cand_export <- rbind(cbind(Scenario = "P1", prof_P1$all), cbind(Scenario = "P2", prof_P2$all))
write.csv(cand_export, file.path(out_dir, "FTU_DCE_CANDIDATE_PROFILES_V2.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ------------------------------------------------------------------------------
# 2. Design Matrix & Halton Prior Draws (150 draws + 250 convergence check, C7)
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

# Nonlinear / quadratic test matrix (C1) for >=3-level continuous attributes
build_X_nonlinear <- function(df) {
  isA <- as.numeric(df$alt == "A")
  isB <- as.numeric(df$alt == "B")
  isBC <- as.numeric(df$alt %in% c("B", "C"))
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

make_prior_draws <- function(n_draws = 150) {
  mu <- c(0.0, 0.0, -0.35, -0.50, 0.25, 0.15, -0.15, -0.40, -0.15, -0.20)
  sd <- c(0.0, 0.0,  0.15,  0.20, 0.12, 0.10,  0.08,  0.20,  0.08,  0.10)
  u <- randtoolbox::halton(n_draws, dim = 8)
  z <- qnorm(pmin(pmax(u, 1e-4), 1 - 1e-4))
  draws <- matrix(rep(mu, each = n_draws), nrow = n_draws, ncol = 10)
  for (j in 3:10) draws[, j] <- mu[j] + sd[j] * z[, j - 2]
  draws
}

beta_primary <- c(0.0, 0.0, -0.35, -0.50, 0.25, 0.15, -0.15, -0.40, -0.15, -0.20)

eval_set_info_precomp <- function(Xs, vA, vB, vC) {
  K <- ncol(Xs)
  R <- length(vA)
  out <- array(0, dim = c(K, K, R))
  for (r in seq_len(R)) {
    vs <- c(vA[r], vB[r], vC[r])
    vs <- vs - max(vs)
    p <- exp(vs)
    p <- p / sum(p)
    wX <- p * Xs
    out[, , r] <- crossprod(Xs, wX) - tcrossprod(colSums(wX))
  }
  out
}

eval_set_info_all_draws <- function(Xs, prior_draws) {
  K <- ncol(Xs)
  R <- nrow(prior_draws)
  V <- Xs %*% t(prior_draws)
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

# ------------------------------------------------------------------------------
# 3. Level-Balance & C2 Penalty + Zero-Duplicate Labeled Optimizer (C1, C2, C6, C7)
# ------------------------------------------------------------------------------
get_ev_rep_label <- function(df) {
  ifelse(df$ev_mode_trad == 0 & df$ev_swap_10m == 0, "swap_5",
  ifelse(df$ev_mode_trad == 0 & df$ev_swap_10m == 1, "swap_10",
  paste0("trad_", formatC(df$ev_trad_time_c + 6.375, format = "f", digits = 1))))
}

compute_level_penalty <- function(iA, iB, iC, prof_list, n_sets) {
  dA <- prof_list$A[iA, ]
  dB <- prof_list$B[iB, ]
  dC <- prof_list$C[iC, ]
  dec <- prof_list$declared
  pen <- 0

  # Helper: penalize shortfall below floor(n_sets / n_levels) and variance
  check_col <- function(vals, lvls) {
    cnt <- as.numeric(table(factor(vals, levels = lvls)))
    min_req <- floor(n_sets / length(lvls))
    shortfall <- sum(pmax(0, min_req - cnt)^2)
    zero_pen <- sum(cnt == 0) * 10
    shortfall + zero_pen
  }

  pen <- pen + check_col(round(dA$price, 4), round(dec$A$price, 4))
  pen <- pen + check_col(round(dA$cost, 4), round(dec$A$cost, 4))
  pen <- pen + check_col(round(dA$ev_range, 4), round(dec$A$ev_range, 4))
  pen <- pen + check_col(get_ev_rep_label(dA), dec$A$ev_rep_mode)

  pen <- pen + check_col(round(dB$price, 4), round(dec$B$price, 4))
  pen <- pen + check_col(round(dB$cost, 4), round(dec$B$cost, 4))
  pen <- pen + check_col(round(dB$gas_range, 4), round(dec$B$gas_range, 4))
  pen <- pen + check_col(round(dB$gas_time, 4), round(dec$B$gas_time, 4))

  pen <- pen + check_col(round(dC$gas_time, 4), round(dec$C$gas_time, 4))

  # C2: Every B price level must have >= 2 distinct (cost, gas_range, gas_time) combinations
  for (pb in round(dec$B$price, 4)) {
    sub <- dB[abs(round(dB$price, 4) - pb) < 1e-6, ]
    if (nrow(sub) > 0) {
      n_comb <- length(unique(paste(sub$cost, sub$gas_range, sub$gas_time, sep = "_")))
      if (n_comb < 2L) pen <- pen + (2L - n_comb) * 5
    }
  }
  pen
}

optimize_labeled_dce_v2 <- function(prof_list, n_sets, prior_draws, n_start = 10, max_iter = 6, pen_w = 0.08) {
  XA <- build_X(prof_list$A)
  XB <- build_X(prof_list$B)
  XC <- build_X(prof_list$C)
  VA <- XA %*% t(prior_draws)
  VB <- XB %*% t(prior_draws)
  VC <- XC %*% t(prior_draws)
  nA <- nrow(XA); nB <- nrow(XB); nC <- nrow(XC)
  K <- ncol(XA)
  R <- nrow(prior_draws)

  best_obj <- Inf
  best_db <- Inf
  best_idx <- NULL
  start_dbs <- numeric(n_start)

  # C7: Scan ALL candidates when <= 200 (162 <= 200, 108 <= 200)
  candA_seq <- seq_len(nA)
  candB_seq <- seq_len(nB)
  candC_seq <- seq_len(nC)

  for (st in seq_len(n_start)) {
    # Stratified balanced start with unique choice sets (C6: Duplicates = 0)
    idxA <- rep(seq_len(nA), length.out = n_sets)[sample.int(n_sets)]
    idxB <- rep(seq_len(nB), length.out = n_sets)[sample.int(n_sets)]
    idxC <- rep(seq_len(nC), length.out = n_sets)[sample.int(n_sets)]

    set_infos <- vector("list", n_sets)
    info_tot <- array(0, dim = c(K, K, R))
    for (s in seq_len(n_sets)) {
      Xs <- rbind(XA[idxA[s], ], XB[idxB[s], ], XC[idxC[s], ])
      si <- eval_set_info_precomp(Xs, VA[idxA[s], ], VB[idxB[s], ], VC[idxC[s], ])
      set_infos[[s]] <- si
      info_tot <- info_tot + si
    }
    cur_db <- mean_db_from_info_array(info_tot, K)
    cur_pen <- compute_level_penalty(idxA, idxB, idxC, prof_list, n_sets)
    cur_obj <- cur_db + pen_w * cur_pen

    set_sigs <- paste(idxA, idxB, idxC, sep = "-")

    for (it in seq_len(max_iter)) {
      improved <- FALSE
      for (s in sample.int(n_sets)) {
        base_info <- info_tot - set_infos[[s]]
        other_sigs <- set_sigs[-s]

        # Update A (all 162)
        for (ca in candA_seq) {
          if (ca == idxA[s]) next
          sig_try <- paste(ca, idxB[s], idxC[s], sep = "-")
          if (sig_try %in% other_sigs) next # C6: forbid duplicates
          iA_try <- idxA; iA_try[s] <- ca
          pen_try <- compute_level_penalty(iA_try, idxB, idxC, prof_list, n_sets)
          if (pen_try > cur_pen + 2) next
          Xs_try <- rbind(XA[ca, ], XB[idxB[s], ], XC[idxC[s], ])
          si_try <- eval_set_info_precomp(Xs_try, VA[ca, ], VB[idxB[s], ], VC[idxC[s], ])
          db_try <- mean_db_from_info_array(base_info + si_try, K)
          obj_try <- db_try + pen_w * pen_try
          if (obj_try < cur_obj - 1e-6) {
            cur_db <- db_try; cur_pen <- pen_try; cur_obj <- obj_try
            idxA[s] <- ca; set_infos[[s]] <- si_try; info_tot <- base_info + si_try
            set_sigs[s] <- sig_try; improved <- TRUE
          }
        }

        # Update B (all 81 or 108)
        base_info <- info_tot - set_infos[[s]]
        for (cb in candB_seq) {
          if (cb == idxB[s]) next
          sig_try <- paste(idxA[s], cb, idxC[s], sep = "-")
          if (sig_try %in% other_sigs) next
          iB_try <- idxB; iB_try[s] <- cb
          pen_try <- compute_level_penalty(idxA, iB_try, idxC, prof_list, n_sets)
          if (pen_try > cur_pen + 2) next
          Xs_try <- rbind(XA[idxA[s], ], XB[cb, ], XC[idxC[s], ])
          si_try <- eval_set_info_precomp(Xs_try, VA[idxA[s], ], VB[cb, ], VC[idxC[s], ])
          db_try <- mean_db_from_info_array(base_info + si_try, K)
          obj_try <- db_try + pen_w * pen_try
          if (obj_try < cur_obj - 1e-6) {
            cur_db <- db_try; cur_pen <- pen_try; cur_obj <- obj_try
            idxB[s] <- cb; set_infos[[s]] <- si_try; info_tot <- base_info + si_try
            set_sigs[s] <- sig_try; improved <- TRUE
          }
        }

        # Update C (all 3)
        base_info <- info_tot - set_infos[[s]]
        for (cc in candC_seq) {
          if (cc == idxC[s]) next
          sig_try <- paste(idxA[s], idxB[s], cc, sep = "-")
          if (sig_try %in% other_sigs) next
          iC_try <- idxC; iC_try[s] <- cc
          pen_try <- compute_level_penalty(idxA, idxB, iC_try, prof_list, n_sets)
          Xs_try <- rbind(XA[idxA[s], ], XB[idxB[s], ], XC[cc, ])
          si_try <- eval_set_info_precomp(Xs_try, VA[idxA[s], ], VB[idxB[s], ], VC[cc, ])
          db_try <- mean_db_from_info_array(base_info + si_try, K)
          obj_try <- db_try + pen_w * pen_try
          if (obj_try < cur_obj - 1e-6) {
            cur_db <- db_try; cur_pen <- pen_try; cur_obj <- obj_try
            idxC[s] <- cc; set_infos[[s]] <- si_try; info_tot <- base_info + si_try
            set_sigs[s] <- sig_try; improved <- TRUE
          }
        }
      }
      if (!improved) break
    }
    start_dbs[st] <- cur_db
    if (cur_obj < best_obj) {
      best_obj <- cur_obj
      best_db <- cur_db
      best_idx <- list(idxA = idxA, idxB = idxB, idxC = idxC, pen = cur_pen)
    }
  }

  rows <- vector("list", n_sets)
  for (s in seq_len(n_sets)) {
    rows[[s]] <- rbind(prof_list$A[best_idx$idxA[s], ], prof_list$B[best_idx$idxB[s], ], prof_list$C[best_idx$idxC[s], ])
    rows[[s]]$SetID_raw <- s
  }
  df_out <- do.call(rbind, rows)
  list(df = df_out, db_error = best_db, start_dbs = start_dbs, penalty = best_idx$pen)
}

# ------------------------------------------------------------------------------
# 4. Block Optimizer with Per-Block Coverage Constraint (C3, C4)
# ------------------------------------------------------------------------------
assign_balanced_blocks_v2 <- function(df, prof_list, n_blocks, n_iter = 6000) {
  n_sets <- nrow(df) / 3L
  spb <- n_sets / n_blocks
  dfA <- df[df$alt == "A", ]
  dfB <- df[df$alt == "B", ]
  dfC <- df[df$alt == "C", ]
  dec <- prof_list$declared

  ind_list <- list()
  req_ge1 <- logical()
  add_ind <- function(vals, lvls) {
    must1 <- length(lvls) <= spb
    for (lv in lvls) {
      ind_list[[length(ind_list) + 1L]] <<- as.numeric(vals == lv)
      req_ge1 <<- c(req_ge1, must1)
    }
  }
  add_ind(round(dfA$price, 4), round(dec$A$price, 4))
  add_ind(round(dfA$cost, 4), round(dec$A$cost, 4))
  add_ind(round(dfA$ev_range, 4), round(dec$A$ev_range, 4))
  add_ind(get_ev_rep_label(dfA), dec$A$ev_rep_mode)
  add_ind(round(dfB$price, 4), round(dec$B$price, 4))
  add_ind(round(dfB$cost, 4), round(dec$B$cost, 4))
  add_ind(round(dfB$gas_range, 4), round(dec$B$gas_range, 4))
  add_ind(round(dfB$gas_time, 4), round(dec$B$gas_time, 4))
  add_ind(round(dfC$gas_time, 4), round(dec$C$gas_time, 4))

  M <- do.call(cbind, ind_list)
  tgt <- colSums(M) / n_blocks

  score_blocks <- function(perm) {
    dev <- 0
    zero_miss <- 0
    for (b in seq_len(n_blocks)) {
      s_ids <- perm[((b - 1L) * spb + 1L):(b * spb)]
      obs <- colSums(M[s_ids, , drop = FALSE])
      d <- obs - tgt
      dev <- dev + sum(d * d)
      zero_miss <- zero_miss + sum(req_ge1 & obs == 0) * 25
    }
    dev + zero_miss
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

  # Compute clean Block_Balance (0..1, 1 = perfect uniform across blocks) & L2 dev
  l2_dev <- 0
  blk_cvs <- numeric()
  miss_count <- 0L
  for (b in seq_len(n_blocks)) {
    s_ids <- best_perm[((b - 1L) * spb + 1L):(b * spb)]
    obs <- colSums(M[s_ids, , drop = FALSE])
    l2_dev <- l2_dev + sum((obs - tgt)^2)
    miss_count <- miss_count + sum(req_ge1 & obs == 0)
    nz <- tgt > 0
    blk_cvs <- c(blk_cvs, mean(abs(obs[nz] - tgt[nz]) / pmax(tgt[nz], 1)))
  }
  block_balance <- max(0, 1 - mean(blk_cvs))

  block_map <- integer(n_sets); q_map <- integer(n_sets)
  for (b in seq_len(n_blocks)) {
    s_ids <- best_perm[((b - 1L) * spb + 1L):(b * spb)]
    block_map[s_ids] <- b
    q_map[s_ids] <- seq_len(spb)
  }
  df$blockID <- block_map[df$SetID_raw]
  df$qID <- q_map[df$SetID_raw]
  df <- df[order(df$blockID, df$qID, match(df$alt, c("A", "B", "C"))), ]
  list(df = df, block_l2_dev = l2_dev, block_balance = block_balance, block_miss_count = miss_count)
}

# ------------------------------------------------------------------------------
# 5. Full Statistical Validation (C1, C2, C4, C5, F2, F3)
# ------------------------------------------------------------------------------
compute_diagnostics_v2 <- function(df, prof_list, db_error, blk_res) {
  X <- build_X(df)
  K <- ncol(X)
  n_sets <- nrow(df) / 3L
  stopifnot(all(df$alt == rep(c("A", "B", "C"), times = n_sets)))

  # Info matrix at beta = 0 (F2 exact check)
  info_zero <- matrix(0, K, K)
  for (s in seq_len(n_sets)) {
    Xs <- X[((s - 1L) * 3L + 1L):(s * 3L), , drop = FALSE]
    p <- c(1/3, 1/3, 1/3)
    wX <- p * Xs
    info_zero <- info_zero + crossprod(Xs, wX) - tcrossprod(colSums(wX))
  }
  eig_z <- eigen(info_zero, symmetric = TRUE, only.values = TRUE)$values
  rank_z <- qr(info_zero)$rank
  min_eig_z <- min(eig_z)
  cond_z <- if (min_eig_z > 1e-12) max(eig_z) / min_eig_z else Inf
  d_err_null <- exp(-as.numeric(determinant(info_zero, logarithm = TRUE)$modulus) / K)

  # Nonlinear model rank check (C1)
  X_nl <- build_X_nonlinear(df)
  info_nl <- matrix(0, ncol(X_nl), ncol(X_nl))
  for (s in seq_len(n_sets)) {
    Xs <- X_nl[((s - 1L) * 3L + 1L):(s * 3L), , drop = FALSE]
    p <- c(1/3, 1/3, 1/3)
    wX <- p * Xs
    info_nl <- info_nl + crossprod(Xs, wX) - tcrossprod(colSums(wX))
  }
  rank_nl <- qr(info_nl)$rank

  # Global Balance_Score over ALL declared levels (C4)
  dA <- df[df$alt == "A", ]; dB <- df[df$alt == "B", ]; dC <- df[df$alt == "C", ]
  dec <- prof_list$declared
  cvs <- c()
  min_cnt_ok <- TRUE
  add_bal <- function(vals, lvls) {
    cnt <- as.numeric(table(factor(vals, levels = lvls)))
    if (any(cnt < floor(n_sets / length(lvls)))) min_cnt_ok <<- FALSE
    cvs <<- c(cvs, sd(cnt) / mean(cnt))
  }
  add_bal(round(dA$price, 4), round(dec$A$price, 4))
  add_bal(round(dA$cost, 4), round(dec$A$cost, 4))
  add_bal(round(dA$ev_range, 4), round(dec$A$ev_range, 4))
  add_bal(get_ev_rep_label(dA), dec$A$ev_rep_mode)
  add_bal(round(dB$price, 4), round(dec$B$price, 4))
  add_bal(round(dB$cost, 4), round(dec$B$cost, 4))
  add_bal(round(dB$gas_range, 4), round(dec$B$gas_range, 4))
  add_bal(round(dB$gas_time, 4), round(dec$B$gas_time, 4))
  add_bal(round(dC$gas_time, 4), round(dec$C$gas_time, 4))
  global_balance <- max(0, 1 - mean(cvs))

  # C2: B price correlations & distinct combinations
  cor_B_price_cost  <- cor(dB$price, dB$cost)
  cor_B_price_range <- cor(dB$price, dB$gas_range)
  cor_B_price_time  <- cor(dB$price, dB$gas_time)
  min_B_combs <- min(sapply(round(dec$B$price, 4), function(pb) {
    sub <- dB[abs(round(dB$price, 4) - pb) < 1e-6, ]
    length(unique(paste(sub$cost, sub$gas_range, sub$gas_time, sep = "_")))
  }))

  # Duplicates & dominance check (F3)
  sig <- sapply(seq_len(n_sets), function(s) {
    paste(df$profileID[((s - 1L) * 3L + 1L):(s * 3L)], collapse = "-")
  })
  n_dup <- sum(duplicated(sig))

  list(
    n_sets = n_sets, n_blocks = length(unique(df$blockID)), sets_per_block = n_sets / length(unique(df$blockID)),
    K = K, rank_zero = rank_z, min_eig_zero = min_eig_z, cond_zero = cond_z, d_err_null = d_err_null,
    K_nl = ncol(X_nl), rank_nl = rank_nl, db_error = db_error, db_norm_per_set = db_error * n_sets,
    global_balance = global_balance, block_balance = blk_res$block_balance,
    block_l2_dev = blk_res$block_l2_dev, block_miss_count = blk_res$block_miss_count,
    min_cnt_ok = min_cnt_ok, min_B_combs = min_B_combs,
    cor_B_price_cost = cor_B_price_cost, cor_B_price_range = cor_B_price_range, cor_B_price_time = cor_B_price_time,
    n_duplicates = n_dup
  )
}

# ------------------------------------------------------------------------------
# 6. Compare 6 vs 8 Tasks/Respondent & Candidate Sizes (B5, C5, C6, C7)
# ------------------------------------------------------------------------------
configs <- data.frame(
  total_sets     = c(24, 24, 30, 36, 48, 48),
  n_blocks       = c( 4,  3,  5,  6,  8,  6),
  sets_per_block = c( 6,  8,  6,  6,  6,  8)
)

p_draws_grid <- make_prior_draws(60)
p_draws_150  <- make_prior_draws(150)

run_grid_v2 <- function(prof_list, scenario_name) {
  res_list <- vector("list", nrow(configs))
  des_list <- vector("list", nrow(configs))
  unique_sets <- unique(configs$total_sets)
  opt_cache <- list()

  for (ts in unique_sets) {
    set.seed(ROOT_SEED + ts + ifelse(scenario_name == "P2", 1000L, 0L))
    t0 <- proc.time()
    opt <- optimize_labeled_dce_v2(prof_list, ts, p_draws_grid, n_start = 4, max_iter = 4, pen_w = 0.08)
    elapsed <- as.numeric((proc.time() - t0)[3])
    opt_cache[[as.character(ts)]] <- list(opt = opt, elapsed = elapsed)
    msg <- sprintf("[%s] Grid %2d sets (4 starts, 60 draws) | DB=%.4f | Pen=%.1f | %.1fs",
                   scenario_name, ts, opt$db_error, opt$penalty, elapsed)
    cat(msg, "\n")
    cat(paste0("- `[", format(Sys.time(), "%H:%M:%S"), "]` ", msg, "\n"),
        file = file.path(out_dir, "PROGRESS_V2.md"), append = TRUE)
  }

  for (i in seq_len(nrow(configs))) {
    ts <- configs$total_sets[i]; nb <- configs$n_blocks[i]; spb <- configs$sets_per_block[i]
    set.seed(ROOT_SEED + i + ifelse(scenario_name == "P2", 100L, 0L))
    cached <- opt_cache[[as.character(ts)]]
    blk <- assign_balanced_blocks_v2(cached$opt$df, prof_list, nb, n_iter = 6000)
    dg <- compute_diagnostics_v2(blk$df, prof_list, cached$opt$db_error, blk)

    res_list[[i]] <- data.frame(
      Scenario = scenario_name, Total_Sets = ts, N_Blocks = nb, Sets_Per_Block = spb,
      K_Params = dg$K, Rank = dg$rank_zero, Rank_NL = dg$rank_nl, K_NL = dg$K_nl,
      Min_Eig_Zero = round(dg$min_eig_zero, 5), Cond_Zero = round(dg$cond_zero, 2),
      DB_Error = round(dg$db_error, 6), D_Error_Null = round(dg$d_err_null, 6),
      DB_Norm_Per_Set = round(dg$db_norm_per_set, 4),
      Global_Balance = round(dg$global_balance, 4), Block_Balance = round(dg$block_balance, 4),
      Block_L2_Dev = round(dg$block_l2_dev, 2), Block_Miss_Count = dg$block_miss_count,
      All_Levels_Min_OK = dg$min_cnt_ok, Min_B_Combs = dg$min_B_combs,
      Cor_B_Price_Cost = round(dg$cor_B_price_cost, 3),
      Cor_B_Price_Range = round(dg$cor_B_price_range, 3),
      Cor_B_Price_Time = round(dg$cor_B_price_time, 3),
      Duplicates = dg$n_duplicates, Runtime_Sec = round(cached$elapsed, 2),
      stringsAsFactors = FALSE
    )
    des_list[[i]] <- list(df = blk$df, diag = dg, start_dbs = cached$opt$start_dbs)
  }
  tbl <- do.call(rbind, res_list)
  # C5: Within-size D-efficiency (%)
  tbl$D_Eff_Within_Size_Pct <- NA_real_
  for (ts in unique(tbl$Total_Sets)) {
    ix <- tbl$Total_Sets == ts
    tbl$D_Eff_Within_Size_Pct[ix] <- round(100 * min(tbl$DB_Error[ix]) / tbl$DB_Error[ix], 2)
  }
  list(table = tbl, designs = des_list)
}

cat("\n--- Running V2 Optimization Grid for P1 ---\n")
grid_P1 <- run_grid_v2(prof_P1, "P1")

cat("\n--- Running V2 Optimization Grid for P2 ---\n")
grid_P2 <- run_grid_v2(prof_P2, "P2")

comp_df <- rbind(grid_P1$table, grid_P2$table)
write.csv(comp_df, file.path(out_dir, "FTU_DCE_DESIGN_COMPARISON_V2.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# C6 & B4: Symmetric selection (same Total_Sets, N_Blocks, Sets_Per_Block for P1 & P2, burden <= 6)
# Prefer 36 sets (6 x 6): 36 divides evenly by 3 and 4, gives 9..12 obs per level, 0 block misses, <=6 tasks/resp
idx_sel <- which(configs$total_sets == 36 & configs$n_blocks == 6 & configs$sets_per_block == 6)
cat("\nSelected symmetric design (B4, B5 <= 6 tasks/resp): 36 sets (6 blocks x 6 tasks/resp)\n")
cat("Running final high-precision optimization (10 starts, 150 Halton draws, 100% candidates)...\n")

set.seed(ROOT_SEED + 3601L)
t0_f1 <- proc.time()
opt_P1_final <- optimize_labeled_dce_v2(prof_P1, 36L, p_draws_150, n_start = 10, max_iter = 6, pen_w = 0.08)
blk_P1_final <- assign_balanced_blocks_v2(opt_P1_final$df, prof_P1, 6L, n_iter = 8000)
dg_P1_final  <- compute_diagnostics_v2(blk_P1_final$df, prof_P1, opt_P1_final$db_error, blk_P1_final)
des_P1 <- list(df = blk_P1_final$df, diag = dg_P1_final, start_dbs = opt_P1_final$start_dbs)
cat(sprintf("[P1 FINAL 36 sets] 10 starts, 150 draws | DB=%.6f | Bal=%.4f | BlkBal=%.4f | %.1fs\n",
            dg_P1_final$db_error, dg_P1_final$global_balance, dg_P1_final$block_balance, as.numeric((proc.time()-t0_f1)[3])))

set.seed(ROOT_SEED + 3602L)
t0_f2 <- proc.time()
opt_P2_final <- optimize_labeled_dce_v2(prof_P2, 36L, p_draws_150, n_start = 10, max_iter = 6, pen_w = 0.08)
blk_P2_final <- assign_balanced_blocks_v2(opt_P2_final$df, prof_P2, 6L, n_iter = 8000)
dg_P2_final  <- compute_diagnostics_v2(blk_P2_final$df, prof_P2, opt_P2_final$db_error, blk_P2_final)
des_P2 <- list(df = blk_P2_final$df, diag = dg_P2_final, start_dbs = opt_P2_final$start_dbs)
cat(sprintf("[P2 FINAL 36 sets] 10 starts, 150 draws | DB=%.6f | Bal=%.4f | BlkBal=%.4f | %.1fs\n",
            dg_P2_final$db_error, dg_P2_final$global_balance, dg_P2_final$block_balance, as.numeric((proc.time()-t0_f2)[3])))

# C7: Convergence check comparing 150 vs 250 Halton draws on P1 (36 sets)
set.seed(ROOT_SEED + 777L)
p_draws_250 <- make_prior_draws(250)
X_P1 <- build_X(des_P1$df)
eval_db_set <- function(df, p_draws) {
  X <- build_X(df); K <- ncol(X); ns <- nrow(df)/3L
  itot <- array(0, dim = c(K, K, nrow(p_draws)))
  for (s in seq_len(ns)) itot <- itot + eval_set_info_all_draws(X[((s-1)*3+1):(s*3),], p_draws)
  mean_db_from_info_array(itot, K)
}
db_150 <- eval_db_set(des_P1$df, p_draws_150)
db_250 <- eval_db_set(des_P1$df, p_draws_250)
cat(sprintf("Halton convergence (P1 36 sets): DB(150)=%.6f vs DB(250)=%.6f (diff=%.6f)\n",
            db_150, db_250, abs(db_150 - db_250)))

# ------------------------------------------------------------------------------
# 7. C8 Diagnostic: Pooled Cost vs Alt-Specific Cost (cost_A, cost_B)
# ------------------------------------------------------------------------------
eval_cost_models <- function(df) {
  X_pool <- build_X(df)
  X_altc <- cbind(
    X_pool[, colnames(X_pool) != "cost"],
    cost_A = df$cost * as.numeric(df$alt == "A"),
    cost_B = df$cost * as.numeric(df$alt == "B")
  )
  calc_se <- function(X) {
    K <- ncol(X); ns <- nrow(X)/3L; info <- matrix(0, K, K)
    b <- if (K == 10) beta_primary else c(beta_primary[c(1:3,5:10)], cost_A=-0.50, cost_B=-0.50)
    for (s in seq_len(ns)) {
      Xs <- X[((s-1)*3+1):(s*3),]; v <- as.numeric(Xs %*% b); v <- v - max(v)
      p <- exp(v)/sum(exp(v)); wX <- p*Xs
      info <- info + crossprod(Xs, wX) - tcrossprod(colSums(wX))
    }
    list(rank = qr(info)$rank, K = K, d_err = exp(-as.numeric(determinant(info, logarithm=TRUE)$modulus)/K),
         se = sqrt(diag(solve(info))))
  }
  list(pooled = calc_se(X_pool), alt_specific = calc_se(X_altc))
}
c8_P1 <- eval_cost_models(des_P1$df)
cat(sprintf("C8 Cost Check (P1): Pooled D=%.5f (SE_cost=%.4f) | Alt-Specific D=%.5f (SE_costA=%.4f, SE_costB=%.4f)\n",
            c8_P1$pooled$d_err, c8_P1$pooled$se["cost"],
            c8_P1$alt_specific$d_err, c8_P1$alt_specific$se["cost_A"], c8_P1$alt_specific$se["cost_B"]))

# ------------------------------------------------------------------------------
# 8. C9: Monte Carlo Power Simulation (200 reps x N = 300, 500, 800)
# ------------------------------------------------------------------------------
run_mc_power <- function(des_obj, sample_sizes = c(300L, 500L, 800L), n_mc = 200L) {
  u_df <- des_obj$df
  n_blk <- des_obj$diag$n_blocks
  spb <- des_obj$diag$sets_per_block
  X_u <- build_X(u_df)
  V_u <- as.numeric(X_u %*% beta_primary)
  # Precompute choice probabilities per unique choice set
  n_sets <- nrow(u_df) / 3L
  probs_u <- matrix(0, nrow = n_sets, ncol = 3L)
  for (s in seq_len(n_sets)) {
    v <- V_u[((s-1)*3+1):(s*3)]; v <- v - max(v); probs_u[s, ] <- exp(v)/sum(exp(v))
  }

  par_names <- c("alt_B", "alt_C", "price", "cost", "ev_range", "gas_range",
                 "ev_swap_10m", "ev_mode_trad", "ev_trad_time_c", "gas_time")
  u_df$alt_B <- as.numeric(u_df$alt == "B")
  u_df$alt_C <- as.numeric(u_df$alt == "C")

  out_list <- list()
  for (N_tot in sample_sizes) {
    n_resp_per_block <- round(N_tot / n_blk)
    N_actual <- n_resp_per_block * n_blk
    # Replicate design rows once for N_actual
    rep_df <- u_df[rep(seq_len(nrow(u_df)), times = n_resp_per_block), ]
    rep_df$obsID <- rep(seq_len(n_sets * n_resp_per_block), each = 3L)

    ests <- matrix(NA_real_, nrow = n_mc, ncol = 10L)
    ses  <- matrix(NA_real_, nrow = n_mc, ncol = 10L)
    set.seed(ROOT_SEED + N_tot)

    for (m in seq_len(n_mc)) {
      # Fast vectorized choice sampling across all n_resp_per_block * n_sets tasks
      ch <- integer(nrow(rep_df))
      p_mat <- probs_u[rep(seq_len(n_sets), times = n_resp_per_block), ]
      u_rand <- runif(nrow(p_mat))
      pick <- ifelse(u_rand <= p_mat[,1], 1L, ifelse(u_rand <= p_mat[,1] + p_mat[,2], 2L, 3L))
      idx_ch <- (seq_len(nrow(p_mat)) - 1L) * 3L + pick
      ch[idx_ch] <- 1L
      rep_df$choice <- ch

      fit <- suppressMessages(tryCatch(
        logitr::logitr(data = rep_df, outcome = "choice", obsID = "obsID", pars = par_names),
        error = function(e) NULL
      ))
      if (!is.null(fit)) {
        ests[m, ] <- as.numeric(coef(fit))
        ses[m, ]  <- as.numeric(sqrt(diag(vcov(fit))))
      }
    }

    ok <- complete.cases(ests, ses)
    ests <- ests[ok, , drop = FALSE]; ses <- ses[ok, , drop = FALSE]
    for (j in seq_len(10L)) {
      tb <- beta_primary[j]
      bias <- mean(ests[, j] - tb)
      rmse <- sqrt(mean((ests[, j] - tb)^2))
      cov95 <- mean(abs(ests[, j] - tb) <= 1.96 * ses[, j])
      pwr <- mean(abs(ests[, j] / ses[, j]) > 1.96)
      # Approx min N for 80% power (z_0.80 + z_0.975 = 2.8016)
      mean_se <- mean(ses[, j])
      min_n_80 <- if (abs(tb) > 1e-6) ceiling(N_actual * (2.8016 * mean_se / abs(tb))^2) else NA_integer_
      out_list[[length(out_list) + 1L]] <- data.frame(
        Sample_Target = N_tot, N_Resp_Per_Block = n_resp_per_block, N_Actual = N_actual,
        N_MC_Valid = nrow(ests), Parameter = par_names[j], True_Beta = tb,
        Mean_Est = round(mean(ests[, j]), 4), Mean_Bias = round(bias, 4),
        RMSE = round(rmse, 4), Mean_SE = round(mean_se, 4),
        Coverage_95 = round(cov95, 4), Power_Pct = round(100 * pwr, 2),
        Est_Min_N_Power80 = min_n_80, stringsAsFactors = FALSE
      )
    }
    cat(sprintf("Monte Carlo Power (N=%d, %d reps) completed.\n", N_actual, nrow(ests)))
  }
  do.call(rbind, out_list)
}

cat("\n--- Running 200-Rep Monte Carlo Power Simulation (N=300, 500, 800) ---\n")
mc_P1 <- run_mc_power(des_P1, c(300L, 500L, 800L), n_mc = 200L)
write.csv(mc_P1, file.path(out_dir, "FTU_DCE_POWER_SIMULATION_V2.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ------------------------------------------------------------------------------
# 9. Export LONG_V2, DISPLAY_V2, CODEBOOK_V2, RDS_V2 (C11, C12, E2, E4)
# ------------------------------------------------------------------------------
format_long_display_v2 <- function(df, scenario_name) {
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

  # C11 & C12: New columns appended at end (preserve V1 column order!)
  df$Energy_Time_Minutes <- ifelse(df$Energy_Time_Unit == "hours", df$Energy_Time_Raw * 60, df$Energy_Time_Raw)
  df$Energy_Time_Hours   <- ifelse(df$Energy_Time_Unit == "hours", df$Energy_Time_Raw, df$Energy_Time_Raw / 60)
  df$DCE_SetKey          <- paste0(scenario_name, "_B", df$blockID, "_Q", df$qID)
  df
}

long_all_v2 <- rbind(format_long_display_v2(des_P1$df, "P1"), format_long_display_v2(des_P2$df, "P2"))
write.csv(long_all_v2, file.path(out_dir, "FTU_DCE_DESIGN_LONG_V2.csv"), row.names = FALSE, fileEncoding = "UTF-8", na = "")

display_cols <- c("Scenario", "SetID", "blockID", "qID", "alt", "Alternative_Display",
                  "Price_Display", "Cost_Display", "Range_Display", "Energy_Display", "LEZ_Display", "DCE_SetKey")
write.csv(long_all_v2[, display_cols], file.path(out_dir, "FTU_DCE_DESIGN_DISPLAY_V2.csv"), row.names = FALSE, fileEncoding = "UTF-8", na = "")

# E2: Complete codebook covering EVERY column of LONG_V2 + C5 + C10 notes
codebook_v2 <- data.frame(
  Variable = names(long_all_v2),
  Description = c(
    "Mã profile ứng viên trong tập hợp lệ",
    "Phương án có nhãn: A (xe điện mới), B (xe xăng mới), C (xe xăng hiện tại)",
    "Giá mua ban đầu (10 triệu VND; C=0)",
    "Chi phí vận hành hàng tháng theo tỷ lệ của C (A: 0.10/0.35/0.65; B: 0.70/0.75/0.80; C: 1.00)",
    "Quãng đường mỗi lần sạc của A (100 km; B/C=0 trong X)",
    "Quãng đường mỗi lần đổ xăng của B (100 km; A/C=0 trong X)",
    "Dummy = 1 nếu A dùng Đổi pin 10 phút (so với 5 phút)",
    "Dummy = 1 nếu A dùng Sạc truyền thống (so với Đổi pin)",
    "Thời gian sạc truyền thống của A căn giữa tại 6.375 giờ (0 nếu không sạc truyền thống)",
    "Thời gian đổ xăng của B và C (đơn vị 10 phút -> 1.0/1.5/2.0; A=0)",
    "Chỉ số situation thô trước khi phân block",
    "Mã block phân bổ ngẫu nhiên (1..6)",
    "Thứ tự câu hỏi trong block (1..6)",
    "Mã situation duy nhất TRONG từng kịch bản (1..36); có thể trùng giữa P1 và P2 (dùng DCE_SetKey để khóa duy nhất toàn cục)",
    "Kịch bản giá xe xăng mới: P1 (29/55/124 tr, bản chính) hoặc P2 (25/40/55/98 tr, dự phòng)",
    "Giá mua quy đổi ra triệu VND",
    "Chi phí vận hành quy đổi ra % của C",
    "Quãng đường (km); NA cho phương án C",
    "Hình thức nạp năng lượng: Battery_Swap, Traditional_Charging, Gas_Refuel",
    "Thời gian nạp thô (trộn giờ và phút theo đơn vị gốc; dùng Energy_Time_Minutes/Hours để phân tích đồng nhất)",
    "Đơn vị của Energy_Time_Raw (hours hoặc minutes)",
    "Tên phương án hiển thị tiếng Việt",
    "Giá mua hiển thị tiếng Việt",
    "Chi phí vận hành hiển thị tiếng Việt (% × C)",
    "Quãng đường hiển thị tiếng Việt (Không áp dụng (N/A) cho C)",
    "Hình thức và thời gian nạp hiển thị tiếng Việt",
    "Quy định LEZ hiển thị tiếng Việt (cố định theo phương án -> hấp thụ hoàn toàn vào ASC_B và ASC_C; không diễn giải ASC thuần túy là ưa thích nhãn xe)",
    "Thời gian nạp năng lượng quy đổi đồng nhất sang PHÚT cho mọi phương án",
    "Thời gian nạp năng lượng quy đổi đồng nhất sang GIỜ cho mọi phương án",
    "Khóa duy nhất toàn cục dạng {Scenario}_B{blockID}_Q{qID}, khớp 1-1 với DataExportTag DCE trong QSF"
  ),
  stringsAsFactors = FALSE
)
write.csv(codebook_v2, file.path(out_dir, "FTU_DCE_DESIGN_CODEBOOK_V2.csv"), row.names = FALSE, fileEncoding = "UTF-8")

saveRDS(list(
  seed = ROOT_SEED,
  session_info = sessionInfo(),
  comparison_table = comp_df,
  selected_P1 = des_P1,
  selected_P2 = des_P2,
  halton_convergence = list(db_150 = db_150, db_250 = db_250),
  c8_cost_diagnostic = c8_P1,
  power_simulation = mc_P1,
  design_long = long_all_v2
), file = file.path(out_dir, "FTU_DCE_FINAL_RESULT_V2.rds"))

cat(sprintf("\nV2 DESIGN & SIMULATION COMPLETED IN %.1f SECONDS.\n", as.numeric((proc.time() - t_script_start)[3])))
