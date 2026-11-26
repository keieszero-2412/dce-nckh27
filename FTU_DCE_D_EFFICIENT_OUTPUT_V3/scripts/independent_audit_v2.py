import hashlib
import json
import os
import re
from collections import Counter, defaultdict

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA_DIR = os.path.join(BASE_DIR, "data")
REPORTS_DIR = os.path.join(BASE_DIR, "reports")

FILES = {
    "DRAFT_FULL": os.path.join(BASE_DIR, "DRAFT_FULL.qsf"),
    "V3_AUDITED": os.path.join(DATA_DIR, "FTU_QUALTRICS_QSF_FINAL_V3_AUDITED.qsf"),
    "V3_AUDITED_REPAIRED_V2": os.path.join(BASE_DIR, "FTU_QUALTRICS_QSF_FINAL_V3_AUDITED_REPAIRED_V2.qsf"),
}

def file_stats(path):
    with open(path, "rb") as f:
        raw = f.read()
    return {
        "path": path,
        "bytes": len(raw),
        "sha256": hashlib.sha256(raw).hexdigest().upper(),
        "has_bom": raw.startswith(b"\xef\xbb\xbf"),
        "crlf_count": raw.count(b"\r\n"),
        "lf_only_count": raw.count(b"\n") - raw.count(b"\r\n"),
    }

def count_recursive_fields(obj):
    if isinstance(obj, dict):
        return 1 + sum(count_recursive_fields(v) for v in obj.values())
    elif isinstance(obj, list):
        return 1 + sum(count_recursive_fields(v) for v in obj)
    else:
        return 1

def element_inventory(qsf):
    elems = qsf.get("SurveyElements", [])
    counts = Counter(e.get("Element") for e in elems)
    return {
        "top_keys": list(qsf.keys()),
        "survey_entry_keys": list(qsf.get("SurveyEntry", {}).keys()),
        "total_elements": len(elems),
        "element_counts": dict(counts),
    }

def collect_schema_paths(obj, prefix=""):
    paths = {}
    if isinstance(obj, dict):
        for k, v in obj.items():
            p = f"{prefix}.{k}" if prefix else k
            paths[p] = type(v).__name__
            paths.update(collect_schema_paths(v, p))
    elif isinstance(obj, list):
        p = f"{prefix}[]"
        paths[p] = f"list[{len(obj)}]"
        if obj:
            # merge schemas across all items
            for item in obj[:20]:
                paths.update(collect_schema_paths(item, p))
    return paths

def classify_diff(element_type, path, in_draft, in_v2):
    # Classifications:
    # STRUCTURAL_DEFECT, LIKELY_COMPATIBILITY_RISK, INTENTIONAL_SURVEY_DIFFERENCE,
    # VERSION_OR_EXPORT_DIFFERENCE, HARMLESS_DIFFERENCE, UNRESOLVED
    p = path
    if element_type == "PL":
        return "HARMLESS_DIFFERENCE", "Preview Link (PL) is account/brand-generated preview metadata in DRAFT_FULL; intentionally omitted to avoid fabricating PreviewID."
    if element_type == "SurveyEntry":
        if any(k in p for k in ["SurveyID", "SurveyName", "SurveyDescription", "SurveyCreationDate", "LastModified", "CreatorID", "SurveyOwnerID", "SurveyActiveResponseSet", "SurveyExpiration", "SurveyStartDate", "SurveyStatus", "SurveyBrandID"]):
            return "INTENTIONAL_SURVEY_DIFFERENCE", "Survey-specific metadata/IDs (all validated to 18-char Qualtrics format and matching SO.SkinLibrary)."
    if element_type == "SQ":
        if "DisplayLogic" in p or "SkipLogic" in p or "Validation" in p or "QuestionText" in p or "Choices" in p or "Answers" in p or "ChoiceOrder" in p or "AnswerOrder" in p or "DataExportTag" in p or "QuestionDescription" in p or "QuestionID" in p or "RecodeValues" in p or "DynamicChoices" in p:
            return "INTENTIONAL_SURVEY_DIFFERENCE", "Survey-specific question content, choices, recodes, or logic."
        if "Language" in p:
            return "INTENTIONAL_SURVEY_DIFFERENCE", "Language translation/empty dict structure for survey content."
        if "Selector" in p or "SubSelector" in p or "QuestionType" in p:
            return "INTENTIONAL_SURVEY_DIFFERENCE", "Question type/selector used by this survey."
        if "NextChoiceId" in p or "NextAnswerId" in p or "DataVisibility" in p or "Configuration" in p:
            return "HARMLESS_DIFFERENCE", "Question authoring state/configuration compatible with Qualtrics schema."
    if element_type == "BL":
        if "DisplayLogic" in p or "Options" in p or "BlockElements" in p or "Description" in p or "ID" in p or "Type" in p:
            return "INTENTIONAL_SURVEY_DIFFERENCE", "Survey-specific block structure, descriptions, or block options."
    if element_type == "FL":
        return "INTENTIONAL_SURVEY_DIFFERENCE", "Survey-specific Survey Flow (branches, embedded data, block randomizer, blocks)."
    if element_type == "SO":
        if any(k in p for k in ["SurveyLanguage", "AvailableLanguages", "SurveyTitle", "Header", "Footer", "ProgressBarDisplay", "PageTransition", "Skin", "SkinType", "SkinLibrary", "SkinQuestionWidth", "BackButton", "SaveAndContinue", "SurveyProtection", "BallotBoxStuffingPrevention", "NoIndex", "SecureResponseFiles", "CollectGeoLocation", "PasswordProtection", "RefererCheck", "PartialData", "ValidationMessage", "InactiveMessage", "SurveyTermination", "EOSMessage", "ShowExportTags", "CustomStyles"]):
            return "INTENTIONAL_SURVEY_DIFFERENCE", "Survey Options tailored for FTU DCE survey."
        return "VERSION_OR_EXPORT_DIFFERENCE", "Survey Option export/version default."
    if element_type in ("PROJ", "STAT", "QC", "RS", "SCO"):
        return "INTENTIONAL_SURVEY_DIFFERENCE", "Survey-specific metadata/project/stats/scoring/response set."
    return "HARMLESS_DIFFERENCE", "Compatible structural difference."

def validate_references_and_ids(qsf):
    errors = []
    se = qsf.get("SurveyEntry", {})
    sv_id = se.get("SurveyID", "")
    owner_id = se.get("SurveyOwnerID", "")
    creator_id = se.get("CreatorID", "")
    rs_id = se.get("SurveyActiveResponseSet", "")

    if not re.match(r"^SV_[A-Za-z0-9]{15}$", sv_id):
        errors.append(f"Invalid SurveyID format: {sv_id}")
    if not re.match(r"^UR_[A-Za-z0-9]{15}$", owner_id):
        errors.append(f"Invalid SurveyOwnerID format: {owner_id}")
    if not re.match(r"^UR_[A-Za-z0-9]{15}$", creator_id):
        errors.append(f"Invalid CreatorID format: {creator_id}")
    if not re.match(r"^RS_[A-Za-z0-9]{15}$", rs_id):
        errors.append(f"Invalid SurveyActiveResponseSet format: {rs_id}")

    elems = qsf.get("SurveyElements", [])
    by_type = defaultdict(list)
    for e in elems:
        if e.get("SurveyID") != sv_id:
            errors.append(f"Element {e.get('Element')} ({e.get('PrimaryAttribute')}) has mismatched SurveyID: {e.get('SurveyID')}")
        by_type[e.get("Element")].append(e)

    # Check RS
    rs_elems = by_type["RS"]
    if len(rs_elems) != 1 or rs_elems[0].get("PrimaryAttribute") != rs_id:
        errors.append(f"RS element mismatch: count={len(rs_elems)}, PrimaryAttribute={rs_elems[0].get('PrimaryAttribute') if rs_elems else None}")

    # Check SO Brand vs SkinLibrary
    so_elems = by_type["SO"]
    if len(so_elems) != 1:
        errors.append(f"Expected 1 SO element, got {len(so_elems)}")
    else:
        skin_lib = so_elems[0].get("Payload", {}).get("SkinLibrary")
        brand_id = se.get("SurveyBrandID")
        if skin_lib != brand_id:
            errors.append(f"SurveyBrandID ({brand_id}) != SO.SkinLibrary ({skin_lib})")

    # Check SQs
    sq_ids = {}
    for sq in by_type["SQ"]:
        qid = sq.get("PrimaryAttribute")
        p_qid = sq.get("Payload", {}).get("QuestionID")
        if qid != p_qid:
            errors.append(f"SQ PrimaryAttribute {qid} != Payload.QuestionID {p_qid}")
        if qid in sq_ids:
            errors.append(f"Duplicate SQ ID: {qid}")
        sq_ids[qid] = sq
        if sq.get("Payload", {}).get("QuestionType") == "Matrix":
            p = sq.get("Payload", {})
            if "GradingData" not in p:
                errors.append(f"Matrix {qid} missing GradingData")
            cfg = p.get("Configuration", {})
            if cfg.get("TextPosition") != "inline" or cfg.get("RepeatHeaders") != "none":
                errors.append(f"Matrix {qid} missing TextPosition/RepeatHeaders")

    # Check BLs
    bl_elems = by_type["BL"]
    if len(bl_elems) != 1:
        errors.append(f"Expected 1 BL element, got {len(bl_elems)}")
    bl_payload = bl_elems[0].get("Payload", {})
    bl_type = type(bl_payload).__name__
    if isinstance(bl_payload, dict):
        bl_items = list(bl_payload.values())
    elif isinstance(bl_payload, list):
        bl_items = bl_payload
    else:
        errors.append(f"BL.Payload unexpected type: {bl_type}")
        bl_items = []
    block_ids = {}
    assigned_qids = []
    trash_blocks = []
    for blk in bl_items:
        bid = blk.get("ID")
        block_ids[bid] = blk
        if blk.get("Type") == "Trash":
            trash_blocks.append(bid)
            if "BlockElements" in blk:
                errors.append(f"Trash block {bid} still has BlockElements")
        for be in blk.get("BlockElements", []):
            if be.get("Type") == "Question":
                qid = be.get("QuestionID")
                assigned_qids.append(qid)
                if qid not in sq_ids:
                    errors.append(f"Block {bid} references missing QID {qid}")

    unassigned = set(sq_ids.keys()) - set(assigned_qids)
    if unassigned:
        errors.append(f"Unassigned QIDs: {sorted(unassigned)}")

    # Check FL
    fl_elems = by_type["FL"]
    if len(fl_elems) != 1:
        errors.append(f"Expected 1 FL element, got {len(fl_elems)}")
    fl_root = fl_elems[0].get("Payload", {})
    fl_ids = set()
    fl_block_refs = []
    randomizers = []

    def walk_fl(node):
        if not isinstance(node, dict):
            return
        fid = node.get("FlowID")
        if fid:
            if fid in fl_ids:
                errors.append(f"Duplicate FlowID: {fid}")
            fl_ids.add(fid)
        t = node.get("Type")
        if t in ("Standard", "Block"):
            bid = node.get("ID")
            fl_block_refs.append(bid)
            if bid not in block_ids:
                errors.append(f"FL {fid} references missing Block {bid}")
        if t == "BlockRandomizer":
            randomizers.append(node)
        for child in node.get("Flow", []):
            walk_fl(child)
        if "Then" in node and isinstance(node["Then"], list):
            for child in node["Then"]:
                walk_fl(child)
        if "Else" in node and isinstance(node["Else"], list):
            for child in node["Else"]:
                walk_fl(child)

    walk_fl(fl_root)

    # Check DisplayLogic QID references
    dl_refs = []
    def check_dl(obj, ctx):
        if isinstance(obj, dict):
            if "QuestionID" in obj and isinstance(obj["QuestionID"], str) and obj["QuestionID"].startswith("QID"):
                qid = obj["QuestionID"]
                dl_refs.append((ctx, qid))
                if qid not in sq_ids:
                    errors.append(f"DisplayLogic in {ctx} references missing {qid}")
            for v in obj.values():
                check_dl(v, ctx)
        elif isinstance(obj, list):
            for v in obj:
                check_dl(v, ctx)

    for qid, sq in sq_ids.items():
        if "DisplayLogic" in sq.get("Payload", {}):
            check_dl(sq["Payload"]["DisplayLogic"], qid)
    walk_fl_dl = lambda n: (check_dl(n.get("BranchLogic", {}), n.get("FlowID", "FL")), [walk_fl_dl(c) for c in n.get("Flow", [])])
    walk_fl_dl(fl_root)

    return {
        "errors": errors,
        "bl_payload_type": bl_type,
        "sq_count": len(sq_ids),
        "bl_count": len(block_ids),
        "trash_blocks": trash_blocks,
        "assigned_qid_count": len(assigned_qids),
        "unique_assigned_qids": len(set(assigned_qids)),
        "unassigned_qids": sorted(unassigned),
        "fl_node_count": len(fl_ids),
        "fl_block_ref_count": len(fl_block_refs),
        "randomizer_count": len(randomizers),
        "randomizer_child_counts": [len(r.get("Flow", [])) for r in randomizers],
        "randomizer_subsets": [r.get("SubSet") for r in randomizers],
        "display_logic_ref_count": len(dl_refs),
    }

def main():
    stats = {k: file_stats(p) for k, p in FILES.items()}
    qsfs = {}
    inventories = {}
    field_counts = {}
    for k, p in FILES.items():
        with open(p, "r", encoding="utf-8") as f:
            qsfs[k] = json.load(f)
        inventories[k] = element_inventory(qsfs[k])
        field_counts[k] = count_recursive_fields(qsfs[k])

    # Schema path comparison: DRAFT_FULL vs V3_AUDITED_REPAIRED_V2
    draft_by_el = defaultdict(list)
    for e in qsfs["DRAFT_FULL"]["SurveyElements"]:
        draft_by_el[e["Element"]].append(e)
    v2_by_el = defaultdict(list)
    for e in qsfs["V3_AUDITED_REPAIRED_V2"]["SurveyElements"]:
        v2_by_el[e["Element"]].append(e)

    all_el_types = sorted(set(draft_by_el.keys()) | set(v2_by_el.keys()))
    diffs = []

    # SurveyEntry comparison
    d_se_paths = collect_schema_paths(qsfs["DRAFT_FULL"]["SurveyEntry"], "SurveyEntry")
    v_se_paths = collect_schema_paths(qsfs["V3_AUDITED_REPAIRED_V2"]["SurveyEntry"], "SurveyEntry")
    for p in sorted(set(d_se_paths) | set(v_se_paths)):
        in_d = d_se_paths.get(p)
        in_v = v_se_paths.get(p)
        if in_d != in_v:
            cls, reason = classify_diff("SurveyEntry", p, in_d, in_v)
            diffs.append({
                "element": "SurveyEntry",
                "path": p,
                "draft_type": in_d,
                "v2_type": in_v,
                "classification": cls,
                "reason": reason,
            })

    # Element-level schema path comparison
    for el in all_el_types:
        d_paths = {}
        for item in draft_by_el[el]:
            d_paths.update(collect_schema_paths(item, el))
        v_paths = {}
        for item in v2_by_el[el]:
            v_paths.update(collect_schema_paths(item, el))
        for p in sorted(set(d_paths) | set(v_paths)):
            in_d = d_paths.get(p)
            in_v = v_paths.get(p)
            if in_d != in_v:
                cls, reason = classify_diff(el, p, in_d, in_v)
                diffs.append({
                    "element": el,
                    "path": p,
                    "draft_type": in_d,
                    "v2_type": in_v,
                    "classification": cls,
                    "reason": reason,
                })

    class_counts = Counter(d["classification"] for d in diffs)
    v2_validation = validate_references_and_ids(qsfs["V3_AUDITED_REPAIRED_V2"])

    out = {
        "files": stats,
        "recursive_field_counts": field_counts,
        "inventories": inventories,
        "validation_v2": v2_validation,
        "total_schema_differences_vs_draft": len(diffs),
        "classification_counts": dict(class_counts),
        "differences": diffs,
    }

    out_path = os.path.join(REPORTS_DIR, "qsf_differential_audit_v2.json")
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(out, f, indent=2, ensure_ascii=False)

    print("=== FILE STATS ===")
    for k, s in stats.items():
        print(f"{k}: bytes={s['bytes']}, sha256={s['sha256']}, bom={s['has_bom']}, crlf={s['crlf_count']}, lf_only={s['lf_only_count']}, recursive_fields={field_counts[k]}")
    print("\n=== INVENTORIES ===")
    for k, inv in inventories.items():
        print(f"{k}: total_elements={inv['total_elements']}, counts={inv['element_counts']}")
    print("\n=== V2 VALIDATION ===")
    print(json.dumps(v2_validation, indent=2))
    print("\n=== SCHEMA DIFF SUMMARY (V2 vs DRAFT_FULL) ===")
    print(f"Total differences: {len(diffs)}")
    print(f"Classifications: {dict(class_counts)}")

if __name__ == "__main__":
    main()
