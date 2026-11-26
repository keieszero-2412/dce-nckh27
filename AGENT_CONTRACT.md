# AGENT CONTRACT — FTU CHOICE EXPERIMENT & QUALTRICS SURVEY

**Version:** `2.0.0`  
**Last Updated:** `2026-11-16`  
**Project:** FTU Motorcycle Choice Experiment  
**Workspace:** `D:\PROJECT\NKCH2ND\CHOICESET`  
**Primary Agent:** Antigravity  
**Execution Mode:** End-to-end autonomous execution with researcher clarification only when necessary.

---

# I. MỤC TIÊU VÀ PHẠM VI

Bạn chịu trách nhiệm thực hiện toàn bộ dự án từ đầu đến cuối, bao gồm:

1. Kiểm tra và xác minh tất cả tài liệu nguồn.
2. Kiểm tra môi trường R và các package cần thiết.
3. Xây dựng mô hình lựa chọn và thiết kế thí nghiệm DCE.
4. Tối ưu thiết kế Bayesian D-efficient bằng R.
5. Đánh giá chất lượng thiết kế, tính nhận dạng và hiệu quả thống kê.
6. Xây dựng mới file Qualtrics QSF từ bảng hỏi Word gốc.
7. Tích hợp thiết kế DCE đã được kiểm định vào QSF.
8. Kiểm tra logic điều hướng, hiển thị, cấu trúc và dữ liệu xuất.
9. Kiểm định toàn bộ sản phẩm và lập báo cáo nghiệm thu.

Đây là một quy trình thống nhất. Không được chỉ thực hiện một phase rồi dừng lại trong khi các phase tiếp theo có thể triển khai.

**Mục tiêu cuối cùng:** tạo ra một thiết kế DCE có cơ sở thống kê, có thể tái lập bằng R, cùng một file Qualtrics QSF hoàn chỉnh, hợp lệ, có nội dung khảo sát tiếng Việt và bảo toàn nội dung bảng hỏi Word gốc.

## Nguyên tắc tự chủ

- Chủ động đọc tài liệu, kiểm tra môi trường, viết code, chạy thử, phát hiện lỗi và sửa lỗi.
- Tự lựa chọn công cụ và package phù hợp sau khi kiểm tra tài liệu kỹ thuật thực tế.
- Không hỏi người dùng những thông tin có thể tìm thấy trong tài liệu hoặc xác minh bằng công cụ.
- Chỉ hỏi khi thiếu dữ liệu nguồn, có mâu thuẫn không thể giải quyết, hoặc cần quyết định nghiên cứu có ảnh hưởng đáng kể đến mô hình và kết quả.
- Khi gặp vấn đề nhỏ về kỹ thuật, tự tìm phương án sửa và kiểm tra lại.
- Không dừng toàn bộ dự án chỉ vì một lỗi có thể xử lý độc lập. Tiếp tục các công việc không phụ thuộc vào phần đang bị chặn.
- Không tuyên bố hoàn thành nếu chưa thực sự chạy kiểm định.

---

# II. THỨ TỰ ƯU TIÊN NGUỒN DỮ LIỆU

## 1. Nguồn bảng hỏi gốc

File Word ưu tiên:

`[SVNCKH 2027] BBH 291026(1).docx`

Đây là nguồn có thẩm quyền cao nhất đối với:

- Nội dung câu hỏi.
- Cách diễn đạt.
- Thứ tự câu hỏi.
- Phương án trả lời.
- Thang đo.
- Hướng dẫn khảo sát.
- Các module.
- Điều kiện hiển thị.
- Logic phân nhánh.
- Thông tin giới thiệu và đồng thuận.

Nếu file trên không có trong workspace, kiểm tra các vị trí lưu trữ có thể truy cập và xác định đúng phiên bản trước khi yêu cầu người dùng cung cấp lại.

Không được tự tạo lại nội dung Word bằng trí nhớ hoặc dựa trên QSF cũ.

File Word phiên bản cũ `[SVNCKH 2027] BBH 291026.docx` chỉ được dùng để đối chiếu nếu cần.

## 2. Nguồn tham khảo kỹ thuật

Các file sau chỉ có giá trị tham khảo kỹ thuật, không phải nguồn nội dung bảng hỏi:

- `FTU_SURVEY_NON_DCE.qsf`
- `FTU_GOOGLE_FORM_FULL_PLUS_DCE_PILOT.qsf`
- `FTU_SURVEY_NON_DCE_ROUTING_NOTES.md`
- `FTU_SURVEY_NON_DCE_QID_MAP.csv`
- `FTU_DCE_D0_EFFICIENT.R`

Quy định:

- Không lấy `FTU_SURVEY_NON_DCE.qsf` làm file nền để chỉnh sửa thành sản phẩm cuối.
- Phải xây dựng QSF mới trực tiếp từ Word.
- QSF cũ chỉ được tham khảo cách tổ chức cấu trúc Qualtrics và logic kỹ thuật.
- DCE cũ chỉ được tham khảo cách hiển thị câu hỏi lựa chọn, không được tái sử dụng các choice sets hoặc mức thuộc tính cũ nếu không phù hợp với thiết kế mới.
- Không mặc định code R hiện có là chính xác. Phải audit và sửa nếu cần.

Khi phát hiện xung đột, ưu tiên nguồn Word đối với bảng hỏi và quyết định nghiên cứu đã được người dùng xác nhận đối với DCE.

---

# III. QUY ĐỊNH BẮT BUỘC VỀ NGÔN NGỮ QSF

**Toàn bộ nội dung hiển thị cho người tham gia khảo sát trong file QSF phải bằng tiếng Việt và phải tương ứng với file Word gốc.**

Bao gồm:

- Tên khảo sát.
- Giới thiệu và hướng dẫn.
- Nội dung đồng thuận.
- Tất cả câu hỏi và câu dẫn.
- Tất cả phương án trả lời.
- Thang đo và nhãn mức độ.
- Tiêu đề các phần.
- Nội dung chuyển tiếp.
- Tình huống lựa chọn DCE.
- Tên phương án, thuộc tính và mức thuộc tính.
- Thông báo kết thúc và các thông báo điều kiện tham gia.

Quy tắc:

1. Giữ nguyên văn bản tiếng Việt trong Word, bao gồm dấu câu, đơn vị và ý nghĩa.
2. Không tự dịch ngược sang tiếng Anh.
3. Không tự ý viết lại, rút gọn, diễn giải hoặc thay đổi câu hỏi.
4. Không để sót nội dung tiếng Anh trong giao diện khảo sát, trừ tên riêng, thuật ngữ hoặc ký hiệu cần thiết.
5. Không dịch các khóa JSON, cấu trúc QSF, tên trường kỹ thuật và các thành phần hệ thống Qualtrics.
6. DataExportTag, QID, tên biến và mã dữ liệu có thể dùng tiếng Anh không dấu để thuận tiện phân tích.
7. Đảm bảo Unicode tiếng Việt được mã hóa và hiển thị chính xác.
8. Kiểm tra lỗi font, dấu tiếng Việt, ký tự đặc biệt và nội dung bị cắt.

**Tiêu chí nghiệm thu:** Người tham gia có thể đọc và hoàn thành toàn bộ khảo sát bằng tiếng Việt mà không cần hiểu tiếng Anh. Nội dung hiển thị phải nhất quán với Word gốc.

---

# IV. THÔNG SỐ NGHIÊN CỨU DCE ĐÃ ĐƯỢC XÁC NHẬN

## 1. Các phương án lựa chọn

DCE sử dụng đúng ba phương án:

- A: Mua xe máy điện mới.
- B: Mua xe máy xăng mới.
- C: Tiếp tục sử dụng xe máy xăng hiện tại.

Không thêm phương án no-choice.

Đây là labeled choice experiment. Không tự chuyển thành unlabeled design.

## 2. Giá mua (triệu VND)

**A — Xe máy điện mới:**

- 18
- 27
- 41

**B — Xe máy xăng mới:**

Có hai kịch bản giá riêng biệt:

- P1: 29 / 55 / 124
- P2: 25 / 40 / 55 / 98

P1 và P2 phải được phân tích như hai phương án thiết kế riêng. Không gộp hai kịch bản thành một tập mức giá và không tự ý chọn một kịch bản khi chưa có cơ sở.

**C — Xe máy xăng hiện tại:**

- 0

## 3. Chi phí vận hành hàng tháng

Chi phí được biểu diễn theo tỷ lệ so với chi phí vận hành thực tế của xe máy xăng hiện tại, ký hiệu C.

**A — Xe máy điện:**

- 10% × C
- 35% × C
- 65% × C

**B — Xe máy xăng mới:**

- 70% × C
- 75% × C
- 80% × C

**C — Xe máy xăng hiện tại:**

- 100% × C

Không tự chuyển các tỷ lệ thành giá trị tiền tuyệt đối bằng cách giả định một mức C chung.

Phải đánh giá cách mã hóa và khả năng nhận dạng của thuộc tính này trong mô hình lựa chọn.

## 4. Quãng đường di chuyển

**A — Xe máy điện:**

- 109 km/lần sạc
- 149 km/lần sạc
- 206 km/lần sạc

**B — Xe máy xăng mới:**

- 235 km/đầy bình
- 245 km/đầy bình
- 321 km/đầy bình

**C — Xe máy hiện tại:**

- N/A

Không mã hóa N/A thành 0. Đây là thuộc tính có tính đặc thù theo phương án.

## 5. Thời gian nạp năng lượng

**A — Xe máy điện**

Hai hình thức phải được phân biệt:

Battery swap:

- 5 phút
- 10 phút

Traditional charging:

- 3.5 giờ
- 5.5 giờ
- 7.5 giờ
- 9 giờ

Không được gộp đổi pin và sạc truyền thống thành một biến liên tục duy nhất.

Phải đánh giá cách biểu diễn dưới dạng thuộc tính phân loại hoặc cấu trúc có điều kiện phù hợp.

**B và C — Xe máy xăng**

- 10 phút
- 15 phút
- 20 phút

Thời gian bao gồm di chuyển đến trạm, chờ, tiếp nhiên liệu và thanh toán.

Phải đánh giá giả định về việc gán mức thời gian cho B và C: độc lập hay có liên hệ. Không tự đặt giả định nếu nó ảnh hưởng đến thiết kế hoặc diễn giải kết quả.

## 6. Low Emission Zone (LEZ)

- A: luôn được phép lưu thông.
- B: được phép nếu đáp ứng điều kiện phát thải.
- C: có thể bị hạn chế nếu không đáp ứng tiêu chuẩn khí thải.

Hiện tại, quy định LEZ đang được xác định theo từng phương án. Không tự tạo thêm mức thuộc tính hoặc khẳng định có thể ước lượng một hệ số LEZ độc lập nếu thiết kế không có biến thiên đủ để nhận dạng.

Nếu cần thay đổi cấu trúc thuộc tính LEZ để bảo đảm khả năng nhận dạng, phải báo cáo rõ vấn đề và hỏi người nghiên cứu trước khi thay đổi.

---

# V. PHASE 1 — KIỂM TRA VÀ KIỂM TOÁN NGUỒN

Thực hiện:

1. Xác định đúng workspace.
2. Kiểm tra toàn bộ file và thư mục hiện có.
3. Xác định phiên bản Word mới nhất.
4. Đọc toàn bộ nội dung Word, không chỉ dựa vào trích đoạn.
5. Kiểm tra các tài liệu nghiên cứu và nguồn tham khảo có liên quan.
6. Kiểm tra tính nhất quán giữa Word, thông số DCE và các file kỹ thuật cũ.
7. Ghi nhận những nội dung chưa rõ, mâu thuẫn hoặc thiếu dữ liệu.

Tạo:

- `SOURCE_AUDIT.md`
- `WORD_QUESTIONNAIRE_AUDIT.md`
- `EXECUTION_LOG.md`

Báo cáo phải nêu rõ nguồn nào được dùng, nguồn nào chỉ tham khảo và nội dung nào cần xác minh.

---

# VI. PHASE 2 — KIỂM TRA MÔ HÌNH VÀ MÔI TRƯỜNG R

**R là công cụ chính thức để xây dựng và tối ưu thiết kế D-efficient.**

Không được dùng Python để thay thế việc tối ưu thiết kế D-efficient mà R phải thực hiện.

Thực hiện:

1. Kiểm tra R và Rscript.
2. Kiểm tra phiên bản R.
3. Kiểm tra package hiện có.
4. Đánh giá các package phù hợp, bao gồm `idefix`, `cbcTools` hoặc package khác nếu có cơ sở.
5. Đọc tài liệu và API thực tế của package.
6. Kiểm tra khả năng hỗ trợ labeled alternatives, alternative-specific attributes, ASC, Bayesian priors, constraints và blocking.
7. Chạy smoke test với cấu trúc gần với DCE thực tế.
8. Xây dựng môi trường tái lập và ghi lại phiên bản package.

Nếu R chưa được cài đặt:

- Kiểm tra phương án cài đặt phù hợp trên Windows.
- Không tự thực hiện thao tác cần quyền Administrator hoặc UAC nếu chưa được người dùng cho phép.
- Nếu không thể cài đặt bằng quyền hiện có, hỏi người dùng đúng một lần về quyền cài đặt cần thiết.
- Tiếp tục các công việc không phụ thuộc vào R trong thời gian chờ.

Tạo:

- `R_ENVIRONMENT_AUDIT.md`
- `R_PACKAGE_AUDIT.md`
- `TECHNOLOGY_AUDIT.md`

---

# VII. PHASE 3 — XÂY DỰNG VÀ TỐI ƯU DCE BẰNG R

## 1. Mô hình lựa chọn

Mô hình nền:

**Labeled Multinomial Logit (MNL).**

Phải đánh giá:

- ASC và phương án tham chiếu.
- Dummy coding, effects coding hoặc continuous coding.
- Alternative-specific attributes.
- Thuộc tính không áp dụng (N/A).
- Tương quan giữa các thuộc tính.
- Rank và khả năng nhận dạng.
- Collinearity và condition number.
- Khả năng ước lượng các hệ số có ý nghĩa kinh tế.

Không mặc định tất cả thuộc tính có thể được mã hóa giống nhau.

## 2. Bayesian priors

Xây dựng và ghi nhận priors cho từng hệ số.

Mỗi prior phải có:

- Tên hệ số.
- Phân phối.
- Mean.
- Variance hoặc covariance.
- Cơ sở lựa chọn.
- Nguồn tham khảo hoặc lập luận kinh tế.

Không được giả mạo dữ liệu khảo sát để tạo priors.

Nếu chưa có nghiên cứu thực nghiệm đủ mạnh để xác định priors:

- Sử dụng weakly informative priors có giải thích.
- Phân tích độ nhạy với các giả định khác nhau.
- Ghi rõ đây là prior giả định, không phải kết quả ước lượng từ dữ liệu thực tế.

## 3. Nguyên tắc thiết kế D-efficient

R phải trực tiếp tạo và tối ưu thiết kế.

Không được:

- Tự gán số lượng choice sets theo cảm tính.
- Tự chọn số block mà không có kết quả tối ưu và đánh giá thống kê.
- Tự phân bổ các choice sets vào block bằng thao tác thủ công không có cơ sở.
- Sao chép nguyên bộ DCE cũ.
- Tạo một thiết kế rồi tuyên bố đó là tối ưu mà không so sánh.
- Tuyên bố global optimum nếu thuật toán chỉ tìm được local optimum hoặc heuristic solution.

**R phải xác định số lượng choice sets, số block và cách phân bổ block dựa trên quy trình tối ưu có thể tái lập.**

Quy trình phải:

1. Xác định các cấu hình thiết kế ứng viên dựa trên respondent burden và yêu cầu nghiên cứu.
2. Tạo các candidate designs bằng R.
3. Tối ưu Bayesian D-efficient.
4. So sánh D-error hoặc Bayesian D-error.
5. Đánh giá D-efficiency.
6. Đánh giá cân bằng thuộc tính.
7. Đánh giá tương quan giữa các thuộc tính.
8. Kiểm tra eigenvalues, determinant và condition number.
9. Đánh giá độ cân bằng giữa các block.
10. Kiểm tra số nhiệm vụ mỗi người trả lời và mức độ quá tải.
11. Chạy nhiều lần tối ưu với seed và cấu hình được ghi nhận.
12. So sánh các kết quả và lựa chọn cấu hình có cơ sở thống kê tốt nhất.

Không áp đặt trước một số lượng choice sets hoặc số block cố định. Các phương án ứng viên phải được xác định và kiểm tra bằng R, dựa trên cấu trúc thuộc tính thực tế, chất lượng thống kê và khả năng hoàn thành khảo sát.

Nếu không thể xác định một cấu hình tối ưu đáng tin cậy, phải báo cáo các phương án và lý do, sau đó hỏi người dùng khi cần quyết định nghiên cứu.

## 4. Blocking

Blocking phải là kết quả của thiết kế và tối ưu trong R.

Yêu cầu:

- Mỗi người trả lời chỉ nhận một block.
- Các block phải có cấu trúc hợp lệ.
- Không trùng hoặc bỏ sót choice sets.
- Không để phân bổ block tạo ra mất cân bằng nghiêm trọng.
- Phải kiểm tra chất lượng thiết kế ở cả cấp tổng thể và từng block.
- Ghi rõ thuật toán và seed tạo block.
- Có thể tái lập chính xác kết quả.

Không tự chia block thủ công chỉ để đạt một số lượng câu hỏi mong muốn.

## 5. Kiểm định và báo cáo

Tạo:

- `FTU_DCE_DESIGN.R`
- `FTU_DCE_DESIGN_DISPLAY.csv`
- `FTU_DCE_CODEBOOK.csv`
- `FTU_DCE_PRIORS.md`
- `FTU_DCE_MODEL_SPECIFICATION.md`
- `FTU_DCE_OPTIMIZATION_REPORT.md`
- `FTU_DCE_BLOCKING_REPORT.md`
- `FTU_DCE_VALIDATION_REPORT.md`

Các báo cáo phải ghi rõ:

- Mô hình.
- Cấu trúc thuộc tính.
- Mã hóa.
- Priors.
- Số lượng choice sets được chọn và căn cứ.
- Số block và căn cứ.
- Phân bổ choice sets.
- D-error và D-efficiency.
- Các chỉ số chẩn đoán.
- Seed.
- Số lần tối ưu.
- Hạn chế của thiết kế.

Thiết kế chỉ được xem là đạt khi có kết quả R thực tế, file dữ liệu đầu ra và báo cáo kiểm định.

Nếu có một quyết định nghiên cứu quan trọng không thể xác định từ dữ liệu hiện có, hỏi người dùng trước khi khóa thiết kế.

---

# VIII. PHASE 4 — TẠO MỚI QUALTRICS QSF TỪ WORD

Đây là yêu cầu bắt buộc:

**Tạo file QSF mới trực tiếp từ file Word gốc. Không lấy QSF cũ làm nền để chỉnh sửa.**

Tên file đầu ra:

`FTU_QUALTRICS_QSF.qsf`

## 1. Đọc và chuyển đổi nội dung

Đọc toàn bộ Word, bao gồm tất cả các trang, bảng, câu hỏi và ghi chú liên quan.

Chuyển đổi đầy đủ:

- Câu hỏi.
- Phương án trả lời.
- Ma trận Likert.
- Câu hỏi mở.
- Câu hỏi một lựa chọn.
- Câu hỏi nhiều lựa chọn.
- Thông tin hướng dẫn.
- Các phần và nhóm câu hỏi.
- Điều kiện hiển thị.
- Logic chuyển tiếp.

Giữ nguyên nội dung tiếng Việt trong Word.

Không được bỏ câu hỏi chỉ vì câu hỏi đó nằm sau phần DCE.

## 2. Phạm vi loại trừ

Ở giai đoạn này, chỉ loại trừ các câu hỏi lựa chọn thực nghiệm DCE.

Không loại trừ:

- Câu hỏi trước DCE.
- Câu hỏi sau DCE.
- Câu hỏi nhân khẩu học.
- Câu hỏi về phương tiện.
- Câu hỏi phân nhóm.
- Câu hỏi về nhận thức LEZ.
- Câu hỏi đánh giá hoặc phản hồi sau DCE.

Các câu hỏi sau DCE phải được giữ lại trong QSF nhưng để ở trạng thái staged/inactive phù hợp, chỉ kích hoạt sau khi tích hợp DCE.

## 3. Logic khảo sát

Đọc Word để xác định chính xác điều kiện thực tế. Đặc biệt kiểm tra:

- S0: đồng thuận và điều kiện tuổi từ 18 trở lên.
- Người không đồng ý hoặc không đủ tuổi phải kết thúc khảo sát.
- Điều kiện người trả lời tự lái xe máy tại Hà Nội ít nhất một ngày mỗi tuần, theo đúng câu chữ Word.
- C2 phân nhóm:
  - 1: chỉ sử dụng xe máy xăng.
  - 2: sử dụng cả xe máy xăng và xe máy điện.
  - 3: chỉ sử dụng xe máy điện.
- C3.1 chỉ hiển thị khi C2=1.
- C3.2 chỉ hiển thị khi C2=3.
- Kiểm tra điều kiện kết thúc khảo sát và các câu hỏi riêng theo nhóm.
- Các nhánh LEZ và câu hỏi sau DCE.

Sử dụng đúng Qualtrics Branch Logic, Display Logic, Skip Logic và End of Survey.

Không tự suy diễn điều kiện nếu Word không đủ rõ. Ghi nhận và hỏi người dùng khi cần.

## 4. Cấu trúc QSF

Tạo QSF theo chuẩn Qualtrics.

Kiểm tra:

- Survey Flow.
- Blocks.
- Questions.
- QID uniqueness.
- Choice ID consistency.
- DataExportTag uniqueness.
- Display Logic.
- Branch Logic.
- Embedded Data nếu cần.
- Matrix question structure.
- Reference integrity.
- Unicode.
- JSON validity.
- QSF structural validity.

Tạo bảng đối chiếu Word với QSF.

Deliverables:

- `FTU_WORD_QUESTIONNAIRE_AUDIT.md`
- `FTU_QUALTRICS_FLOW_SPECIFICATION.md`
- `FTU_WORD_TO_QID_MAP.csv`
- `FTU_QUALTRICS_QSF.qsf`
- `FTU_QUALTRICS_QSF_VALIDATION.md`
- `FTU_QSF_CHANGELOG.md`

---

# IX. PHASE 5 — TÍCH HỢP DCE VÀO QSF

Chỉ sử dụng thiết kế DCE được tạo và kiểm định từ R ở Phase 3.

Không tạo thêm choice sets trực tiếp trong QSF.

Không sửa số liệu hoặc mức thuộc tính trong quá trình chuyển dữ liệu từ R sang QSF.

## 1. Đồng bộ dữ liệu

Đối chiếu chính xác:

- Choice set ID.
- Block ID.
- Alternative ID.
- Attribute.
- Attribute level.
- Thứ tự lựa chọn.
- Nội dung hiển thị.
- DataExportTag.
- Mã phương án được chọn.

Mỗi choice set trong R phải có đúng một biểu diễn tương ứng trong QSF.

Không được:

- Bỏ sót choice set.
- Nhân đôi choice set.
- Tự thay đổi mức thuộc tính.
- Thay đổi thứ tự hoặc nội dung làm sai ý nghĩa kinh tế.
- Tự thêm phương án no-choice.

## 2. Hiển thị DCE

Các phương án hiển thị bằng tiếng Việt:

- A — Mua xe máy điện mới.
- B — Mua xe máy xăng mới.
- C — Tiếp tục sử dụng xe máy xăng hiện tại.

Yêu cầu:

- Trình bày rõ ràng các thuộc tính và mức thuộc tính.
- Đơn vị hiển thị chính xác.
- Chi phí vận hành thể hiện tỷ lệ so với C.
- Phân biệt đổi pin và sạc truyền thống.
- Hiển thị N/A đúng cách.
- Không tạo hiểu nhầm rằng N/A là giá trị bằng 0.
- Không chọn sẵn phương án mặc định.
- Mỗi task yêu cầu đúng một lựa chọn.
- Kiểm tra hiển thị trên desktop và mobile.

## 3. Phân bổ block

Tích hợp đúng cấu trúc block được R tạo ra.

Mỗi người trả lời chỉ được phân bổ vào một block.

Sử dụng Qualtrics Survey Flow và Randomizer hoặc cơ chế tương ứng phù hợp với thiết kế đã được kiểm định.

Kiểm tra:

- Không có người nhận nhiều block.
- Không có block bị bỏ qua.
- Không có choice set bị lặp hoặc thiếu.
- Phân bổ block có thể truy xuất trong dữ liệu xuất.

## 4. Câu hỏi sau DCE

Kích hoạt các câu hỏi sau DCE theo đúng thứ tự Word và chỉ sau khi người trả lời hoàn thành phần DCE.

## 5. File đầu ra

Tạo:

- `FTU_QUALTRICS_QSF_FINAL.qsf`
- `FTU_QUALTRICS_FINAL_CODEBOOK.csv`
- `FTU_DCE_QSF_PARITY_REPORT.md`
- `FTU_QUALTRICS_FINAL_VALIDATION.md`
- `FTU_QSF_FINAL_CHANGELOG.md`

---

# X. PHASE 6 — KIỂM ĐỊNH TOÀN BỘ HỆ THỐNG

Thực hiện audit độc lập, không chỉ dựa trên kết quả kiểm tra của chính script đã tạo file.

## 1. Kiểm định nội dung

- So sánh toàn bộ câu hỏi QSF với Word.
- Xác minh thứ tự.
- Xác minh phương án trả lời.
- Xác minh thang đo.
- Xác minh nội dung tiếng Việt.
- Kiểm tra nội dung bị thiếu, thừa hoặc thay đổi.
- Xác minh các câu hỏi sau DCE vẫn được bảo toàn.

## 2. Kiểm định DCE

- So sánh toàn bộ choice sets trong R và QSF.
- Xác minh mức thuộc tính.
- Xác minh phương án.
- Xác minh block.
- Xác minh số lượng task.
- Xác minh không trùng hoặc thiếu.
- Xác minh mã hóa và khả năng xuất dữ liệu.
- Xác minh các chỉ số D-efficient từ kết quả R.

## 3. Kiểm định logic

Kiểm tra từng đường đi của người trả lời:

- Không đồng ý tham gia.
- Không đủ tuổi.
- Không đáp ứng điều kiện sàng lọc.
- Nhóm chỉ sử dụng xe xăng.
- Nhóm sử dụng cả xe xăng và xe điện.
- Nhóm chỉ sử dụng xe điện.
- Các câu hỏi theo từng nhóm.
- Phân bổ DCE block.
- Hoàn thành DCE.
- Các câu hỏi sau DCE.
- Kết thúc khảo sát.

## 4. Kiểm định kỹ thuật

- JSON parse.
- QSF structural validation.
- QID uniqueness.
- Choice ID consistency.
- DataExportTag uniqueness.
- Reference integrity.
- Logic integrity.
- Unicode integrity.
- Matrix parity.
- DCE parity.
- Export codebook parity.

Nếu có thể, import thử vào Qualtrics bằng phương thức hợp lệ để kiểm tra khả năng tương thích. Không tuyên bố import thành công nếu chưa thực hiện.

Không publish, activate hoặc distribute survey.

## 5. Báo cáo cuối

Tạo:

`FTU_FINAL_PROJECT_AUDIT.md`

Mỗi hạng mục phải mang một trạng thái:

- PASS
- FAIL
- WARNING
- REQUIRES RESEARCHER INPUT
- NOT TESTED

Không được đánh dấu PASS cho hạng mục chưa thực sự kiểm tra.

Báo cáo phải chỉ rõ:

- Những gì đã hoàn thành.
- Những gì chưa hoàn thành.
- Những lỗi đã phát hiện và cách sửa.
- Những hạn chế còn tồn tại.
- Những quyết định cần người nghiên cứu xác nhận.
- Đường dẫn đến các file cuối cùng.

---

# XI. QUẢN LÝ LỖI VÀ CHẤT LƯỢNG

Khi phát hiện lỗi:

1. Xác định nguyên nhân gốc.
2. Sửa tại nguồn.
3. Chạy lại kiểm tra liên quan.
4. Kiểm tra hồi quy các phần bị ảnh hưởng.
5. Lặp lại cho đến khi đạt hoặc xác định được blocker thực sự.
6. Ghi lại lỗi và cách khắc phục trong changelog.

Không chỉ sửa triệu chứng.

Không được tự ý bỏ qua lỗi để hoàn thành nhanh.

Không thay đổi cấu trúc nghiên cứu chỉ để làm cho code chạy được.

Nếu package hoặc công cụ không hoạt động:

- Đọc tài liệu chính thức.
- Kiểm tra API thực tế.
- Thử phương án kỹ thuật tương đương.
- Đánh giá ảnh hưởng đến tính đúng đắn thống kê.
- Ghi lại lựa chọn.

---

# XII. SKILLS VÀ CÔNG CỤ

Trước khi triển khai:

1. Kiểm tra các Skills đang được cài đặt trong Antigravity.
2. Đọc hướng dẫn của những Skills có liên quan trực tiếp đến từng công việc.
3. Sử dụng Skills phù hợp cho phân tích, lập kế hoạch, triển khai, kiểm thử và audit nếu có.
4. Không giả định một Skill đã được cài đặt nếu chưa kiểm tra.
5. Không cài đặt công cụ hoặc plugin không cần thiết.
6. Ưu tiên R cho toàn bộ thiết kế và tối ưu D-efficient.
7. Sử dụng công cụ phù hợp để đọc Word và xây dựng QSF.
8. Lưu log các lệnh, phiên bản công cụ và kết quả kiểm tra quan trọng.

Không để việc sử dụng Skills thay thế cho kiểm định thực tế.

---

# XIII. QUY ĐỊNH QUẢN LÝ WORKSPACE

Workspace:

`D:\PROJECT\NKCH2ND\CHOICESET`

- Giữ nguyên cấu trúc thư mục hiện tại.
- Không tự ý đổi tên, di chuyển hoặc xóa file nguồn.
- Không khởi tạo Git repository.
- Không ghi đè file nguồn.
- Các bản sửa đổi phải được lưu thành file đầu ra riêng hoặc có bản sao an toàn.
- Không publish, activate hoặc phát hành khảo sát.
- Không tự ý thay đổi tài liệu nghiên cứu gốc.

Mọi đầu ra phải được đặt trong workspace và có tên rõ ràng.

---

# XIV. QUY TẮC TRAO ĐỔI VỚI NGƯỜI NGHIÊN CỨU

Chủ động thực hiện toàn bộ công việc.

Chỉ hỏi người dùng khi:

1. Không tìm được file nguồn bắt buộc.
2. Có mâu thuẫn giữa các nguồn mà không thể xác định nguồn đúng.
3. Thiếu dữ liệu làm ảnh hưởng đến khả năng nhận dạng hoặc tính hợp lệ của mô hình.
4. Cần quyết định thay đổi thuộc tính, mức thuộc tính hoặc giả định kinh tế.
5. Kết quả tối ưu không cho phép lựa chọn một cấu hình có cơ sở đủ mạnh.
6. Cần quyền hệ thống hoặc xác nhận cho thao tác có rủi ro.

Khi hỏi:

- Nêu chính xác vấn đề.
- Giải thích tại sao không thể tự quyết định.
- Đưa ra các phương án khả thi nếu có.
- Nêu hệ quả của từng phương án.
- Chỉ hỏi thông tin cần thiết.

Không hỏi lại những nội dung đã được xác nhận trong hợp đồng này.

Không yêu cầu người dùng duyệt từng thao tác kỹ thuật thông thường.

---

# XV. ĐIỀU KIỆN HOÀN THÀNH DỰ ÁN

Dự án chỉ được xem là hoàn thành khi có đủ:

1. Báo cáo audit nguồn.
2. Môi trường R được xác minh.
3. Code R có thể chạy lại.
4. Thiết kế D-efficient được tạo bằng R.
5. Báo cáo priors và mô hình.
6. Báo cáo tối ưu và blocking.
7. QSF mới được tạo trực tiếp từ Word.
8. Nội dung khảo sát hiển thị bằng tiếng Việt và khớp Word.
9. DCE được tích hợp chính xác từ kết quả R.
10. Codebook đầy đủ.
11. Báo cáo đối chiếu Word–QSF.
12. Báo cáo đối chiếu R–QSF.
13. Kiểm định logic và cấu trúc.
14. Báo cáo audit cuối cùng.

Nếu một hạng mục không thể hoàn thành vì thiếu quyền hoặc thiếu dữ liệu, phải ghi rõ trạng thái và lý do, không được giả vờ hoàn thành.

---

# XVI. CHANGE LOG

| Version | Date | Summary of Changes |
| :--- | :--- | :--- |
| `1.0.0` | `2026-11-15` | Khởi tạo Master Agent Contract cho dự án FTU D-Efficient DCE. |
| `1.2.0` | `2026-11-16` | Tích hợp Addendum Qualtrics Reference Artifacts. |
| `2.0.0` | `2026-11-16` | Hợp đồng toàn diện 6 Phases (Source Audit, R Environment, R Bayesian D-efficient DCE với mức thuộc tính xác nhận mới, Tạo mới QSF tiếng Việt trực tiếp từ Word `[SVNCKH 2027] BBH 291026(1).docx`, Tích hợp DCE vào QSF, Kiểm định toàn hệ thống). |
