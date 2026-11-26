#!/usr/bin/env python3
"""
validate_qsf_fixed.py — Independent Structural, Reference, Content-Parity & DCE-Parity Validator
"""
import csv
import hashlib
import html
import json
import pathlib
import re

BASE_DIR = pathlib.Path(__file__).resolve().parent
ORIG_QSF = BASE_DIR / "output" / "FTU_QUALTRICS_QSF_FINAL.qsf"
FIXED_QSF = BASE_DIR / "output" / "FTU_QUALTRICS_QSF_FINAL_FIXED.qsf"
DISPLAY_CSV = BASE_DIR / "output" / "FTU_DCE_DESIGN_DISPLAY.csv"

orig = json.loads(ORIG_QSF.read_text(encoding="utf-8"))
fixed = json.loads(FIXED_QSF.read_text(encoding="utf-8"))

# 1. Structural & Metadata checks
se = fixed["SurveyEntry"]
for req_k in ["SurveyID", "SurveyName", "SurveyOwnerID", "SurveyBrandID", "SurveyLanguage",
              "SurveyActiveResponseSet", "LastAccessed", "LastActivated", "Deleted"]:
    assert req_k in se, f"Missing SurveyEntry.{req_k}"
assert se["SurveyLanguage"] == "VI"
assert re.match(r"^SV_[A-Za-z0-9]{15}$", se["SurveyID"]), f"Bad SurveyID format: {se['SurveyID']}"

els = fixed["SurveyElements"]
sv_ids = {e["SurveyID"] for e in els}
assert sv_ids == {se["SurveyID"]}, f"Inconsistent SurveyID in SurveyElements: {sv_ids}"

el_types = [e["Element"] for e in els]
for req_el in ["BL", "FL", "SO", "QC", "RS", "SCO", "STAT", "PROJ"]:
    assert el_types.count(req_el) == 1, f"Expected 1 {req_el}, found {el_types.count(req_el)}"

rs_el = next(e for e in els if e["Element"] == "RS")
assert rs_el["PrimaryAttribute"] == se["SurveyActiveResponseSet"], "Dangling SurveyActiveResponseSet!"

# 2. Block & Flow checks
bl_p = next(e["Payload"] for e in els if e["Element"] == "BL")
bl_objs = list(bl_p.values()) if isinstance(bl_p, dict) else bl_p
bl_types = [b["Type"] for b in bl_objs]
assert bl_types.count("Default") == 1, "Must have exactly 1 Default block"
assert all(re.match(r"^BL_[A-Za-z0-9]{15}$", b["ID"]) for b in bl_objs), "Invalid BL ID format"

fl_p = next(e["Payload"] for e in els if e["Element"] == "FL")
assert fl_p["FlowID"] == "FL_1", f"Root FlowID must be FL_1, got {fl_p['FlowID']}"

flow_ids = ["FL_1"]
flow_bl_refs = []
def walk_flow(nodes):
    for n in nodes:
        flow_ids.append(n["FlowID"])
        if n.get("Type") in ("Block", "Standard") and "ID" in n:
            flow_bl_refs.append(n["ID"])
        if "Flow" in n:
            walk_flow(n["Flow"])
walk_flow(fl_p["Flow"])
assert len(flow_ids) == len(set(flow_ids)), "Duplicate FlowIDs found!"
bl_ids_set = {b["ID"] for b in bl_objs}
assert all(r in bl_ids_set for r in flow_bl_refs), "Dangling Block ID in Survey Flow!"

# 3. SO & SQ checks
so_p = next(e["Payload"] for e in els if e["Element"] == "SO")
for k in ["ValidationMessage", "SkinLibrary", "SkinType", "Skin", "NewScoring", "SurveyMetaDescription"]:
    assert k in so_p, f"Missing SO.{k}"
assert so_p["SurveyLanguage"] == "VI"

sqs_fixed = {e["PrimaryAttribute"]: e["Payload"] for e in els if e["Element"] == "SQ"}
assert len(sqs_fixed) == 79
bl_qids = [be["QuestionID"] for b in bl_objs for be in b.get("BlockElements", [])]
assert set(bl_qids) == set(sqs_fixed.keys()) and len(bl_qids) == 79, "Orphaned or duplicate QID in blocks!"

for qid, p in sqs_fixed.items():
    assert "DataVisibility" in p, f"{qid} missing DataVisibility"
    assert "GradingData" in p, f"{qid} missing GradingData"
    if p["QuestionType"] == "MC":
        assert p["NextChoiceId"] == len(p["Choices"]) + 1
    elif p["QuestionType"] == "Matrix":
        assert p["NextChoiceId"] == len(p["Choices"]) + 1
        assert p["NextAnswerId"] == len(p["Answers"]) + 1
        assert isinstance(p["ChoiceDataExportTags"], dict)

# 4. Content Parity Hash (Before vs After Fix)
def canonical_sq_hash(qsf_obj):
    sqs = sorted([e["Payload"] for e in qsf_obj["SurveyElements"] if e["Element"] == "SQ"],
                 key=lambda x: int(x["QuestionID"].replace("QID", "")))
    core = []
    for s in sqs:
        core.append({
            "QuestionID": s["QuestionID"],
            "DataExportTag": s["DataExportTag"],
            "QuestionType": s["QuestionType"],
            "QuestionText": s["QuestionText"],
            "Choices": s.get("Choices"),
            "ChoiceOrder": s.get("ChoiceOrder"),
            "Answers": s.get("Answers"),
            "AnswerOrder": s.get("AnswerOrder"),
            "Validation": s.get("Validation"),
            "DisplayLogic": s.get("DisplayLogic"),
        })
    return hashlib.sha256(json.dumps(core, sort_keys=True, ensure_ascii=False).encode("utf-8")).hexdigest()

h_orig = canonical_sq_hash(orig)
h_fixed = canonical_sq_hash(fixed)
assert h_orig == h_fixed, "Content parity SHA-256 mismatch!"

# 5. DCE Parity against DISPLAY.csv (P1)
with open(DISPLAY_CSV, encoding="utf-8") as f:
    disp = [r for r in csv.DictReader(f) if r["Scenario"] == "P1"]
by_bq = {(int(r["blockID"]), int(r["qID"]), r["alt"]): r for r in disp}
dce_sqs = {p["DataExportTag"]: p for p in sqs_fixed.values() if p["DataExportTag"].startswith("DCE_P1_")}
assert len(dce_sqs) == 30
for b in range(1, 6):
    for q in range(1, 7):
        tag = f"DCE_P1_B{b}_Q{q}"
        qt = dce_sqs[tag]["QuestionText"]
        for alt in ["A", "B", "C"]:
            row = by_bq[(b, q, alt)]
            for col in ["Price_Display", "Cost_Display", "Range_Display", "Energy_Display", "LEZ_Display"]:
                assert html.escape(row[col]) in qt, f"DCE parity mismatch: {tag} {alt} {col}"

print(f"ALL VALIDATIONS PASSED | Elements=87 | SQ=79 | ContentSHA256={h_fixed[:16]}... | DCE_Parity=30/30")
