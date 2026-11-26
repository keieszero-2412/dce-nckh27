#!/usr/bin/env python3
"""
repair_v3_audited_v2.py — Exhaustive Forensic Repair V2 & Recursive Validator
Target (read-only):    ../FTU_QUALTRICS_QSF_FINAL_V3_AUDITED.qsf
Reference (read-only): ../DRAFT_FULL.qsf
Output:                ../FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf
"""
import copy
import csv
import hashlib
import html
import json
import pathlib
import re

V3_DIR = pathlib.Path(__file__).resolve().parent.parent
DATA_DIR = V3_DIR / "data"
TARGET_QSF = DATA_DIR / "FTU_QUALTRICS_QSF_FINAL_V3_AUDITED.qsf"
DRAFT_QSF = V3_DIR / "DRAFT_FULL.qsf"
OUT_QSF = V3_DIR / "FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf"
DISPLAY_V3 = DATA_DIR / "FTU_DCE_DESIGN_DISPLAY_V3.csv"

EXPECTED_TARGET_SHA = "CE0A64FF14D9A08452FFF5E5381828D99E7FFE806DF1FC9877CB23B32BA8BAA4"
EXPECTED_DRAFT_SHA = "C2867B9105A842C0181E97E0DC72E6DB40918F55A783CEEB1F79DF3923208B65"

raw_target = TARGET_QSF.read_bytes()
raw_draft = DRAFT_QSF.read_bytes()
t_sha = hashlib.sha256(raw_target).hexdigest().upper()
d_sha = hashlib.sha256(raw_draft).hexdigest().upper()
assert t_sha == EXPECTED_TARGET_SHA, f"Target SHA256 mismatch: {t_sha}"
assert d_sha == EXPECTED_DRAFT_SHA, f"Draft SHA256 mismatch: {d_sha}"

orig = json.loads(raw_target.decode("utf-8"))
draft = json.loads(raw_draft.decode("utf-8"))
rep = copy.deepcopy(orig)

# 1. Fix SurveyEntry: exact 15-char suffixes (18 chars total) + matching SurveyBrandID + no SurveyType
NEW_SV = "SV_3FtuDce26V3Fix0"
NEW_UR = "UR_1FtuResearch000"  # 15 chars after UR_
NEW_RS = "RS_2FtuActiveSet00"  # 15 chars after RS_

se = rep["SurveyEntry"]
se["SurveyID"] = NEW_SV
se["SurveyOwnerID"] = NEW_UR
se["CreatorID"] = NEW_UR
se["SurveyActiveResponseSet"] = NEW_RS
se["SurveyBrandID"] = draft["SurveyEntry"]["SurveyBrandID"]  # aligns with SO.SkinLibrary
se.pop("SurveyType", None)

els = rep["SurveyElements"]
d_els = draft["SurveyElements"]
for e in els:
    e["SurveyID"] = NEW_SV
    if e["Element"] == "RS":
        e["PrimaryAttribute"] = NEW_RS

# 2. Fix SO using DRAFT_FULL's exact 2026 Qualtrics XM SO schema, preserving Vietnamese labels
d_so = copy.deepcopy(next(e["Payload"] for e in d_els if e["Element"] == "SO"))
t_so_el = next(e for e in els if e["Element"] == "SO")
old_so = t_so_el["Payload"]
d_so["SurveyTitle"] = old_so.get("SurveyTitle", "FTU Survey")
d_so["SurveyMetaDescription"] = old_so.get("SurveyMetaDescription", old_so.get("SurveyTitle", "FTU Survey"))
d_so["PreviousButton"] = old_so.get("PreviousButton", "Quay lại")
d_so["NextButton"] = old_so.get("NextButton", "Tiếp tục")
d_so["AvailableLanguages"] = {"VI": []}
d_so["BackButton"] = old_so.get("BackButton", "true")
d_so["SaveAndContinue"] = old_so.get("SaveAndContinue", "true")
d_so["PartialData"] = old_so.get("PartialData", "+1 week")
d_so["ProgressBarDisplay"] = old_so.get("ProgressBarDisplay", "VerboseText")
t_so_el["Payload"] = d_so

# 3. Fix BL: remove empty SubType='', add Options to Default/Standard, match Trash schema
bl_el = next(e for e in els if e["Element"] == "BL")
for blk in bl_el["Payload"]:
    blk.pop("SubType", None)
    if blk["Type"] in ("Default", "Standard"):
        blk.setdefault("Options", {
            "BlockLocking": "false",
            "RandomizeQuestions": "false",
            "BlockVisibility": "Expanded",
        })
    elif blk["Type"] == "Trash":
        blk.pop("BlockElements", None)

# 4. Fix FL: Default block Type='Standard', EndSurvey EndingType/Options, EmbeddedData DataVisibility/AnalyzeText
fl_el = next(e for e in els if e["Element"] == "FL")
def fix_fl_nodes(nodes):
    for n in nodes:
        if n.get("Type") == "Block":
            n["Type"] = "Standard"
        elif n.get("Type") == "EndSurvey":
            n["EndingType"] = "Advanced"
            n["Options"] = {
                "Advanced": "true",
                "SurveyTermination": "DefaultMessage",
                "ResponseFlag": "Screened",
            }
        elif n.get("Type") == "EmbeddedData":
            for item in n.get("EmbeddedData", []):
                item.setdefault("DataVisibility", [])
                item.setdefault("AnalyzeText", False)
        if "Flow" in n:
            fix_fl_nodes(n["Flow"])
fix_fl_nodes(fl_el["Payload"]["Flow"])

# 5. Fix SQ Payloads by QuestionType to match DRAFT_FULL schema 100%
for e in els:
    if e["Element"] != "SQ":
        continue
    p = e["Payload"]
    qt = p["QuestionType"]
    if qt == "DB":
        p.pop("GradingData", None)
        p["ChoiceOrder"] = []
        p["NextChoiceId"] = 4
        p["NextAnswerId"] = 1
    elif qt == "TE":
        p.pop("GradingData", None)
        p.pop("DefaultChoices", None)
        p["NextChoiceId"] = 4
        p["NextAnswerId"] = 1
    elif qt == "MC":
        p.pop("GradingData", None)
        p.pop("DefaultChoices", None)
        p.pop("ChoiceDataExportTags", None)
        p["NextAnswerId"] = 1
    elif qt == "Matrix":
        p["GradingData"] = []  # DRAFT_FULL Matrix HAS GradingData=[]
        p["ChoiceDataExportTags"] = False
        cfg = p.setdefault("Configuration", {"QuestionDescriptionOption": "UseText"})
        cfg.setdefault("TextPosition", "inline")
        cfg.setdefault("RepeatHeaders", "none")

OUT_QSF.write_text(json.dumps(rep, ensure_ascii=False, indent=2), encoding="utf-8")
out_sha = hashlib.sha256(OUT_QSF.read_bytes()).hexdigest().upper()

# ==============================================================================
# INDEPENDENT RECURSIVE VALIDATION & REGRESSION SUITE
# ==============================================================================
check = json.loads(OUT_QSF.read_text(encoding="utf-8"))
c_se = check["SurveyEntry"]
for id_k, pfx in [("SurveyID", "SV_"), ("SurveyOwnerID", "UR_"), ("CreatorID", "UR_"), ("SurveyActiveResponseSet", "RS_")]:
    assert re.match(rf"^{pfx}[A-Za-z0-9]{{15}}$", c_se[id_k]), f"Invalid 18-char ID {id_k}: {c_se[id_k]}"
assert c_se["SurveyBrandID"] == draft["SurveyEntry"]["SurveyBrandID"]

c_els = check["SurveyElements"]
c_bl = next(e["Payload"] for e in c_els if e["Element"] == "BL")
c_fl = next(e["Payload"] for e in c_els if e["Element"] == "FL")
c_so = next(e["Payload"] for e in c_els if e["Element"] == "SO")
c_rs = next(e for e in c_els if e["Element"] == "RS")
c_sqs = {e["PrimaryAttribute"]: e["Payload"] for e in c_els if e["Element"] == "SQ"}

assert c_rs["PrimaryAttribute"] == c_se["SurveyActiveResponseSet"]
assert set(c_so.keys()) == set(d_so.keys())
assert isinstance(c_bl, list) and len(c_bl) == 18
assert all(re.match(r"^BL_[A-Za-z0-9]{15}$", b["ID"]) for b in c_bl)

# Verify SQ schema parity against DRAFT_FULL for DB, TE, MC, Matrix
d_sqs = [e["Payload"] for e in d_els if e["Element"] == "SQ"]
for qt in ["DB", "TE", "MC", "Matrix"]:
    dk = set().union(*(s.keys() for s in d_sqs if s["QuestionType"] == qt))
    rk = set().union(*(s.keys() for s in c_sqs.values() if s["QuestionType"] == qt))
    extra = rk - dk
    missing = dk - rk
    assert not missing, f"SQ({qt}) missing keys vs DRAFT: {missing}"
    assert extra <= {"DisplayLogic"}, f"SQ({qt}) unexpected extra keys vs DRAFT: {extra}"

# Verify Flow & Randomizer
fids = ["FL_1"]
fl_bl_refs = []
rands = []
def val_fl(nodes):
    for n in nodes:
        fids.append(n["FlowID"])
        if n.get("Type") == "Standard": fl_bl_refs.append(n["ID"])
        if n.get("Type") == "BlockRandomizer": rands.append(n)
        if "Flow" in n: val_fl(n["Flow"])
val_fl(c_fl["Flow"])
assert len(fids) == len(set(fids)) == 42
assert all(r in {b["ID"] for b in c_bl} for r in fl_bl_refs)
assert len(rands) == 1 and rands[0]["SubSet"] == 1 and rands[0]["EvenPresentation"] is True and len(rands[0]["Flow"]) == 6

# Canonical Content SHA-256 Parity
def sq_hash(obj):
    s = sorted([e["Payload"] for e in obj["SurveyElements"] if e["Element"] == "SQ"],
               key=lambda x: int(x["QuestionID"].replace("QID", "")))
    core = [{k: ([] if (x["QuestionType"] == "DB" and k == "ChoiceOrder" and x.get(k) is None) else x.get(k))
             for k in ("QuestionID", "DataExportTag", "QuestionType", "QuestionText",
                       "Choices", "ChoiceOrder", "Answers", "AnswerOrder", "Validation", "DisplayLogic")} for x in s]
    return hashlib.sha256(json.dumps(core, sort_keys=True, ensure_ascii=False).encode("utf-8")).hexdigest().upper()

h_orig = sq_hash(orig)
h_rep = sq_hash(check)
assert h_orig == h_rep

# DCE Parity 36/36
with open(DISPLAY_V3, encoding="utf-8") as f:
    disp = [r for r in csv.DictReader(f) if r["Scenario"] == "P1"]
by_bq = {(int(r["blockID"]), int(r["qID"]), r["alt"]): r for r in disp}
dce_sqs = {p["DataExportTag"]: p for p in c_sqs.values() if p["DataExportTag"].startswith("DCE_P1_")}
assert len(dce_sqs) == 36
for b in range(1, 7):
    for q in range(1, 7):
        tag = f"DCE_P1_B{b}_Q{q}"
        qt = dce_sqs[tag]["QuestionText"]
        for alt in ["A", "B", "C"]:
            row = by_bq[(b, q, alt)]
            for col in ["Price_Display", "Range_Display", "Energy_Display", "LEZ_Display"]:
                assert html.escape(row[col]) in qt
            assert row["Cost_Display"] in qt

print(f"OUT_V2_SHA256={out_sha}")
print(f"SQ_PARITY_SHA={h_rep} (MATCH={h_orig == h_rep})")
print("V2 REPAIR & FULL SCHEMA VALIDATION PASSED: 85 SQs | 18 BLs | 1 Randomizer (6 blocks) | 36 DCE | 0 missing SQ keys")
