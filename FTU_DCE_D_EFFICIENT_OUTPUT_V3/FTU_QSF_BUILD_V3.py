#!/usr/bin/env python3
"""
FTU_QSF_BUILD_V3.py — Reproducible Qualtrics QSF V3 Builder (Relative Paths)
Reads:  ./FTU_DCE_DESIGN_DISPLAY_V3.csv
        ../FTU_DCE_D_EFFICIENT_OUTPUT_V2/FTU_QUALTRICS_QSF_FINAL_V2.qsf
Writes: ./FTU_QUALTRICS_QSF_FINAL_V3.qsf
        ./FTU_QUALTRICS_FINAL_CODEBOOK_V3.csv
        ./FTU_WORD_TO_QID_MAP_V3.csv
"""
import copy
import csv
import html
import json
import pathlib

BASE_DIR = pathlib.Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data"
V2_QSF_PATH = BASE_DIR.parent / "FTU_DCE_D_EFFICIENT_OUTPUT_V2" / "FTU_QUALTRICS_QSF_FINAL_V2.qsf"
DISPLAY_V3_PATH = DATA_DIR / "FTU_DCE_DESIGN_DISPLAY_V3.csv"

qsf_v3 = json.loads(V2_QSF_PATH.read_text(encoding="utf-8"))
with open(DISPLAY_V3_PATH, encoding="utf-8") as f:
    disp_p1 = [r for r in csv.DictReader(f) if r["Scenario"] == "P1"]

assert len(disp_p1) == 36 * 3, f"Expected 108 P1 rows, got {len(disp_p1)}"

by_bq = {}
for r in disp_p1:
    by_bq.setdefault(int(r["blockID"]), {}).setdefault(int(r["qID"]), {})[r["alt"]] = r

qsf_v3["SurveyEntry"]["SurveyID"] = "SV_FTU_DCE_2026_FINAL_V3"
qsf_v3["SurveyEntry"]["SurveyName"] = "FTU - Khảo sát lựa chọn phương tiện tại Hà Nội (DCE P1 V3)"
qsf_v3["SurveyEntry"]["LastModified"] = "2026-11-16 17:30:00"

els = qsf_v3["SurveyElements"]
for e in els:
    e["SurveyID"] = "SV_FTU_DCE_2026_FINAL_V3"

sqs = {e["PrimaryAttribute"]: e["Payload"] for e in els if e["Element"] == "SQ"}
bl_el = next(e for e in els if e["Element"] == "BL")
fl_el = next(e for e in els if e["Element"] == "FL")
qc_el = next(e for e in els if e["Element"] == "QC")

# ------------------------------------------------------------------------------
# D1 & D2: Rebuild all 36 DCE questions from DISPLAY_V3 (hide internal SetID/BlockID)
# ------------------------------------------------------------------------------
block_to_qids = {b: [] for b in range(1, 7)}
for b in range(1, 7):
    bl_id = f"BL_FTU_01{b}" if b <= 5 else "BL_FTU_017"
    # Read exact QIDs from existing block
    for v in bl_el["Payload"].values():
        if v["ID"] == bl_id:
            block_to_qids[b] = [be["QuestionID"] for be in v["BlockElements"]]
            break

for b in range(1, 7):
    for q_idx, qid in enumerate(block_to_qids[b], 1):
        alts = by_bq[b][q_idx]
        rA, rB, rC = alts["A"], alts["B"], alts["C"]
        set_id = rA["SetID"]
        data_tag = f"DCE_{rA['DCE_SetKey']}"

        # Note: Cost_Display already contains "... (≈ ${e://Field/C_..._TEXT})" from DISPLAY_V3;
        # do NOT html-escape the Qualtrics pipe token itself (safe chars only).
        tbl_html = (
            f"<p><strong>Tình huống lựa chọn {q_idx} / 6</strong></p>"
            f"<p>Nếu chỉ có ba lựa chọn phương tiện dưới đây để sử dụng hàng ngày tại Hà Nội, Ông/Bà sẽ chọn phương án nào? "
            f"<em>(Chi phí xăng hiện tại của Ông/Bà: <strong>C = ${{e://Field/C_TEXT}}</strong>)</em></p>"
            "<div style='overflow-x:auto;'>"
            "<table style='width:100%;border-collapse:collapse;font-size:14px;' border='1' cellpadding='6'>"
            "<thead><tr style='background:#f2f4f7;text-align:left;'>"
            "<th>Thuộc tính</th>"
            "<th>A — Mua xe máy điện mới</th>"
            "<th>B — Mua xe máy xăng mới</th>"
            "<th>C — Tiếp tục sử dụng xe máy xăng hiện tại</th>"
            "</tr></thead><tbody>"
            f"<tr><td><strong>Giá mua ban đầu</strong></td><td>{html.escape(rA['Price_Display'])}</td><td>{html.escape(rB['Price_Display'])}</td><td>{html.escape(rC['Price_Display'])}</td></tr>"
            f"<tr><td><strong>Chi phí vận hành hàng tháng</strong></td><td>{rA['Cost_Display']}</td><td>{rB['Cost_Display']}</td><td>{rC['Cost_Display']}</td></tr>"
            f"<tr><td><strong>Quãng đường / lần nạp đầy</strong></td><td>{html.escape(rA['Range_Display'])}</td><td>{html.escape(rB['Range_Display'])}</td><td>{html.escape(rC['Range_Display'])}</td></tr>"
            f"<tr><td><strong>Hình thức &amp; thời gian nạp</strong></td><td>{html.escape(rA['Energy_Display'])}</td><td>{html.escape(rB['Energy_Display'])}</td><td>{html.escape(rC['Energy_Display'])}</td></tr>"
            f"<tr><td><strong>Quy định lưu thông LEZ</strong></td><td>{html.escape(rA['LEZ_Display'])}</td><td>{html.escape(rB['LEZ_Display'])}</td><td>{html.escape(rC['LEZ_Display'])}</td></tr>"
            "</tbody></table></div>"
            "<p style='font-size:12px;color:#555;'><em>(Số tiền ước tính theo mức giữa của khoảng Ông/Bà đã chọn.)</em></p>"
        )

        p = sqs[qid]
        assert p["DataExportTag"] == data_tag, f"Tag mismatch: {p['DataExportTag']} vs {data_tag}"
        p["QuestionText"] = tbl_html
        p["QuestionDescription"] = f"DCE P1 Bộ {b} Câu {q_idx} (Set {set_id})"

# ------------------------------------------------------------------------------
# D3: Add DisplayLogic to QID78 (POST_STATUSQUO_REASON) — OR over 6 blocks,
#     each block = AND of 6 questions selecting Choice 3 (C)
# ------------------------------------------------------------------------------
dl_78 = {"Type": "BooleanExpression", "inPage": False}
for b_idx, b in enumerate(range(1, 7)):
    block_cond = {"Type": "If"}
    if b_idx > 0:
        block_cond["Conjuction"] = "OR"
    for q_idx, qid in enumerate(block_to_qids[b]):
        expr = {
            "LogicType": "Question",
            "QuestionID": qid,
            "QuestionIsInLoop": "no",
            "ChoiceLocator": f"q://{qid}/SelectableChoice/3",
            "Operator": "Selected",
            "QuestionIDFromLocator": qid,
            "LeftOperand": f"q://{qid}/SelectableChoice/3",
            "Type": "Expression",
        }
        if q_idx > 0:
            expr["Conjuction"] = "AND"
        block_cond[str(q_idx)] = expr
    dl_78[str(b_idx)] = block_cond

sqs["QID78"]["DisplayLogic"] = dl_78

# ------------------------------------------------------------------------------
# D1: Precompute Embedded Data fields C_A10_TEXT..C_C100_TEXT (rounded to 1,000 VND)
# ------------------------------------------------------------------------------
def fmt_vnd_k(val):
    rounded = int(round(val / 1000.0) * 1000)
    return f"khoảng {rounded:,}".replace(",", ".") + " đồng/tháng"

c_branches_spec = [
    ("1", "Dưới 150.000 VNĐ/tháng", 75000),
    ("2", "Từ 150.000 đến dưới 300.000 VNĐ/tháng", 225000),
    ("3", "Từ 300.000 đến dưới 500.000 VNĐ/tháng", 400000),
    ("4", "Từ 500.000 đến dưới 800.000 VNĐ/tháng", 650000),
    ("5", "Từ 800.000 VNĐ trở lên", 900000),  # B4 assumption documented in CODEBOOK_V3
]
ratio_fields = [
    ("C_A10_TEXT", 0.10),
    ("C_A35_TEXT", 0.35),
    ("C_A65_TEXT", 0.65),
    ("C_B70_TEXT", 0.70),
    ("C_B75_TEXT", 0.75),
    ("C_B80_TEXT", 0.80),
    ("C_C100_TEXT", 1.00),
]

flow = fl_el["Payload"]["Flow"]
# Declare all new EmbeddedData fields at top of flow
flow[0]["EmbeddedData"] = [
    {"Description": "DCE_Scenario", "Type": "Custom", "Field": "DCE_Scenario", "VariableType": "String", "Value": "P1_V3"},
    {"Description": "DCE_Design_Seed", "Type": "Custom", "Field": "DCE_Design_Seed", "VariableType": "String", "Value": "20261115"},
    {"Description": "C_TEXT", "Type": "Custom", "Field": "C_TEXT", "VariableType": "String", "Value": ""},
    {"Description": "C_MID", "Type": "Custom", "Field": "C_MID", "VariableType": "Number", "Value": ""},
] + [
    {"Description": f, "Type": "Custom", "Field": f, "VariableType": "String", "Value": ""}
    for f, _ in ratio_fields
]

# Populate all 7 ratio fields in each QID23 branch
for node in flow:
    desc = node.get("Description", "")
    if node.get("Type") == "Branch" and desc.startswith("Set C_TEXT from QID23 choice "):
        cid = desc.split()[-1]
        _, ctxt, cmid = next(x for x in c_branches_spec if x[0] == cid)
        node["Flow"][0]["EmbeddedData"] = [
            {"Description": "C_TEXT", "Type": "Custom", "Field": "C_TEXT", "VariableType": "String", "Value": ctxt},
            {"Description": "C_MID", "Type": "Custom", "Field": "C_MID", "VariableType": "Number", "Value": str(cmid)},
        ] + [
            {"Description": f, "Type": "Custom", "Field": f, "VariableType": "String", "Value": fmt_vnd_k(cmid * r)}
            for f, r in ratio_fields
        ]

qc_el["SecondaryAttribute"] = str(len(sqs))
out_qsf = DATA_DIR / "FTU_QUALTRICS_QSF_FINAL_V3.qsf"
out_qsf.write_text(json.dumps(qsf_v3, ensure_ascii=False, indent=2), encoding="utf-8")

# E2: Export CODEBOOK_V3 & WORD_TO_QID_MAP_V3 from QSF_V3
all_sqs = sorted(sqs.values(), key=lambda x: int(x["QuestionID"].replace("QID", "")))
with open(DATA_DIR / "FTU_QUALTRICS_FINAL_CODEBOOK_V3.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["QSF_Version", "QID", "DataExportTag", "QuestionType", "Selector", "N_Choices", "QuestionText_Preview"])
    for s in all_sqs:
        w.writerow(["V3", s["QuestionID"], s["DataExportTag"], s["QuestionType"], s.get("Selector", ""), len(s.get("Choices", {})), s["QuestionText"][:120]])

with open(DATA_DIR / "FTU_WORD_TO_QID_MAP_V3.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["QSF_Version", "QID", "DataExportTag", "Source_Type", "Routing_Group", "QuestionText_Preview"])
    for s in all_sqs:
        tag = s["DataExportTag"]
        src = "DCE_V3_P1" if tag.startswith("DCE_P1_") else "FORM.docx"
        grp = "C2=1 or C2=2 (DCE)" if tag.startswith(("DCE_P1_", "IV_", "POST_")) else "All / Branched per Word"
        w.writerow(["V3", s["QuestionID"], tag, src, grp, s["QuestionText"][:120]])

print("FTU_QSF_BUILD_V3.py completed successfully. Total SQ:", len(all_sqs))
