#!/usr/bin/env python3
"""
audit_and_fix_v3_qsf.py — Deterministic Repair & Regression Validator for FTU V3 QSF
Input:  ../FTU_QUALTRICS_QSF_FINAL_V3_FIXED.qsf (read-only, SHA-256 verified)
Output: ../FTU_QUALTRICS_QSF_FINAL_V3_AUDITED.qsf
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
IN_QSF = DATA_DIR / "FTU_QUALTRICS_QSF_FINAL_V3_FIXED.qsf"
OUT_QSF = DATA_DIR / "FTU_QUALTRICS_QSF_FINAL_V3_AUDITED.qsf"
DISPLAY_V3 = DATA_DIR / "FTU_DCE_DESIGN_DISPLAY_V3.csv"

EXPECTED_IN_SHA256 = "BAC3E12CD2A305EC32C7E910FB691EABEC33CD87201E598BF52A8945BBEF7C08"
raw_in = IN_QSF.read_bytes()
in_sha256 = hashlib.sha256(raw_in).hexdigest().upper()
assert in_sha256 == EXPECTED_IN_SHA256, f"Input SHA256 mismatch: {in_sha256}"

orig = json.loads(raw_in.decode("utf-8"))
qsf = copy.deepcopy(orig)
els = qsf["SurveyElements"]

# ------------------------------------------------------------------------------
# FIX 1: Convert BL.Payload from dict {"0": ..., "1": ...} to true JSON Array [...]
# ------------------------------------------------------------------------------
bl_el = next(e for e in els if e["Element"] == "BL")
assert isinstance(bl_el["Payload"], dict), "Expected dict before fix"
bl_array = [bl_el["Payload"][k] for k in sorted(bl_el["Payload"].keys(), key=lambda x: int(x))]
bl_el["Payload"] = bl_array

# ------------------------------------------------------------------------------
# FIX 2: Scope QID23 EmbeddedData branches inside FL_12 (C2=1 OR C2=2) & renumber FL_1..FL_42
# ------------------------------------------------------------------------------
fl_el = next(e for e in els if e["Element"] == "FL")
old_flow = fl_el["Payload"]["Flow"]

new_flow = []
q23_branches = []
for node in old_flow:
    if node.get("Type") == "Branch" and node.get("Description", "").startswith("Set C_TEXT from QID23 choice "):
        q23_branches.append(node)
    else:
        new_flow.append(node)

# Insert q23_branches inside the C2=1 OR C2=2 -> Phần II.1 branch right after BL_1FtuBlk00000004
inserted = False
for node in new_flow:
    if node.get("Type") == "Branch" and any(ch.get("ID") == "BL_1FtuBlk00000004" for ch in node.get("Flow", [])):
        node["Flow"].extend(q23_branches)
        inserted = True
        break
assert inserted and len(q23_branches) == 5, "Failed to scope QID23 branches inside C2=1|2 branch"

fl_c = 1
def next_fl():
    global fl_c
    fl_c += 1
    return f"FL_{fl_c}"

def renumber_flow(nodes):
    for n in nodes:
        n["FlowID"] = next_fl()
        if "Flow" in n:
            renumber_flow(n["Flow"])

fl_el["Payload"]["FlowID"] = "FL_1"
fl_el["Payload"]["Flow"] = new_flow
renumber_flow(fl_el["Payload"]["Flow"])
fl_el["Payload"]["Properties"] = {"Count": fl_c}

# ------------------------------------------------------------------------------
# FIX 3: PL intentionally omitted (verified optional brand metadata)
# ------------------------------------------------------------------------------
assert not any(e["Element"] == "PL" for e in els)

OUT_QSF.write_text(json.dumps(qsf, ensure_ascii=False, indent=2), encoding="utf-8")
out_sha256 = hashlib.sha256(OUT_QSF.read_bytes()).hexdigest().upper()

# ------------------------------------------------------------------------------
# INDEPENDENT REGRESSION & VALIDATION SUITE
# ------------------------------------------------------------------------------
aud = json.loads(OUT_QSF.read_text(encoding="utf-8"))
a_els = aud["SurveyElements"]
a_bl = next(e["Payload"] for e in a_els if e["Element"] == "BL")
a_fl = next(e["Payload"] for e in a_els if e["Element"] == "FL")
a_sqs = {e["PrimaryAttribute"]: e["Payload"] for e in a_els if e["Element"] == "SQ"}

# 1. BL.Payload type & preservation
assert isinstance(a_bl, list), "BL.Payload must be a JSON Array (list)!"
assert len(a_bl) == 18, f"Expected 18 blocks, got {len(a_bl)}"
assert [b["Type"] for b in a_bl].count("Default") == 1
assert [b["Type"] for b in a_bl].count("Trash") == 1
assert [b["Type"] for b in a_bl].count("Standard") == 16

orig_bl_list = [orig["SurveyElements"][0]["Payload"][k] for k in sorted(orig["SurveyElements"][0]["Payload"].keys(), key=lambda x: int(x))]
assert [(b["ID"], b["Type"], b["BlockElements"]) for b in a_bl] == [(b["ID"], b["Type"], b["BlockElements"]) for b in orig_bl_list]

# 2. Questions & Assignments
assert len(a_sqs) == 85
assigned_qids = [be["QuestionID"] for b in a_bl for be in b.get("BlockElements", [])]
assert len(assigned_qids) == 85 and set(assigned_qids) == set(a_sqs.keys()), "Unassigned or duplicate QIDs!"

# 3. FlowID uniqueness, Block refs, Randomizer
fids = ["FL_1"]
fl_bl_refs = []
randomizers = []
def check_flow(nodes):
    for n in nodes:
        fids.append(n["FlowID"])
        if n.get("Type") in ("Block", "Standard") and "ID" in n:
            fl_bl_refs.append(n["ID"])
        if n.get("Type") == "BlockRandomizer":
            randomizers.append(n)
        if "Flow" in n:
            check_flow(n["Flow"])
check_flow(a_fl["Flow"])
assert len(fids) == len(set(fids)) == 42
bl_ids = {b["ID"] for b in a_bl}
assert all(r in bl_ids for r in fl_bl_refs)
assert len(randomizers) == 1
assert randomizers[0]["SubSet"] == 1 and randomizers[0]["EvenPresentation"] is True
assert len(randomizers[0]["Flow"]) == 6

# 4. Canonical Content SHA-256 Parity
def sq_hash(obj):
    s = sorted([e["Payload"] for e in obj["SurveyElements"] if e["Element"] == "SQ"],
               key=lambda x: int(x["QuestionID"].replace("QID", "")))
    core = [{k: x.get(k) for k in ("QuestionID", "DataExportTag", "QuestionType", "QuestionText",
                                   "Choices", "ChoiceOrder", "Answers", "AnswerOrder", "Validation", "DisplayLogic")} for x in s]
    return hashlib.sha256(json.dumps(core, sort_keys=True, ensure_ascii=False).encode("utf-8")).hexdigest().upper()

h_orig_sq = sq_hash(orig)
h_aud_sq = sq_hash(aud)
assert h_orig_sq == h_aud_sq, "SQ content parity mismatch!"

# 5. DCE Parity against DISPLAY_V3.csv (36 sets)
with open(DISPLAY_V3, encoding="utf-8") as f:
    disp = [r for r in csv.DictReader(f) if r["Scenario"] == "P1"]
by_bq = {(int(r["blockID"]), int(r["qID"]), r["alt"]): r for r in disp}
dce_sqs = {p["DataExportTag"]: p for p in a_sqs.values() if p["DataExportTag"].startswith("DCE_P1_")}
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

print(f"IN_SHA256 ={in_sha256}")
print(f"OUT_SHA256={out_sha256}")
print(f"SQ_PARITY_SHA256={h_aud_sq} (MATCH={h_orig_sq == h_aud_sq})")
print("REGRESSION PASS: 85 SQs | 18 BLs (list) | 1 Randomizer (6 blocks) | 36 DCE | 0 unassigned QIDs | 42 FlowIDs")
