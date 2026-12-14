"""Command-line interface for the Group 20 Share/NTFS effective permissions tool."""

from __future__ import annotations

import argparse
import csv
from pathlib import Path

from effective_perms.calculator import (
    calculate_effective_permissions,
    load_group_members,
    load_permission_rules,
    summarize_rights,
)
from effective_perms.models import ATOMIC_RIGHTS, UserEffectiveResult


def _format_rights_short(rights: frozenset[str]) -> str:
    if not rights:
        return "-"
    ordered = [r for r in ATOMIC_RIGHTS if r in rights]
    return ",".join(ordered)


def _print_table(results: list[UserEffectiveResult], title: str) -> None:
    print(f"\n=== {title} ===")
    headers = ("Folder", "User", "Share", "NTFS", "Effective Summary")
    rows = [
        (
            r.folder,
            r.user,
            summarize_rights(r.share_rights),
            summarize_rights(r.ntfs_rights),
            r.summary,
        )
        for r in results
    ]

    widths = [len(h) for h in headers]
    for row in rows:
        for i, cell in enumerate(row):
            widths[i] = max(widths[i], len(cell))

    fmt = " | ".join(f"{{:<{w}}}" for w in widths)
    sep = "-+-".join("-" * w for w in widths)
    print(fmt.format(*headers))
    print(sep)
    for row in rows:
        print(fmt.format(*row))


def _export_csv(results: list[UserEffectiveResult], output_path: Path) -> None:
    with output_path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(
            ["folder", "user", "principals", "share_rights", "ntfs_rights", "effective_rights", "summary"]
        )
        for r in results:
            writer.writerow(
                [
                    r.folder,
                    r.user,
                    ";".join(r.principals),
                    _format_rights_short(r.share_rights),
                    _format_rights_short(r.ntfs_rights),
                    _format_rights_short(r.effective_rights),
                    r.summary,
                ]
            )


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="effective-perms",
        description="Tinh quyen hieu luc Share va NTFS tu du lieu CSV (CLO4 - Nhom 20).",
    )
    parser.add_argument("--groups", required=True, help="Duong dan file CSV thanh vien group.")
    parser.add_argument("--perms", required=True, help="Duong dan file CSV quyen Share/NTFS.")
    parser.add_argument("--folder", help="Loc theo ten 1 thu muc cu the.")
    parser.add_argument("--user", help="Loc theo ten 1 user cu the.")
    parser.add_argument(
        "--compare-perms",
        help="File CSV quyen thu hai (VD: truoc khi go BUILTIN\\Users) de doi chung su khac biet.",
    )
    parser.add_argument("--output-csv", help="Xuat ket qua quyen hieu luc ra file CSV.")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)

    membership = load_group_members(args.groups)
    rules = load_permission_rules(args.perms)

    users = [args.user] if args.user else None
    folders = [args.folder] if args.folder else None

    results = calculate_effective_permissions(
        membership_map=membership,
        rules=rules,
        users=users,
        folders=folders,
    )
    _print_table(results, f"Quyen hieu luc ({Path(args.perms).name})")

    if args.compare_perms:
        compare_rules = load_permission_rules(args.compare_perms)
        compare_results = calculate_effective_permissions(
            membership_map=membership,
            rules=compare_rules,
            users=users,
            folders=folders,
        )
        _print_table(compare_results, f"Doi chung ({Path(args.compare_perms).name})")

        print("\n=== Chenh lech quyen hieu luc ===")
        baseline_map = {(r.folder, r.user): r.summary for r in compare_results}
        diffs = 0
        for r in results:
            other = baseline_map.get((r.folder, r.user), "N/A")
            if r.summary != other:
                diffs += 1
                print(f"- [{r.folder}] {r.user}: '{other}' -> '{r.summary}'")
        if diffs == 0:
            print("Khong co su khac biet nao.")

    if args.output_csv:
        out_path = Path(args.output_csv)
        _export_csv(results, out_path)
        print(f"\n[OK] Da xuat ket qua ra: {out_path}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
