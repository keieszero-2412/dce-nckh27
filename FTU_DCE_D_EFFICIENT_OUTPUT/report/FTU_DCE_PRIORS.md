# FTU DCE PRIOR SPECIFICATION & SENSITIVITY BASIS

- **Version:** `2.0.0` (Aligned with [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) `v2.0.0`, Section VII.2)
- **Prior Classification:** **Assumed Weakly Informative Bayesian Priors** (Không phải hệ số ước lượng từ dữ liệu khảo sát thực tế; chưa có dữ liệu pilot thực nghiệm trong workspace).

---

## 1. PRIMARY BAYESIAN PRIORS (HALTON DRAWS)

| Parameter | Distribution | Mean ($\mu$) | SD ($\sigma$) | Economic Rationale |
| :--- | :--- | :---: | :---: | :--- |
| `ASC_B` (vs A) | Fixed / Point | `0.00` | `0.00` | Trung tính giữa xe xăng mới và xe điện mới khi các thuộc tính khác bằng nhau. |
| `ASC_C` (vs A) | Fixed / Point | `0.00` | `0.00` | Trung tính ban đầu với phương án giữ xe hiện tại (không áp đặt thiên lệch). |
| `price` (per 10M VND) | Normal | `-0.35` | `0.15` | Hữu dụng biên âm theo giá mua ban đầu ($\beta < 0$). |
| `cost` (per `1.0 × C`) | Normal | `-0.50` | `0.20` | Hữu dụng biên âm theo chi phí vận hành hàng tháng ($\beta < 0$). |
| `ev_range` (per 100 km) | Normal | `+0.25` | `0.12` | Quãng đường mỗi lần sạc càng xa càng làm tăng hữu dụng ($\beta > 0$). |
| `gas_range` (per 100 km) | Normal | `+0.15` | `0.10` | Quãng đường mỗi lần đổ xăng càng xa càng tăng hữu dụng ($\beta > 0$). |
| `ev_swap_10m` (10m vs 5m) | Normal | `-0.15` | `0.08` | Thời gian đổi pin lâu hơn làm giảm nhẹ hữu dụng ($\beta < 0$). |
| `ev_mode_trad` (Trad vs Swap) | Normal | `-0.40` | `0.20` | Sạc truyền thống (3.5–9 giờ) bất tiện hơn đổi pin (5–10 phút) ($\beta < 0$). |
| `ev_trad_time_c` (per hour) | Normal | `-0.15` | `0.08` | Thời gian sạc truyền thống kéo dài thêm làm giảm hữu dụng ($\beta < 0$). |
| `gas_time` (per 10 min) | Normal | `-0.20` | `0.10` | Thời gian di chuyển/chờ/đổ xăng tăng làm giảm hữu dụng ($\beta < 0$). |

---

## 2. SENSITIVITY ANALYSIS SCENARIOS

Để kiểm tra độ bền của thiết kế dưới các giả định prior khác nhau (Contract §VII.2), thuật toán đánh giá 3 kịch bản trên cấu hình được chọn của cả **P1** và **P2** (`n_draws = 100`, `n_start = 5`, `max_iter = 30`):

1. **`primary`:** Weakly informative priors như bảng trên.
2. **`neutral`:** Zero / D-null priors ($\mu = 0, \sigma = 0$ cho toàn bộ 10 tham số).
3. **`strong`:** Priors có độ lớn gấp đôi (`2×` mean & variance mở rộng, `ASC_B = -0.2`, `ASC_C = +0.2`).

Kết quả định lượng so sánh được lưu trong `FTU_DCE_PRIOR_SENSITIVITY.csv` và tổng hợp trong `FTU_DCE_OPTIMIZATION_REPORT.md`.
