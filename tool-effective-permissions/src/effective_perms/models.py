"""Data models and permission mappings for Share and NTFS layers."""

from __future__ import annotations

from dataclasses import dataclass

ATOMIC_RIGHTS: tuple[str, ...] = (
    "read",
    "list",
    "execute",
    "write",
    "delete",
    "change_permissions",
    "take_ownership",
)

ALL_RIGHTS: frozenset[str] = frozenset(ATOMIC_RIGHTS)

# Mapping from normalized permission names (by layer) to atomic right sets.
LAYER_PERMISSION_MAP: dict[str, dict[str, frozenset[str]]] = {
    "share": {
        "read": frozenset({"read", "list", "execute"}),
        "change": frozenset({"read", "list", "execute", "write", "delete"}),
        "full_control": ALL_RIGHTS,
        "full": ALL_RIGHTS,
    },
    "ntfs": {
        "list": frozenset({"list"}),
        "list_folder_contents": frozenset({"list"}),
        "read": frozenset({"read", "list"}),
        "read_and_execute": frozenset({"read", "list", "execute"}),
        "read_execute": frozenset({"read", "list", "execute"}),
        "write": frozenset({"write"}),
        "read_write": frozenset({"read", "list", "execute", "write"}),
        "read_and_write": frozenset({"read", "list", "execute", "write"}),
        "modify": frozenset({"read", "list", "execute", "write", "delete"}),
        "full_control": ALL_RIGHTS,
        "full": ALL_RIGHTS,
        "execute": frozenset({"execute"}),
        "delete": frozenset({"delete"}),
        "change_permissions": frozenset({"change_permissions"}),
        "take_ownership": frozenset({"take_ownership"}),
    },
}

IMPLICIT_DOMAIN_PRINCIPALS: tuple[str, ...] = (
    "Authenticated Users",
    "Everyone",
)


def normalize_token(value: str) -> str:
    """Normalize a label (e.g., 'Full Control' -> 'full_control')."""
    cleaned = value.strip().lower().replace("&", " and ")
    parts = [p for p in cleaned.replace("-", "_").replace(" ", "_").split("_") if p]
    return "_".join(parts)


def parse_permission_rights(layer: str, permission: str) -> frozenset[str]:
    """Resolve a Share or NTFS permission string (supports '+' separated combos)."""
    norm_layer = layer.strip().lower()
    if norm_layer not in LAYER_PERMISSION_MAP:
        raise ValueError(f"Unsupported permission layer '{layer}'; expected 'Share' or 'NTFS'.")

    mapping = LAYER_PERMISSION_MAP[norm_layer]
    resolved: set[str] = set()

    for raw_part in permission.split("+"):
        token = normalize_token(raw_part)
        if token not in mapping:
            raise ValueError(
                f"Unknown {norm_layer.upper()} permission '{raw_part.strip()}'. "
                f"Supported: {sorted(mapping.keys())}"
            )
        resolved.update(mapping[token])

    return frozenset(resolved)


@dataclass(frozen=True)
class PermissionRule:
    """Single Share or NTFS ACL entry loaded from CSV."""

    folder: str
    layer: str  # "share" or "ntfs"
    principal: str
    rights: frozenset[str]
    effect: str  # "allow" or "deny"


@dataclass(frozen=True)
class UserEffectiveResult:
    """Computed effective permissions for one user on one folder."""

    user: str
    folder: str
    principals: tuple[str, ...]
    share_rights: frozenset[str]
    ntfs_rights: frozenset[str]
    effective_rights: frozenset[str]
    summary: str
