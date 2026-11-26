import json
import os
import re

BASE_DIR = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

def load(path):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)

draft = load(os.path.join(BASE_DIR, "DRAFT_FULL.qsf"))
v2 = load(os.path.join(BASE_DIR, "FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf"))

def get_el(qsf, el_type):
    return [e for e in qsf["SurveyElements"] if e["Element"] == el_type]

print("=== 1. SO.Payload VALUE COMPARISON ===")
d_so = get_el(draft, "SO")[0]["Payload"]
v_so = get_el(v2, "SO")[0]["Payload"]
all_so_keys = sorted(set(d_so.keys()) | set(v_so.keys()))
for k in all_so_keys:
    dv = d_so.get(k, "<MISSING>")
    vv = v_so.get(k, "<MISSING>")
    if dv != vv:
        print(f"  SO.{k}:")
        print(f"    DRAFT: {repr(dv)[:160]}")
        print(f"    V2   : {repr(vv)[:160]}")

print("\n=== 2. BL.Payload BLOCK IDs & TYPES ===")
d_bl = get_el(draft, "BL")[0]["Payload"]
v_bl = get_el(v2, "BL")[0]["Payload"]
print(f"DRAFT BL count={len(d_bl)}, IDs={[b.get('ID') + ':' + str(b.get('Type')) for b in d_bl]}")
print(f"V2    BL count={len(v_bl)}, IDs={[b.get('ID') + ':' + str(b.get('Type')) for b in v_bl]}")

# Check BL Options keys
d_bl_opt_keys = set()
for b in d_bl:
    d_bl_opt_keys.update(b.get("Options", {}).keys())
v_bl_opt_keys = set()
for b in v_bl:
    v_bl_opt_keys.update(b.get("Options", {}).keys())
print(f"DRAFT BL.Options keys: {sorted(d_bl_opt_keys)}")
print(f"V2    BL.Options keys: {sorted(v_bl_opt_keys)}")

print("\n=== 3. FL.Payload STRUCTURE ===")
d_fl = get_el(draft, "FL")[0]["Payload"]
v_fl = get_el(v2, "FL")[0]["Payload"]
print(f"DRAFT FL root keys: {list(d_fl.keys())}, Properties={d_fl.get('Properties')}")
print(f"V2    FL root keys: {list(v_fl.keys())}, Properties={v_fl.get('Properties')}")

def collect_fl_types(node, out=None):
    if out is None:
        out = []
    out.append((node.get("Type"), node.get("FlowID"), list(node.keys())))
    for c in node.get("Flow", []):
        collect_fl_types(c, out)
    return out

v_fl_nodes = collect_fl_types(v_fl)
print(f"V2 FL node types: {set(x[0] for x in v_fl_nodes)}")
for t, fid, keys in v_fl_nodes:
    if not re.match(r"^FL_\d+$", str(fid)):
        print(f"  NON-STANDARD FlowID: {fid} (Type={t})")

print("\n=== 4. SQ ANOMALY CHECK (V2) ===")
v_sqs = get_el(v2, "SQ")
d_sqs = get_el(draft, "SQ")
for sq in v_sqs:
    p = sq["Payload"]
    qid = sq["PrimaryAttribute"]
    # Check ChoiceOrder types vs Choices keys
    choices = p.get("Choices", {})
    co = p.get("ChoiceOrder", [])
    if isinstance(choices, dict) and co:
        # In Qualtrics, ChoiceOrder elements can be int or str, check what DRAFT_FULL uses
        co_types = set(type(x).__name__ for x in co)
        if not all(str(x) in choices for x in co):
            print(f"  {qid}: ChoiceOrder has IDs not in Choices! co={co}, choices={list(choices.keys())}")
    # Check Language
    lang = p.get("Language", {})
    if not isinstance(lang, dict):
        print(f"  {qid}: Language is not dict: {type(lang)}")
    # Check RecodeValues keys
    rv = p.get("RecodeValues", {})
    if isinstance(rv, dict) and rv:
        for rk in rv:
            if isinstance(choices, dict) and str(rk) not in choices:
                print(f"  {qid}: RecodeValues key {rk} not in Choices")

d_co_types = set()
for sq in d_sqs:
    for x in sq["Payload"].get("ChoiceOrder", []):
        d_co_types.add(type(x).__name__)
v_co_types = set()
for sq in v_sqs:
    for x in sq["Payload"].get("ChoiceOrder", []):
        v_co_types.add(type(x).__name__)
print(f"DRAFT ChoiceOrder item types: {d_co_types}")
print(f"V2    ChoiceOrder item types: {v_co_types}")

d_ao_types = set()
for sq in d_sqs:
    for x in sq["Payload"].get("AnswerOrder", []):
        d_ao_types.add(type(x).__name__)
v_ao_types = set()
for sq in v_sqs:
    for x in sq["Payload"].get("AnswerOrder", []):
        v_ao_types.add(type(x).__name__)
print(f"DRAFT AnswerOrder item types: {d_ao_types}")
print(f"V2    AnswerOrder item types: {v_ao_types}")
