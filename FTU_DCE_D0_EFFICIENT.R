# ============================================================
# FTU - DCE D-EFFICIENT DESIGN
# 3 alternatives: A (new electric), B (new gasoline), C (keep current gasoline)
# 24 choice sets / 3 blocks x 8 sets
#
# Method: Bayesian D-efficient Modified Fedorov algorithm
# Package: idefix
#
# IMPORTANT:
# 1) The levels below are transcribed from the latest DCE image.
# 2) GAS_PRICE_LEVELS_M currently uses the FIRST option in the image:
#       29 / 55 / 124 million VND
#    If you choose the alternative set, replace it with:
#       c(25, 40, 55, 98)
# 3) Monthly cost ratios are copied literally from the image:
#       A = 80/90/100% of C
#       B = 10/35/50/65% of C
#    These appear counterintuitive; verify before finalizing the design.
# 4) L1-L3 are treated as a FIXED policy context, not a randomized DCE
#    attribute. Therefore this design does NOT estimate an LEZ coefficient.
# 5) The prior coefficients are weakly informative assumptions for design
#    generation, not estimated results. If pilot data become available,
#    update the prior means/SDs and regenerate.
# ============================================================

options(stringsAsFactors = FALSE, OutDec = ".")

# -------------------------
# 0. Packages
# -------------------------
required_packages <- c("idefix", "MASS")

for (pkg in required_packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    install.packages(pkg, repos = "https://cloud.r-project.org")
  }
}

if (!requireNamespace("idefix", quietly = TRUE)) {
  stop("Không cài được package 'idefix'. Hãy cài thủ công bằng install.packages('idefix').")
}

# -------------------------
# 1. Reproducibility / design size
# -------------------------
set.seed(20261115)

N_SET <- 24
N_ALT <- 3
N_BLOCK <- 3
SETS_PER_BLOCK <- N_SET / N_BLOCK

if (N_SET %% N_BLOCK != 0) {
  stop("N_SET phải chia hết cho N_BLOCK.")
}

N_PRIOR_DRAWS <- 250
N_START_DESIGNS <- 10
MAX_ITER <- 100
BLOCK_SEARCH_ITER <- 5000

# -------------------------
# 2. Attribute levels - transcribed from the image
# -------------------------

# Initial purchase price (million VND)
EV_PRICE_LEVELS_M <- c(18, 27, 41)

# First price set shown in the image.
# Alternative set shown in the image: c(25, 40, 55, 98)
GAS_PRICE_LEVELS_M <- c(29, 55, 124)

# Monthly operating cost as a proportion of respondent's current cost C
EV_COST_RATIO <- c(0.80, 0.90, 1.00)
GAS_COST_RATIO <- c(0.10, 0.35, 0.50, 0.65)
CURRENT_COST_RATIO <- 1.00

# Range per full charge / full tank (km)
EV_RANGE_KM <- c(109, 149, 206)
GAS_RANGE_KM <- c(235, 245, 321)

# Alternative A: battery swap minutes or traditional slow-charge hours
EV_SWAP_MIN <- c(5, 10)
EV_SLOW_CHARGE_H <- c(3.5, 4.5, 5.5, 6.5, 7.5, 9.0)

# Alternatives B and C: time for refuelling, including reaching station,
# waiting and payment (minutes)
GAS_REFUEL_MIN <- c(10, 15, 20)

# -------------------------
# 3. Fixed LEZ text shown in every choice set
# -------------------------
LEZ_CONTEXT <- paste(
  "L1: Cấm xe máy xăng vào khu vực quanh Hồ Hoàn Kiếm",
  "các tối thứ Sáu, thứ Bảy, Chủ nhật (19h-24h).",
  "L2: Cấm xe xăng không đạt chuẩn mức 3 vào Vành đai 1",
  "trong giờ cao điểm (6h-9h và 15h-19h30).",
  "L3: Cấm toàn bộ xe xăng vào Vành đai 1 trong giờ cao điểm",
  "(6h-9h và 16h-19h30)."
)

LEZ_ACCESS <- c(
  A = "Được phép lưu thông",
  B = "Được phép nếu đáp ứng điều kiện khí thải",
  C = "Có thể bị hạn chế nếu không đáp ứng điều kiện khí thải"
)

# -------------------------
# 4. Basic validation / warnings
# -------------------------
stopifnot(
  length(EV_PRICE_LEVELS_M) >= 2,
  length(GAS_PRICE_LEVELS_M) >= 2,
  length(EV_COST_RATIO) >= 2,
  length(GAS_COST_RATIO) >= 2,
  length(EV_RANGE_KM) >= 2,
  length(GAS_RANGE_KM) >= 2,
  length(EV_SWAP_MIN) >= 1,
  length(EV_SLOW_CHARGE_H) >= 1,
  length(GAS_REFUEL_MIN) >= 2
)

if (mean(EV_COST_RATIO) > mean(GAS_COST_RATIO)) {
  warning(
    paste0(
      "Đang dùng đúng tỷ lệ trong ảnh nhưng cần kiểm tra: ",
      "xe điện A = 80-100% C, trong khi xe xăng mới B = 10-65% C. ",
      "Nếu hai dãy bị đảo cột, hãy sửa EV_COST_RATIO và GAS_COST_RATIO ",
      "trước khi dùng thiết kế."
    )
  )
}

# Scale continuous attributes to keep coefficients numerically stable:
# price: 10 million VND
# range: 100 km
# time: hours
price_A <- EV_PRICE_LEVELS_M / 10
price_B <- GAS_PRICE_LEVELS_M / 10
price_C <- 0

ev_range_A <- EV_RANGE_KM / 100
gas_range_B <- GAS_RANGE_KM / 100

ev_time_A <- c(EV_SWAP_MIN / 60, EV_SLOW_CHARGE_H)
gas_time_BC <- GAS_REFUEL_MIN / 60

# Union of candidate levels for each continuous attribute
price_all <- sort(unique(c(price_A, price_B, price_C)))
cost_all <- sort(unique(c(EV_COST_RATIO, GAS_COST_RATIO, CURRENT_COST_RATIO)))
ev_range_all <- sort(unique(c(ev_range_A, 0)))
gas_range_all <- sort(unique(c(gas_range_B, 0)))
ev_time_all <- sort(unique(c(ev_time_A, 0)))
gas_time_all <- sort(unique(c(gas_time_BC, 0)))

# -------------------------
# 5. Candidate profiles
# -------------------------
# Attribute 1 = alternative identity:
#   A = reference level (0,0)
#   B = dummy 1
#   C = dummy 2
#
# Attributes 2-7:
#   Att2 = purchase price / 10 million VND
#   Att3 = monthly operating cost ratio C
#   Att4 = EV range / 100 km (A only)
#   Att5 = new gasoline range / 100 km (B only)
#   Att6 = EV charging/swap time in hours (A only)
#   Att7 = gasoline refuelling time in hours (B and C)
#
# The type attribute provides the two alternative-specific constants.
# This avoids adding a second, collinear set of ASCs.

candidate_all <- idefix::Profiles(
  lvls = c(
    3,
    length(price_all),
    length(cost_all),
    length(ev_range_all),
    length(gas_range_all),
    length(ev_time_all),
    length(gas_time_all)
  ),
  coding = c("D", "C", "C", "C", "C", "C", "C"),
  c.lvls = list(
    price_all,
    cost_all,
    ev_range_all,
    gas_range_all,
    ev_time_all,
    gas_time_all
  )
)

candidate_all <- as.matrix(candidate_all)

if (ncol(candidate_all) != 8) {
  stop(
    paste0(
      "Số cột candidate không đúng: cần 8 cột (2 dummy + 6 thuộc tính), ",
      "nhưng nhận được ", ncol(candidate_all), "."
    )
  )
}

# Keep the idefix-generated column naming convention.
if (is.null(colnames(candidate_all))) {
  colnames(candidate_all) <- c(
    "var11", "var12", "var2", "var3",
    "var4", "var5", "var6", "var7"
  )
}

tol <- 1e-8

in_levels <- function(x, levels, tolerance = tol) {
  vapply(
    x,
    function(value) any(abs(value - levels) < tolerance),
    logical(1)
  )
}

# Dummy coding from Profiles():
# A = (0,0), B = (1,0), C = (0,1)
type_A <- abs(candidate_all[, 1]) < tol &
  abs(candidate_all[, 2]) < tol

type_B <- abs(candidate_all[, 1] - 1) < tol &
  abs(candidate_all[, 2]) < tol

type_C <- abs(candidate_all[, 1]) < tol &
  abs(candidate_all[, 2] - 1) < tol

valid_A <- type_A &
  in_levels(candidate_all[, 3], price_A) &
  in_levels(candidate_all[, 4], EV_COST_RATIO) &
  in_levels(candidate_all[, 5], ev_range_A) &
  in_levels(candidate_all[, 6], 0) &
  in_levels(candidate_all[, 7], ev_time_A) &
  in_levels(candidate_all[, 8], 0)

valid_B <- type_B &
  in_levels(candidate_all[, 3], price_B) &
  in_levels(candidate_all[, 4], GAS_COST_RATIO) &
  in_levels(candidate_all[, 5], 0) &
  in_levels(candidate_all[, 6], gas_range_B) &
  in_levels(candidate_all[, 7], 0) &
  in_levels(candidate_all[, 8], gas_time_BC)

valid_C <- type_C &
  in_levels(candidate_all[, 3], 0) &
  in_levels(candidate_all[, 4], CURRENT_COST_RATIO) &
  in_levels(candidate_all[, 5], 0) &
  in_levels(candidate_all[, 6], 0) &
  in_levels(candidate_all[, 7], 0) &
  in_levels(candidate_all[, 8], gas_time_BC)

cand_A <- candidate_all[valid_A, , drop = FALSE]
cand_B <- candidate_all[valid_B, , drop = FALSE]
cand_C <- candidate_all[valid_C, , drop = FALSE]

cand_set <- rbind(cand_A, cand_B, cand_C)

if (nrow(cand_A) == 0 || nrow(cand_B) == 0 || nrow(cand_C) == 0) {
  stop("Không tạo được candidate profile hợp lệ cho ít nhất một phương án A/B/C.")
}

cat("\nCandidate profiles:\n")
cat("A - xe điện mới:", nrow(cand_A), "\n")
cat("B - xe xăng mới:", nrow(cand_B), "\n")
cat("C - giữ xe xăng hiện tại:", nrow(cand_C), "\n")
cat("Tổng candidate profiles:", nrow(cand_set), "\n")

# -------------------------
# 6. Constraints: lock the alternatives to A, B, C
# -------------------------
fmt_values <- function(x) {
  paste(
    formatC(x, format = "fg", digits = 8, flag = "#"),
    collapse = ", "
  )
}

constraint_values <- function(alt, att, values) {
  paste0(
    "Alt", alt, ".Att", att,
    " = list(", fmt_values(values), ")"
  )
}

constraints <- list(
  "Alt1.Att1 = list(1A)",
  "Alt2.Att1 = list(1B)",
  "Alt3.Att1 = list(1C)",

  constraint_values(1, 2, price_A),
  constraint_values(2, 2, price_B),
  constraint_values(3, 2, 0),

  constraint_values(1, 3, EV_COST_RATIO),
  constraint_values(2, 3, GAS_COST_RATIO),
  constraint_values(3, 3, CURRENT_COST_RATIO),

  constraint_values(1, 4, ev_range_A),
  constraint_values(2, 4, 0),
  constraint_values(3, 4, 0),

  constraint_values(1, 5, 0),
  constraint_values(2, 5, gas_range_B),
  constraint_values(3, 5, 0),

  constraint_values(1, 6, ev_time_A),
  constraint_values(2, 6, 0),
  constraint_values(3, 6, 0),

  constraint_values(1, 7, 0),
  constraint_values(2, 7, gas_time_BC),
  constraint_values(3, 7, gas_time_BC)
)

# -------------------------
# 7. Valid starting designs
# -------------------------
# Build starting designs that already satisfy the A/B/C position constraints.
# This avoids asking the algorithm to repair an invalid random start.

make_start_design <- function() {
  start <- matrix(
    NA_real_,
    nrow = N_SET * N_ALT,
    ncol = ncol(cand_set)
  )
  colnames(start) <- colnames(cand_set)

  for (s in seq_len(N_SET)) {
    rows <- ((s - 1) * N_ALT + 1):(s * N_ALT)

    start[rows[1], ] <- cand_A[
      sample(seq_len(nrow(cand_A)), 1),
      ,
      drop = TRUE
    ]

    start[rows[2], ] <- cand_B[
      sample(seq_len(nrow(cand_B)), 1),
      ,
      drop = TRUE
    ]

    start[rows[3], ] <- cand_C[
      sample(seq_len(nrow(cand_C)), 1),
      ,
      drop = TRUE
    ]
  }

  start
}

start_designs <- lapply(
  seq_len(N_START_DESIGNS),
  function(i) make_start_design()
)

# -------------------------
# 8. Bayesian prior draws
# -------------------------
# Parameter order:
# 1. ASC_B relative to A
# 2. ASC_C relative to A
# 3. Purchase price (per 10 million VND)
# 4. Monthly cost ratio (per 1.0 x C)
# 5. EV range (per 100 km)
# 6. New gasoline range (per 100 km)
# 7. EV charging/swap time (hours)
# 8. Gasoline refuelling time (hours)
#
# Signs:
# price < 0; operating cost < 0; range > 0; time < 0.

prior_mean <- c(
  0.00, 0.00,
  -0.45, -0.45,
  0.25, 0.15,
  -0.18, -0.15
)

prior_sd <- c(
  0.80, 0.80,
  0.25, 0.25,
  0.18, 0.18,
  0.12, 0.10
)

prior_draws <- MASS::mvrnorm(
  n = N_PRIOR_DRAWS,
  mu = prior_mean,
  Sigma = diag(prior_sd^2)
)

# Truncate draws to theoretically expected signs.
prior_draws[, 3] <- -abs(prior_draws[, 3])
prior_draws[, 4] <- -abs(prior_draws[, 4])
prior_draws[, 5] <- abs(prior_draws[, 5])
prior_draws[, 6] <- abs(prior_draws[, 6])
prior_draws[, 7] <- -abs(prior_draws[, 7])
prior_draws[, 8] <- -abs(prior_draws[, 8])

if (ncol(prior_draws) != ncol(cand_set)) {
  stop("Số hệ số prior không khớp số cột của candidate set.")
}

# -------------------------
# 9. Run Modified Fedorov D-efficient algorithm
# -------------------------
cat("\nĐang chạy Bayesian D-efficient Modified Fedorov...\n")
cat("Có thể mất vài phút tùy cấu hình máy.\n")

fit <- idefix::Modfed(
  cand.set = cand_set,
  n.sets = N_SET,
  n.alts = N_ALT,
  par.draws = prior_draws,
  optim = "D",
  alt.cte = NULL,
  no.choice = FALSE,
  start.des = start_designs,
  parallel = FALSE,
  max.iter = MAX_ITER,
  constraints = constraints
)

design <- as.matrix(fit$BestDesign$design)

if (nrow(design) != N_SET * N_ALT) {
  stop("Thiết kế trả về không có đúng 72 dòng (24 sets x 3 alternatives).")
}

# Decode the alternative identity from the first two dummy columns.
alt_decoded <- ifelse(
  abs(design[, 1]) < tol & abs(design[, 2]) < tol,
  "A",
  ifelse(
    abs(design[, 1] - 1) < tol & abs(design[, 2]) < tol,
    "B",
    ifelse(
      abs(design[, 1]) < tol & abs(design[, 2] - 1) < tol,
      "C",
      NA_character_
    )
  )
)

expected_alt <- rep(c("A", "B", "C"), times = N_SET)

if (any(is.na(alt_decoded)) || any(alt_decoded != expected_alt)) {
  stop(
    paste0(
      "Thứ tự A/B/C trong kết quả không đúng. ",
      "Không xuất CSV để tránh tạo QSF sai."
    )
  )
}

# -------------------------
# 10. Create balanced 3 x 8 blocks
# -------------------------
# Randomized search for a block allocation that keeps attribute-level
# frequencies as balanced as possible within each alternative.

set_rows <- lapply(
  seq_len(N_SET),
  function(s) ((s - 1) * N_ALT + 1):(s * N_ALT)
)

block_score <- function(order, des) {
  score <- 0

  for (b in seq_len(N_BLOCK)) {
    idx <- ((b - 1) * SETS_PER_BLOCK + 1):(b * SETS_PER_BLOCK)
    sets_in_block <- order[idx]

    for (alt in seq_len(N_ALT)) {
      rows_all <- seq(alt, nrow(des), by = N_ALT)
      rows_block <- unlist(
        lapply(sets_in_block, function(s) set_rows[[s]][alt])
      )

      # Skip the two type-dummy columns; balance the six design attributes.
      for (j in 3:ncol(des)) {
        all_values <- round(des[rows_all, j], 6)
        levels_j <- sort(unique(all_values))

        if (length(levels_j) <= 1) next

        target <- as.numeric(
          table(factor(all_values, levels = levels_j))
        ) / N_BLOCK

        block_values <- round(des[rows_block, j], 6)
        observed <- as.numeric(
          table(factor(block_values, levels = levels_j))
        )

        score <- score + sum((observed - target)^2)
      }
    }
  }

  score
}

best_order <- sample(seq_len(N_SET))
best_score <- block_score(best_order, design)

for (i in seq_len(BLOCK_SEARCH_ITER)) {
  candidate_order <- sample(seq_len(N_SET))
  candidate_score <- block_score(candidate_order, design)

  if (candidate_score < best_score) {
    best_score <- candidate_score
    best_order <- candidate_order
  }
}

block_id <- integer(N_SET)

for (b in seq_len(N_BLOCK)) {
  idx <- ((b - 1) * SETS_PER_BLOCK + 1):(b * SETS_PER_BLOCK)
  block_id[best_order[idx]] <- b
}

# -------------------------
# 11. Decode design to display-ready rows
# -------------------------
price_m <- design[, 3] * 10
cost_ratio <- design[, 4]
ev_range_km <- design[, 5] * 100
gas_range_km <- design[, 6] * 100
ev_time_h <- design[, 7]
gas_time_h <- design[, 8]

set_id <- rep(seq_len(N_SET), each = N_ALT)
block_for_row <- rep(block_id, each = N_ALT)

fmt_vi <- function(x, digits = 1) {
  formatC(x, format = "f", digits = digits, decimal.mark = ",")
}

price_display <- ifelse(
  alt_decoded == "C",
  "0 đồng",
  paste0(fmt_vi(price_m, 0), " triệu đồng")
)

cost_display <- ifelse(
  alt_decoded == "C",
  "100% × C (chi phí vận hành thực tế hiện tại)",
  paste0(round(cost_ratio * 100), "% × C")
)

range_display <- ifelse(
  alt_decoded == "A",
  paste0(round(ev_range_km), " km/lần sạc"),
  ifelse(
    alt_decoded == "B",
    paste0(round(gas_range_km), " km/lần đổ đầy bình"),
    "—"
  )
)

time_display <- ifelse(
  alt_decoded == "A",
  ifelse(
    ev_time_h < 0.20,
    paste0("Đổi pin: ", round(ev_time_h * 60), " phút"),
    paste0("Sạc pin truyền thống: ", fmt_vi(ev_time_h, 1), " giờ")
  ),
  paste0("Đổ xăng: ", round(gas_time_h * 60), " phút")
)

lez_display <- unname(LEZ_ACCESS[alt_decoded])

dce_long <- data.frame(
  SetID = set_id,
  BlockID = block_for_row,
  Alternative = alt_decoded,
  Price_Million_VND = ifelse(alt_decoded == "C", 0, price_m),
  MonthlyCostRatio_C = cost_ratio,
  EV_Range_Km = ifelse(alt_decoded == "A", ev_range_km, NA_real_),
  NewGas_Range_Km = ifelse(alt_decoded == "B", gas_range_km, NA_real_),
  EV_ChargeTime_Hours = ifelse(alt_decoded == "A", ev_time_h, NA_real_),
  Gas_RefuelTime_Minutes = ifelse(
    alt_decoded %in% c("B", "C"),
    gas_time_h * 60,
    NA_real_
  ),
  Price_Display = price_display,
  MonthlyCost_Display = cost_display,
  Range_Display = range_display,
  EnergyMode_Time_Display = time_display,
  LEZ_Access_Display = lez_display,
  stringsAsFactors = FALSE
)

# Add the fixed LEZ context to the design metadata (not repeated in every row).
design_meta <- data.frame(
  NumberOfChoiceSets = N_SET,
  NumberOfAlternatives = N_ALT,
  NumberOfBlocks = N_BLOCK,
  SetsPerBlock = SETS_PER_BLOCK,
  LEZ_Is_Fixed_Context = TRUE,
  LEZ_Context = LEZ_CONTEXT,
  stringsAsFactors = FALSE
)

# -------------------------
# 12. Validation
# -------------------------
if (length(unique(dce_long$SetID)) != N_SET) {
  stop("Không đủ 24 choice sets.")
}

if (any(table(dce_long$SetID) != N_ALT)) {
  stop("Mỗi choice set phải có đúng 3 alternatives.")
}

if (any(table(dce_long$BlockID) != SETS_PER_BLOCK * N_ALT)) {
  stop("Mỗi block phải có đúng 8 sets x 3 alternatives.")
}

alt_check <- aggregate(
  Alternative ~ SetID,
  data = dce_long,
  FUN = function(x) paste(sort(x), collapse = "")
)

if (any(alt_check$Alternative != "ABC")) {
  stop("Có choice set không đủ đúng 3 phương án A/B/C.")
}

# -------------------------
# 13. Export
# -------------------------
out_long <- "FTU_DCE_D0_24SETS_3BLOCKS_LONG.csv"
out_display <- "FTU_DCE_D0_24SETS_3BLOCKS_DISPLAY.csv"
out_report <- "FTU_DCE_D0_DESIGN_REPORT.txt"
out_rds <- "FTU_DCE_D0_IDEFIX_RESULT.rds"

utils::write.csv(
  dce_long,
  file = out_long,
  row.names = FALSE,
  fileEncoding = "UTF-8",
  na = ""
)

display_csv <- dce_long[
  ,
  c(
    "SetID", "BlockID", "Alternative",
    "Price_Display", "MonthlyCost_Display",
    "Range_Display", "EnergyMode_Time_Display",
    "LEZ_Access_Display"
  )
]

utils::write.csv(
  display_csv,
  file = out_display,
  row.names = FALSE,
  fileEncoding = "UTF-8",
  na = ""
)

saveRDS(
  list(
    fit = fit,
    design_matrix = design,
    candidate_set = cand_set,
    prior_draws = prior_draws,
    design_long = dce_long,
    design_meta = design_meta,
    block_order = best_order,
    block_score = best_score
  ),
  file = out_rds
)

report_lines <- c(
  "FTU - DCE D-EFFICIENT DESIGN REPORT",
  "===================================",
  paste0("Generated at: ", Sys.time()),
  paste0("Method: idefix::Modfed, Bayesian D-efficient (Modified Fedorov)"),
  paste0("Choice sets: ", N_SET),
  paste0("Alternatives per set: ", N_ALT),
  paste0("Blocks: ", N_BLOCK),
  paste0("Sets per block: ", SETS_PER_BLOCK),
  paste0("Candidate profiles A: ", nrow(cand_A)),
  paste0("Candidate profiles B: ", nrow(cand_B)),
  paste0("Candidate profiles C: ", nrow(cand_C)),
  paste0("Total candidate profiles: ", nrow(cand_set)),
  paste0("DB-error: ", fit$BestDesign$DB.error),
  paste0("AB-error: ", fit$BestDesign$AB.error),
  paste0("Orthogonality: ", fit$BestDesign$Orthogonality),
  paste0("Block-balance score (lower is better): ", best_score),
  "",
  "LEVELS USED",
  "-----------",
  paste0("EV price (million VND): ", paste(EV_PRICE_LEVELS_M, collapse = " / ")),
  paste0("New gasoline price (million VND): ", paste(GAS_PRICE_LEVELS_M, collapse = " / ")),
  paste0("EV operating-cost ratio: ", paste(EV_COST_RATIO * 100, collapse = " / "), "% C"),
  paste0("New gasoline operating-cost ratio: ", paste(GAS_COST_RATIO * 100, collapse = " / "), "% C"),
  paste0("EV range (km): ", paste(EV_RANGE_KM, collapse = " / ")),
  paste0("New gasoline range (km): ", paste(GAS_RANGE_KM, collapse = " / ")),
  paste0("EV battery swap (minutes): ", paste(EV_SWAP_MIN, collapse = " / ")),
  paste0("EV slow charging (hours): ", paste(EV_SLOW_CHARGE_H, collapse = " / ")),
  paste0("Gasoline refuelling (minutes): ", paste(GAS_REFUEL_MIN, collapse = " / ")),
  "",
  "LEZ TREATMENT",
  "-------------",
  "L1-L3 are treated as a fixed common context, not randomized across choice sets.",
  "Therefore the design does not identify a separate LEZ coefficient.",
  "",
  "IMPORTANT LIMITATIONS",
  "---------------------",
  "1. D-efficiency is conditional on the stated prior distribution.",
  "2. Modified Fedorov is a heuristic/local-search algorithm; the best result",
  "   found across the supplied starting designs is not a proof of global optimum.",
  "3. The operating-cost ratios are copied literally from the image and should",
  "   be checked before finalizing the questionnaire.",
  "4. The first gasoline price set (29/55/124) is used by default. Change the",
  "   GAS_PRICE_LEVELS_M line if the intended levels are 25/40/55/98.",
  "5. The LEZ time window in L2 (15h) differs from L3 (16h) as shown in the image."
)

writeLines(report_lines, con = out_report, useBytes = TRUE)

cat("\n========================================\n")
cat("HOÀN TẤT TẠO THIẾT KẾ D-EFFICIENT\n")
cat("========================================\n")
cat("DB-error:", fit$BestDesign$DB.error, "\n")
cat("AB-error:", fit$BestDesign$AB.error, "\n")
cat("Orthogonality:", fit$BestDesign$Orthogonality, "\n")
cat("Block balance score:", best_score, "\n\n")
cat("Đã xuất các tệp:\n")
cat(" -", out_long, "\n")
cat(" -", out_display, "\n")
cat(" -", out_report, "\n")
cat(" -", out_rds, "\n\n")
cat("Hãy gửi lại 2 file CSV (LONG và DISPLAY) để ghép vào QSF.\n")
