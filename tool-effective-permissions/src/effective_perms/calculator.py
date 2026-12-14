"""Core engine for AGDLP group expansion and Share/NTFS effective permissions."""

from __future__ import annotations

import csv
from collections import defaultdict, deque
from pathlib import Path

from effective_perms.models import (
    ALL_RIGHTS,
    ATOMIC_RIGHTS,
    IMPLICIT_DOMAIN_PRINCIPALS,
    PermissionRule,
    UserEffectiveResult,
    parse_permission_rights,
)

SUMMARY_LABELS: list[tuple[frozenset[str], str]] = [
    (ALL_RIGHTS, "Full Control"),
    (frozenset({"read", "list", "execute", "write", "delete"}), "Modify"),
    (frozenset({"read", "list", "execute", "write"}), "Read & Write (no Delete)"),
    (frozenset({"read", "list", "execute"}), "Read & Execute"),
    (frozenset({"read", "list"}), "Read"),
    (frozenset({"list"}), "List Folder Contents"),
]


def load_group_members(csv_path: str | Path) -> dict[str, set[str]]:
    """Load member->groups mapping from a CSV file with columns: member,group."""
    membership: dict[str, set[str]] = defaultdict(set)
    path = Path(csv_path)

    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        required = {"member", "group"}
        if not reader.fieldnames or not required.issubset(set(reader.fieldnames)):
            raise ValueError(f"{path} must contain header columns: member,group")

        for row in reader:
            member = (row["member"] or "").strip()
            group = (row["group"] or "").strip()
            if member and group:
                membership[member].add(group)

    return dict(membership)


def load_permission_rules(csv_path: str | Path) -> list[PermissionRule]:
    """Load Share and NTFS rules from CSV (folder,layer,principal,permission,effect)."""
    rules: list[PermissionRule] = []
    path = Path(csv_path)

    with path.open("r", encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        required = {"folder", "layer", "principal", "permission", "effect"}
        if not reader.fieldnames or not required.issubset(set(reader.fieldnames)):
            raise ValueError(
                f"{path} must contain header columns: folder,layer,principal,permission,effect"
            )

        for line_no, row in enumerate(reader, start=2):
            folder = (row["folder"] or "").strip()
            layer = (row["layer"] or "").strip().lower()
            principal = (row["principal"] or "").strip()
            permission = (row["permission"] or "").strip()
            effect = (row["effect"] or "").strip().lower()

            if not (folder and layer and principal and permission and effect):
                raise ValueError(f"{path}:{line_no}: empty field in permission rule")
            if effect not in {"allow", "deny"}:
                raise ValueError(f"{path}:{line_no}: effect must be Allow or Deny, got '{effect}'")

            rights = parse_permission_rights(layer, permission)
            rules.append(
                PermissionRule(
                    folder=folder,
                    layer=layer,
                    principal=principal,
                    rights=rights,
                    effect=effect,
                )
            )

    return rules


def expand_principals(
    user: str,
    membership_map: dict[str, set[str]],
    include_implicit: bool = True,
) -> tuple[str, ...]:
    """Expand a user into all direct, nested (AGDLP), and implicit security principals."""
    visited: set[str] = set()
    ordered: list[str] = []
    queue: deque[str] = deque([user])

    if include_implicit:
        for implicit in IMPLICIT_DOMAIN_PRINCIPALS:
            queue.append(implicit)

    while queue:
        current = queue.popleft()
        if current in visited:
            continue
        visited.add(current)
        ordered.append(current)

        for parent_group in sorted(membership_map.get(current, set())):
            if parent_group not in visited:
                queue.append(parent_group)

    return tuple(ordered)


def resolve_layer_rights(
    principals: set[str],
    rules: list[PermissionRule],
    folder: str,
    layer: str,
) -> frozenset[str]:
    """Compute effective rights for a single layer using Explicit Deny > Allow."""
    allowed: set[str] = set()
    denied: set[str] = set()

    for rule in rules:
        if rule.folder != folder or rule.layer != layer:
            continue
        if rule.principal not in principals:
            continue
        if rule.effect == "allow":
            allowed.update(rule.rights)
        else:
            denied.update(rule.rights)

    return frozenset(allowed - denied)


def summarize_rights(rights: frozenset[str]) -> str:
    """Format an atomic rights set into a concise Windows-style label."""
    if not rights:
        return "None (Access Denied)"
    for pattern, label in SUMMARY_LABELS:
        if rights == pattern:
            return label
    ordered = [r for r in ATOMIC_RIGHTS if r in rights]
    return ", ".join(ordered)


def discover_users(membership_map: dict[str, set[str]]) -> list[str]:
    """Infer leaf user accounts (members that do not appear as a target group)."""
    all_groups = {g for groups in membership_map.values() for g in groups}
    users = [m for m in membership_map if m not in all_groups]
    return sorted(users)


def discover_folders(rules: list[PermissionRule]) -> list[str]:
    """Return sorted unique folder names from permission rules."""
    return sorted({r.folder for r in rules})


def calculate_effective_permissions(
    membership_map: dict[str, set[str]],
    rules: list[PermissionRule],
    users: list[str] | None = None,
    folders: list[str] | None = None,
    include_implicit: bool = True,
) -> list[UserEffectiveResult]:
    """Calculate effective Share & NTFS permissions for every (user, folder) pair."""
    target_users = users if users is not None else discover_users(membership_map)
    target_folders = folders if folders is not None else discover_folders(rules)

    results: list[UserEffectiveResult] = []
    for folder in target_folders:
        for user in target_users:
            principals = expand_principals(user, membership_map, include_implicit=include_implicit)
            principal_set = set(principals)

            share_rights = resolve_layer_rights(principal_set, rules, folder, "share")
            ntfs_rights = resolve_layer_rights(principal_set, rules, folder, "ntfs")
            effective = share_rights & ntfs_rights

            results.append(
                UserEffectiveResult(
                    user=user,
                    folder=folder,
                    principals=principals,
                    share_rights=share_rights,
                    ntfs_rights=ntfs_rights,
                    effective_rights=effective,
                    summary=summarize_rights(effective),
                )
            )

    return results
