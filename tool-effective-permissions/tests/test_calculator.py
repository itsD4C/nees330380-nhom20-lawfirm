"""Unit tests for effective_perms calculator and Group 20 scenarios."""

from __future__ import annotations

from pathlib import Path

from effective_perms.calculator import (
    calculate_effective_permissions,
    expand_principals,
    load_group_members,
    load_permission_rules,
)
from effective_perms.cli import main
from effective_perms.models import PermissionRule

DATA_DIR = Path(__file__).resolve().parents[1] / "data"


def test_expand_principals_nested_and_cycle_safe() -> None:
    membership = {
        "luatsu01": {"G_LuatSu"},
        "G_LuatSu": {"DL_HoSo", "CycleA"},
        "CycleA": {"CycleB"},
        "CycleB": {"CycleA"},
    }
    principals = expand_principals("luatsu01", membership, include_implicit=True)
    assert "luatsu01" in principals
    assert "G_LuatSu" in principals
    assert "DL_HoSo" in principals
    assert "Authenticated Users" in principals
    assert "CycleA" in principals and "CycleB" in principals


def test_explicit_deny_overrides_allow() -> None:
    membership = {"troly01": {"G_TroLy"}}
    rules = [
        PermissionRule("HoSo", "share", "Authenticated Users", frozenset({"read", "list", "execute", "write", "delete"}), "allow"),
        PermissionRule("HoSo", "ntfs", "G_TroLy", frozenset({"read", "list", "execute", "write", "delete"}), "allow"),
        PermissionRule("HoSo", "ntfs", "troly01", frozenset({"delete", "write"}), "deny"),
    ]
    results = calculate_effective_permissions(membership, rules, users=["troly01"], folders=["HoSo"])
    assert len(results) == 1
    assert results[0].summary == "Read & Execute"


def test_most_restrictive_between_share_and_ntfs() -> None:
    membership = {"luatsu01": {"G_LuatSu"}}
    rules = [
        PermissionRule("Shared", "share", "Authenticated Users", frozenset({"read", "list", "execute"}), "allow"),
        PermissionRule("Shared", "ntfs", "G_LuatSu", frozenset({"read", "list", "execute", "write", "delete"}), "allow"),
    ]
    results = calculate_effective_permissions(membership, rules, users=["luatsu01"], folders=["Shared"])
    assert results[0].summary == "Read & Execute"


def test_group20_fixed_vs_buggy_hosovuviec() -> None:
    membership = load_group_members(DATA_DIR / "group_members.csv")
    fixed_rules = load_permission_rules(DATA_DIR / "folder_permissions_fixed.csv")
    buggy_rules = load_permission_rules(DATA_DIR / "folder_permissions_buggy.csv")

    fixed_results = {
        r.user: r.summary
        for r in calculate_effective_permissions(membership, fixed_rules, folders=["HoSoVuViec"])
    }
    assert fixed_results["luatsu01"] == "Modify"
    assert fixed_results["troly01"] == "Read & Write (no Delete)"
    assert fixed_results["hanhchinh01"] == "None (Access Denied)"
    assert fixed_results["it01"] == "None (Access Denied)"
    assert fixed_results["Administrator"] == "Full Control"

    buggy_results = {
        r.user: r.summary
        for r in calculate_effective_permissions(membership, buggy_rules, folders=["HoSoVuViec"])
    }
    # Without disabling inheritance & removing BUILTIN\Users, HanhChinh and IT leak access
    assert buggy_results["hanhchinh01"] == "Read & Write (no Delete)"
    assert buggy_results["it01"] == "Read & Write (no Delete)"


def test_cli_runs_end_to_end(tmp_path: Path) -> None:
    out_csv = tmp_path / "out.csv"
    exit_code = main(
        [
            "--groups",
            str(DATA_DIR / "group_members.csv"),
            "--perms",
            str(DATA_DIR / "folder_permissions_fixed.csv"),
            "--compare-perms",
            str(DATA_DIR / "folder_permissions_buggy.csv"),
            "--folder",
            "HoSoVuViec",
            "--output-csv",
            str(out_csv),
        ]
    )
    assert exit_code == 0
    assert out_csv.exists()
    content = out_csv.read_text(encoding="utf-8")
    assert "Read & Write (no Delete)" in content
