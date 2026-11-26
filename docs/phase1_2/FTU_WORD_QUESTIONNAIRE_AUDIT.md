# FTU WORD QUESTIONNAIRE AUDIT (`FORM.docx`)

- **Source File:** [FORM.docx](file:///D:/PROJECT/NKCH2ND/QSF/FORM.docx) (`139` blocks/lines, `27,121` characters extracted)
- **Language:** Tiếng Việt 100%
- **Status:** `PASS`

---

## 1. CẤU TRÚC BẢNG HỎI TRÍCH XUẤT TỪ `FORM.docx`

| Phần | Nội dung | Số QIDs | Ghi chú từ Word |
| :--- | :--- | :---: | :--- |
| **Giới thiệu & S0** | Lời chào, đồng thuận & đủ 18 tuổi (`S0`), chú giải LEZ / xe máy / xe máy điện | `3` | `S0 = Không` -> Kết thúc khảo sát. |
| **Phần 0: Sàng lọc & Phân nhóm** | `C1` (tự lái ≥ 1 ngày/tuần tại HN), `C2` (nhóm 1/2/3), `C3.1` (nếu `C2=1`), `C3.2` (nếu `C2=3`) | `4` | `C1 = Không` hoặc (`C2=3 & C3.2=Không`) -> Kết thúc KS. Lưu ý: `C3.1` trong Word đánh số 1,2,3,5 (đã giữ nguyên nhãn `Khác (xin ghi rõ)`). |
| **Phần I: Nhân khẩu học & Địa lý** | Khu vực sinh sống (`4` câu) + Cá nhân & Hộ gia đình (`6` câu) | `10` | Giữ nguyên câu chữ, ví dụ địa danh và các khoảng thu nhập. |
| **Phần II: Đặc điểm & Thói quen di chuyển** | Đặc điểm xe xăng hiện tại (`8` câu) + Thói quen di chuyển (`5` câu, gồm `VD1_FREQ` & `VD1_PEAK`) | `13` | Phần II.1 áp dụng cho nhóm dùng xe xăng (`C2=1` hoặc `C2=2`). Phần II.1 trong Word đánh STT `1..5` rồi `3..5` (đã giữ nguyên nội dung). `VD1_PEAK` chỉ hiện nếu `VD1_FREQ != Không bao giờ`. |
| **Phần III: Các rào cản & Nhóm G1/G2** | 4 ma trận Likert 5 mức (`A` 5 câu, `B` 7 câu, `C` 4 câu, `D` 4 câu) + Chung G1/G2 (`4` câu) + Chỉ G1 (`2` câu) + Chỉ G2 (`3` câu) | `9` | Ma trận `A–D` hiển thị cho `C2=1` hoặc `C2=2`; `G1/G2` cho `C2=2` hoặc `C2=3`; `Chỉ G1` cho `C2=3`; `Chỉ G2` cho `C2=2`. |
| **Phần IV (Pre-DCE)** | Nhận thức LEZ (`1` câu) + Thông tin chuẩn hóa lộ trình LEZ Hà Nội (`1` mô tả) | `2` | Hiển thị ngay trước khối thí nghiệm DCE. |
| **Sau DCE (Post-DCE)** | `4` câu đánh giá độ tin cậy LEZ, độ chắc chắn, lý do giữ xe hiện tại, khả năng bỏ xe máy | `4` | Trong `FTU_QUALTRICS_QSF.qsf` (Phase 4) được giữ ở trạng thái `STAGED_INACTIVE`; trong `FTU_QUALTRICS_QSF_FINAL.qsf` (Phase 5) được kích hoạt sau khối DCE. |

**Tổng cộng:** `49` phần tử câu hỏi/mô tả từ Word *(lưu ý: bảng ánh xạ V1 đã được thay thế bởi bản 85 câu hỏi tại [FTU_WORD_TO_QID_MAP_V3.csv](../../FTU_DCE_D_EFFICIENT_OUTPUT_V3/data/FTU_WORD_TO_QID_MAP_V3.csv))*.
