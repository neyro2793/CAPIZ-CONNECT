import argparse
import hashlib
from pathlib import Path

from openpyxl import load_workbook

EXPECTED_COUNTS = {
    "0601901000": 22,
    "0601902000": 20,
    "0601903000": 19,
    "0601904000": 33,
    "0601905000": 15,
    "0601906000": 30,
    "0601907000": 32,
    "0601908000": 26,
    "0601909000": 42,
    "0601910000": 26,
    "0601911000": 24,
    "0601912000": 26,
    "0601913000": 22,
    "0601914000": 47,
    "0601915000": 10,
    "0601916000": 21,
    "0601917000": 58,
}

SLUGS = {
    "0601901000": "cuartero",
    "0601902000": "dao",
    "0601903000": "dumalag",
    "0601904000": "dumarao",
    "0601905000": "ivisan",
    "0601906000": "jamindan",
    "0601907000": "ma-ayon",
    "0601908000": "mambusao",
    "0601909000": "panay",
    "0601910000": "panitan",
    "0601911000": "pilar",
    "0601912000": "pontevedra",
    "0601913000": "president-roxas",
    "0601914000": "roxas-city",
    "0601915000": "sapi-an",
    "0601916000": "sigma",
    "0601917000": "tapaz",
}

DISPLAY_NAMES = {"0601914000": "Roxas City"}
SOURCE_TITLE = "Philippine Statistics Authority PSGC 3Q 2026"
SOURCE_URL = "https://psa.gov.ph/classification/psgc"
CHECKED_ON = "2026-12-10"


def normalize_code(value):
    if isinstance(value, int):
        return f"{value:010d}"
    if isinstance(value, float) and value.is_integer():
        return f"{int(value):010d}"
    return str(value).strip()


def dart_string(value):
    return "'" + value.replace("\\", "\\\\").replace("'", "\\'").replace("\n", " ") + "'"


def sql_string(value):
    return "'" + value.replace("'", "''") + "'"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("workbook", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--sql-output", type=Path)
    args = parser.parse_args()

    digest = hashlib.sha256(args.workbook.read_bytes()).hexdigest()
    workbook = load_workbook(args.workbook, read_only=True, data_only=True)
    sheet = workbook["PSGC"]
    rows = sheet.iter_rows(values_only=True)
    headers = [str(value).strip() for value in next(rows)]
    code_index = headers.index("10-digit PSGC")
    name_index = headers.index("Name")
    level_index = headers.index("Geographic Level")

    province_rows = []
    area_rows = []
    barangay_rows = []
    for row in rows:
        code = normalize_code(row[code_index])
        if not code.startswith("06019"):
            continue
        level = str(row[level_index]).strip()
        name = str(row[name_index]).strip()
        if level == "Prov" and code == "0601900000":
            province_rows.append((code, name))
        elif level in {"City", "Mun"}:
            area_rows.append((code, name, level))
        elif level == "Bgy":
            barangay_rows.append((code, name))

    assert province_rows == [("0601900000", "Capiz")]
    assert len(area_rows) == 17
    assert {row[0] for row in area_rows} == set(EXPECTED_COUNTS)
    assert len(barangay_rows) == 473
    assert len({row[0] for row in barangay_rows}) == 473
    assert len(province_rows) + len(area_rows) + len(barangay_rows) == 491

    areas = []
    for code, official_name, level in sorted(area_rows):
        prefix = code[:7]
        children = sorted(
            (row for row in barangay_rows if row[0].startswith(prefix)),
            key=lambda row: row[0],
        )
        assert len(children) == EXPECTED_COUNTS[code]
        areas.append((code, official_name, level, children))

    assigned = sum(len(area[3]) for area in areas)
    assert assigned == len(barangay_rows)

    lines = [
        "import '../models/capiz_area.dart';",
        "",
        "const capizAreas = <CapizArea>[",
    ]
    for code, official_name, level, children in areas:
        display_name = DISPLAY_NAMES.get(code, official_name)
        kind = "city" if level == "City" else "municipality"
        lines.extend(
            [
                "  CapizArea(",
                f"    id: {dart_string(SLUGS[code])},",
                f"    name: {dart_string(display_name)},",
                f"    code: {dart_string(code)},",
                f"    kind: AreaKind.{kind},",
                f"    sourceTitle: {dart_string(SOURCE_TITLE)},",
                f"    sourceUrl: {dart_string(SOURCE_URL)},",
                f"    checkedOn: {dart_string(CHECKED_ON)},",
            ]
        )
        if official_name != display_name:
            lines.append(f"    officialName: {dart_string(official_name)},")
        lines.append("    barangays: [")
        for barangay_code, barangay_name in children:
            lines.append(
                "      BarangayArea("
                f"code: {dart_string(barangay_code)}, "
                f"name: {dart_string(barangay_name)},"
                "),"
            )
        lines.extend(["    ],", "  ),"])
    lines.extend(["];", ""])
    args.output.write_text("\n".join(lines), encoding="utf-8")

    if args.sql_output:
        sql_lines = [
            f"-- Source: {SOURCE_TITLE}; workbook SHA-256: {digest}",
            "-- 1 province, 17 LGUs, and 473 unique barangays.",
            "BEGIN;",
            "",
            "INSERT INTO public.provinces (code, name) VALUES",
            ",\n".join(
                f"    ({sql_string(code)}, {sql_string(name)})"
                for code, name in province_rows
            )
            + ";",
            "",
            "INSERT INTO public.municipalities (code, name) VALUES",
            ",\n".join(
                f"    ({sql_string(code)}, {sql_string(name)})"
                for code, name, _level in sorted(area_rows)
            )
            + ";",
            "",
            "INSERT INTO public.barangays (code, name) VALUES",
            ",\n".join(
                f"    ({sql_string(code)}, {sql_string(name)})"
                for code, name in sorted(barangay_rows)
            )
            + ";",
            "",
            "COMMIT;",
            "",
        ]
        args.sql_output.write_text("\n".join(sql_lines), encoding="utf-8")
        print(f"Generated authoritative geography SQL at {args.sql_output}")

    print(f"PSGC workbook SHA-256: {digest}")
    print(f"Generated {len(areas)} areas and {assigned} barangays at {args.output}")


if __name__ == "__main__":
    main()
