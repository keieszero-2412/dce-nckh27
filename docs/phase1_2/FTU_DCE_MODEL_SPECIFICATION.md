# FTU DCE MODEL SPECIFICATION

- **Version:** `2.0.0` (Aligned with [AGENT_CONTRACT.md](file:///D:/PROJECT/NKCH2ND/CHOICESET/AGENT_CONTRACT.md) `v2.0.0`, Section IV & VII)
- **Econometric Model:** Labeled Multinomial Logit (MNL) — **D-efficient MNL design** (không đồng nhất với toàn bộ Hybrid Choice Model).

---

## 1. LABELED ALTERNATIVES

Mỗi choice set gồm đúng 3 phương án có nhãn (`no-choice = FALSE`):
- **A (Reference alternative, `ASC_A = 0`):** Mua xe máy điện mới.
- **B (`ASC_B`):** Mua xe máy xăng mới.
- **C (`ASC_C`):** Tiếp tục sử dụng xe máy xăng hiện tại (status quo).

---

## 2. UTILITY FUNCTIONS ($K = 10$ PARAMETERS)

$$
\begin{aligned}
U_{nsA} &= \beta_{\text{price}} \cdot \text{price}_{nsA} + \beta_{\text{cost}} \cdot \text{cost}_{nsA} + \beta_{\text{ev\_range}} \cdot \text{ev\_range}_{nsA} \\
&\quad + \beta_{\text{ev\_swap\_10m}} \cdot \text{ev\_swap\_10m}_{nsA} + \beta_{\text{ev\_mode\_trad}} \cdot \text{ev\_mode\_trad}_{nsA} + \beta_{\text{ev\_trad\_time}} \cdot \text{ev\_trad\_time\_c}_{nsA} + \varepsilon_{nsA} \\[6pt]
U_{nsB} &= \text{ASC}_B + \beta_{\text{price}} \cdot \text{price}_{nsB} + \beta_{\text{cost}} \cdot \text{cost}_{nsB} + \beta_{\text{gas\_range}} \cdot \text{gas\_range}_{nsB} + \beta_{\text{gas\_time}} \cdot \text{gas\_time}_{nsB} + \varepsilon_{nsB} \\[6pt]
U_{nsC} &= \text{ASC}_C + \beta_{\text{price}} \cdot 0 + \beta_{\text{cost}} \cdot 1.00 + \beta_{\text{gas\_time}} \cdot \text{gas\_time}_{nsC} + \varepsilon_{nsC}
\end{aligned}
$$

---

## 3. ATTRIBUTE CODING & N/A TREATMENT

| # | Parameter | Coding & Units | Alternative A | Alternative B | Alternative C |
| :-: | :--- | :--- | :--- | :--- | :--- |
| 1 | `ASC_B` | Dummy (`1` if B, `0` else) | `0` | `1` | `0` |
| 2 | `ASC_C` | Dummy (`1` if C, `0` else) | `0` | `0` | `1` |
| 3 | `price` | Continuous (10 triệu VND) | `1.8, 2.7, 4.1` | **P1:** `2.9, 5.5, 12.4` / **P2:** `2.5, 4.0, 5.5, 9.8` | `0` |
| 4 | `cost` | Continuous (tỷ lệ của `C`) | `0.10, 0.35, 0.65` | `0.70, 0.75, 0.80` | `1.00` |
| 5 | `ev_range` | Alt-specific continuous (100 km) | `1.09, 1.49, 2.06` | `0` (không vào $U_B$) | `0` (hiển thị **N/A**) |
| 6 | `gas_range` | Alt-specific continuous (100 km) | `0` (không vào $U_A$) | `2.35, 2.45, 3.21` | `0` (hiển thị **N/A**) |
| 7 | `ev_swap_10m` | Dummy (`1` if Đổi pin 10 phút vs 5 phút) | `0, 1` | `0` | `0` |
| 8 | `ev_mode_trad` | Dummy (`1` if Sạc truyền thống vs Đổi pin) | `0, 1` | `0` | `0` |
| 9 | `ev_trad_time_c` | Centered continuous (`giờ - 6.375` khi `ev_mode_trad=1`, `0` khi đổi pin) | `-2.875, -0.875, +1.125, +2.625` | `0` | `0` |
| 10 | `gas_time` | Alt-specific continuous (10 phút: `1.0, 1.5, 2.0`) | `0` | `1.0, 1.5, 2.0` | `1.0, 1.5, 2.0` |

### Lưu ý nhận dạng quan trọng (Identification)
1. **Phân biệt đổi pin và sạc truyền thống:** Không gộp thành một biến liên tục. Ba tham số (`ev_swap_10m`, `ev_mode_trad`, `ev_trad_time_c`) tách rạch ròi chênh lệch đổi pin 10 vs 5 phút, chênh lệch chế độ sạc truyền thống vs đổi pin, và độ dốc theo giờ sạc (`3.5, 5.5, 7.5, 9.0` giờ).
2. **Xử lý N/A:** Trong hiển thị khảo sát và codebook, quãng đường của **C** là `Không áp dụng (N/A)` — **không** hiển thị là `0 km`. Trong ma trận thiết kế $X$, các thuộc tính đặc thù phương án (`ev_range`, `gas_range`) đặt bằng `0` ở phương án không sở hữu để loại khỏi hàm hữu dụng mà không gây đa cộng tuyến với `ASC_B`, `ASC_C`.
3. **LEZ Policy:** Do chính sách LEZ cố định theo từng phương án (`A`: luôn được phép; `B`: nếu đạt chuẩn; `C`: có thể bị hạn chế), tác động LEZ bị hấp thụ hoàn toàn vào `ASC_B` và `ASC_C` và **không thể nhận dạng độc lập** trong thiết kế này.
4. **Chi phí vận hành `C`:** Tỷ lệ `% × C` giữ nguyên đúng mức thiết kế, không thay bằng giả định tiền tuyệt đối.
