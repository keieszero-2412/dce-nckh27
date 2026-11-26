#!/usr/bin/env python3
"""
fix_qsf_import.py — Forensic Fix for Qualtrics QSF Import Failure
Reads:  ./output/FTU_QUALTRICS_QSF_FINAL.qsf
Writes: ./output/FTU_QUALTRICS_QSF_FINAL_FIXED.qsf
Zero changes to questionnaire text, DCE design, QIDs, DataExportTags, or logic.
"""
import copy
import json
import pathlib

BASE_DIR = pathlib.Path(__file__).resolve().parent
IN_QSF = BASE_DIR / "output" / "FTU_QUALTRICS_QSF_FINAL.qsf"
OUT_QSF = BASE_DIR / "output" / "FTU_QUALTRICS_QSF_FINAL_FIXED.qsf"

qsf = json.loads(IN_QSF.read_text(encoding="utf-8"))

# Deterministic 15-char Qualtrics-style IDs
NEW_SV_ID = "SV_3FtuDce26Final0"
NEW_UR_ID = "UR_1FtuResearch00"
NEW_RS_ID = "RS_2FtuActiveSet0"

BL_MAP = {f"BL_FTU_{i:03d}": f"BL_1FtuBlk00000{i:03d}" for i in range(1, 17)}
BL_MAP["BL_TRASH"] = "BL_9FtuTrash000000"

# 1. Fix SurveyEntry (A, F)
se = qsf["SurveyEntry"]
se["SurveyID"] = NEW_SV_ID
se["SurveyOwnerID"] = NEW_UR_ID
se["CreatorID"] = NEW_UR_ID
se["SurveyBrandID"] = "qualtrics"
se["SurveyActiveResponseSet"] = NEW_RS_ID
se.setdefault("LastAccessed", "0000-00-00 00:00:00")
se.setdefault("LastActivated", "0000-00-00 00:00:00")
se.setdefault("Deleted", None)

els = qsf["SurveyElements"]
for e in els:
    e["SurveyID"] = NEW_SV_ID

# 2. Fix BL (C): First block BL_FTU_001 -> Type="Default"; others "Standard"; Trash stays "Trash"
bl_el = next(e for e in els if e["Element"] == "BL")
bl_list = []
for k in sorted(bl_el["Payload"].keys(), key=lambda x: int(x)):
    blk = copy.deepcopy(bl_el["Payload"][k])
    old_id = blk["ID"]
    blk["ID"] = BL_MAP[old_id]
    if old_id == "BL_FTU_001":
        blk["Type"] = "Default"
    bl_list.append(blk)
# Qualtrics accepts dict keyed "0","1",... or list; keep dict keyed "0","1",... matching original structure
bl_el["Payload"] = {str(i): blk for i, blk in enumerate(bl_list)}

# 3. Fix FL (D): Root FlowID = "FL_1", children start at "FL_2", update Block IDs & Default Type="Block"
fl_el = next(e for e in els if e["Element"] == "FL")
fl_counter = 1
def next_fl_id():
    global fl_counter
    fl_counter += 1
    return f"FL_{fl_counter}"

def fix_flow_nodes(nodes):
    for n in nodes:
        n["FlowID"] = next_fl_id()
        if n.get("Type") == "Standard" and "ID" in n:
            old_id = n["ID"]
            n["ID"] = BL_MAP[old_id]
            if old_id == "BL_FTU_001":
                n["Type"] = "Block"
        if "Flow" in n:
            fix_flow_nodes(n["Flow"])

fl_el["Payload"]["FlowID"] = "FL_1"
fix_flow_nodes(fl_el["Payload"]["Flow"])
fl_el["Payload"]["Properties"] = {"Count": fl_counter}

# 4. Fix SO (F): Add missing required Survey Options while preserving VI language
so_el = next(e for e in els if e["Element"] == "SO")
so_p = so_el["Payload"]
so_p.setdefault("ValidationMessage", "")
so_p.setdefault("SkinLibrary", "qualtrics")
so_p.setdefault("SkinType", "MQ")
so_p.setdefault("Skin", "qualtrics")
so_p.setdefault("NewScoring", 1)
so_p.setdefault("SurveyMetaDescription", se.get("SurveyName", "FTU Survey"))

# 5. Fix SQ (E): Add DataVisibility, NextChoiceId, NextAnswerId, GradingData, ChoiceDataExportTags per type
sqs = [e for e in els if e["Element"] == "SQ"]
for e in sqs:
    p = e["Payload"]
    qt = p["QuestionType"]
    p.setdefault("DataVisibility", {"Private": False, "Hidden": False})

    if qt == "DB":
        p.setdefault("DefaultChoices", False)
        p.setdefault("GradingData", [])
    elif qt == "TE":
        p.setdefault("DefaultChoices", False)
        p.setdefault("GradingData", [])
    elif qt == "MC":
        ch = p.get("Choices", {})
        max_cid = max((int(k) for k in ch.keys()), default=0)
        p["NextChoiceId"] = max_cid + 1
        p.setdefault("GradingData", [])
        p.setdefault("ChoiceDataExportTags", False)
    elif qt == "Matrix":
        ch = p.get("Choices", {})
        ans = p.get("Answers", {})
        max_cid = max((int(k) for k in ch.keys()), default=0)
        max_aid = max((int(k) for k in ans.keys()), default=0)
        p["NextChoiceId"] = max_cid + 1
        p["NextAnswerId"] = max_aid + 1
        p.setdefault("DefaultChoices", False)
        p.setdefault("GradingData", [])
        tag = p["DataExportTag"]
        p.setdefault("ChoiceDataExportTags", {k: f"{tag}_{k}" for k in ch.keys()})

# 6. Restore missing SurveyElements (B, G): RS, SCO, STAT, PROJ
existing_types = {e["Element"] for e in els}
extra_els = []
if "RS" not in existing_types:
    extra_els.append({
        "SurveyID": NEW_SV_ID,
        "Element": "RS",
        "PrimaryAttribute": NEW_RS_ID,
        "SecondaryAttribute": "Default Response Set",
        "TertiaryAttribute": None,
        "Payload": None,
    })
if "SCO" not in existing_types:
    extra_els.append({
        "SurveyID": NEW_SV_ID,
        "Element": "SCO",
        "PrimaryAttribute": "Scoring",
        "SecondaryAttribute": None,
        "TertiaryAttribute": None,
        "Payload": {
            "ScoringCategories": [],
            "ScoringCategoryGroups": [],
            "ScoringSummaryCategory": None,
            "ScoringSummaryAfterQuestions": 0,
            "ScoringSummaryAfterSurvey": 0,
            "DefaultScoringCategory": None,
            "AutoScoringCategory": None,
        },
    })
if "STAT" not in existing_types:
    extra_els.append({
        "SurveyID": NEW_SV_ID,
        "Element": "STAT",
        "PrimaryAttribute": "Survey Statistics",
        "SecondaryAttribute": None,
        "TertiaryAttribute": None,
        "Payload": {"MobileCompatible": True, "ID": "Survey Statistics"},
    })
if "PROJ" not in existing_types:
    extra_els.append({
        "SurveyID": NEW_SV_ID,
        "Element": "PROJ",
        "PrimaryAttribute": "CORE",
        "SecondaryAttribute": None,
        "TertiaryAttribute": "1.1.0",
        "Payload": {"ProjectCategory": "CORE", "SchemaVersion": "1.1.0"},
    })

# Place structural elements first, then SQs
non_sqs = [e for e in els if e["Element"] != "SQ"] + extra_els
qsf["SurveyElements"] = non_sqs + sqs

OUT_QSF.write_text(json.dumps(qsf, ensure_ascii=False, indent=2), encoding="utf-8")
print("Generated:", OUT_QSF, "| Total SurveyElements:", len(qsf["SurveyElements"]), "| Total SQ:", len(sqs))
