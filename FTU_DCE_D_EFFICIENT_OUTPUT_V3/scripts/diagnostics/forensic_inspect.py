import json
import os

BASE_DIR = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

def load(name):
    with open(os.path.join(BASE_DIR, name), "r", encoding="utf-8") as f:
        return json.load(f)

draft = load("DRAFT_FULL.qsf")
v3_orig = load(os.path.join("data", "FTU_QUALTRICS_QSF_FINAL_V3_AUDITED.qsf"))
v3_rep2 = load("FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf")

print("=== SurveyEntry Comparison ===")
for label, obj in [("DRAFT_FULL", draft), ("V3_AUDITED (orig)", v3_orig), ("V3_REPAIRED_V2", v3_rep2)]:
    print(f"\n--- {label} ---")
    for k, v in obj["SurveyEntry"].items():
        print(f"  {k}: {repr(v)}")

print("\n=== Non-SQ/BL/FL Elements ===")
for el_type in ["RS", "PROJ", "QC", "SCO", "STAT", "PL"]:
    print(f"\n--- Element {el_type} ---")
    for label, obj in [("DRAFT_FULL", draft), ("V3_AUDITED (orig)", v3_orig), ("V3_REPAIRED_V2", v3_rep2)]:
        matches = [e for e in obj["SurveyElements"] if e["Element"] == el_type]
        print(f"  {label}: count={len(matches)}")
        for m in matches:
            print(f"    PrimaryAttribute={m.get('PrimaryAttribute')}, SecondaryAttribute={m.get('SecondaryAttribute')}, TertiaryAttribute={m.get('TertiaryAttribute')}, PayloadKeys={list(m['Payload'].keys()) if isinstance(m.get('Payload'), dict) else type(m.get('Payload')).__name__}")
            if el_type in ("PROJ", "QC", "RS", "SCO", "STAT"):
                print(f"    Payload={json.dumps(m.get('Payload'), ensure_ascii=False)[:300]}")
