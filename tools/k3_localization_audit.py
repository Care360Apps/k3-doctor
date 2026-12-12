#!/usr/bin/env python3
"""List Plus locale catalogue gaps and potential app-owned UI literals.

This is a read-only triage tool. An identical value can be legitimate; direct
literal matches can include false positives, and do not find every UI string.
Do not send patient data, messages, server records or medical text for translation.
"""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LANG = Path("lib/localization/language")
CATALOG = {
    "global switch": (
        "lib/brand/care360_global_language.dart",
        r"supportedLanguages\s*=\s*<String,\s*String>\{(.*?)\};",
    ),
    "first launch": (
        "lib/brand/care360_first_language.dart",
        r"_labels\s*=\s*<String,\s*String>\{(.*?)\};",
    ),
}
VISIBLE = re.compile(
    r"(?:\b(?:Text|TextSpan)\s*\(\s*(?:text\s*:\s*)?|"
    r"\b(?:tooltip|semanticLabel|labelText|hintText|helperText|errorText)\s*:\s*)"
    r"""['"]([A-Za-z][^'"\r\n]{2,})['"]"""
)
PLURALS = re.compile(r"\bIntl\.plural(?:Logic)?\s*\(")

def read(root, relative):
    return (root / relative).read_text(encoding="utf-8")

def json_object(pairs):
    data = {}
    for key, value in pairs:
        if key in data:
            raise ValueError(f"Duplicate key: {key}")
        data[key] = value
    return data

def catalogue(source, translated):
    values = {"translated": 0, "identical": [], "missing": [], "invalid": [], "orphan": []}
    for key, default in source.items():
        value = translated.get(key)
        if key not in translated:
            values["missing"].append(key)
        elif not isinstance(value, str) or not value.strip():
            values["invalid"].append(key)
        elif value.strip() == default.strip():
            values["identical"].append(key)
        else:
            values["translated"] += 1
    values["orphan"] = sorted(translated.keys() - source.keys())
    return values

def scan(root):
    app = read(root, "lib/main.dart")
    constants = dict(re.findall(
        r"""const String ([A-Z]+)\s*=\s*['"]([a-z]{2})['"]""",
        read(root, "lib/localization/localization_constant.dart"),
    ))
    locales = re.search(r"supportedLocales:\s*\[(.*?)\]", app, re.S)
    if not locales:
        raise ValueError("Runtime locale list not found")
    supported = {
        constants[name] for name in re.findall(r"Locale\((\w+),", locales.group(1))
    }
    offered = {}
    for picker, (path, pattern) in CATALOG.items():
        match = re.search(pattern, read(root, path), re.S)
        if not match:
            raise ValueError(f"Locale picker not found: {path}")
        offered[picker] = sorted(set(re.findall(r"'([a-z]{2})'\s*:", match.group(1))))
    settings = read(root, "lib/localization/language_model.dart")
    offered["settings"] = sorted(set(re.findall(
        r"Language\(\d+,\s*'[^']+',\s*'[^']+',\s*'([a-z]{2})'\)", settings,
    )))
    if not offered["settings"] or any(not codes for codes in offered.values()):
        raise ValueError("Empty picker inventory; update the source matcher")
    if not all(set(codes) <= supported for codes in offered.values()):
        raise ValueError("A picker contains an unsupported runtime locale")
    source = json.loads(read(root, LANG / "en.json"), object_pairs_hook=json_object)
    if not source or any(not isinstance(v, str) or not v.strip() for v in source.values()):
        raise ValueError("The English catalogue contains a blank or invalid value")
    reports = {
        code: catalogue(source, json.loads(read(root, LANG / f"{code}.json"),
                                           object_pairs_hook=json_object))
        for code in sorted(supported - {"en"})
    }
    candidates = {}
    plurals = 0
    for path in sorted((root / "lib").rglob("*.dart")):
        if path.name.endswith(".g.dart"):
            continue
        code = path.read_text(encoding="utf-8")
        plurals += len(PLURALS.findall(code))
        lines = [code.count("\n", 0, hit.start()) + 1 for hit in VISIBLE.finditer(code)]
        if lines:
            candidates[str(path.relative_to(root))] = lines
    return {
        "english_keys": len(source), "pickers": offered,
        "runtime_only": sorted(supported - {c for codes in offered.values() for c in codes}),
        "catalogues": reports, "visible_literal_candidate_lines": candidates,
        "intl_plural_calls": plurals,
    }

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true", help="Show catalogue keys and candidate line numbers.")
    parser.add_argument("--strict-assets", action="store_true",
                        help="Fail on missing/invalid runtime translations; opt-in only.")
    args = parser.parse_args()
    report = scan(ROOT)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    else:
        print("English catalogue:", report["english_keys"], "keys")
        for picker, codes in report["pickers"].items():
            print(f"{picker}: {', '.join(codes)}")
        print("Runtime-only:", ", ".join(report["runtime_only"]) or "none")
        for code, row in report["catalogues"].items():
            print(f"{code}: {row['translated']} translated, {len(row['identical'])} identical,"
                  f" {len(row['missing'])} missing, {len(row['invalid'])} invalid,"
                  f" {len(row['orphan'])} orphan")
        candidates = report["visible_literal_candidate_lines"]
        print(f"{sum(map(len, candidates.values()))} visible-literal candidates in"
              f" {len(candidates)} files; {report['intl_plural_calls']} Intl.plural calls")
        print("Candidate counts are triage only, not complete screen or translation acceptance.")
    return int(args.strict_assets and any(
        row["missing"] or row["invalid"] for row in report["catalogues"].values()
    ))

if __name__ == "__main__":
    raise SystemExit(main())
