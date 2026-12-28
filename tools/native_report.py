"""Reproducible public counts from private evidence. No ROM or trace contents."""
from .cartridge import require


def verify(totals):
    require(not any(totals[k] for k in ("conflicts", "pending", "destinations", "unbound_indexed",
                                        "additional_wram", "unresolved_slots", "unnamed_entries")),
            "Native regression failed. Inspect integration/report.json and work.json")
    require(totals["bound_indirect"] == totals["indirect"] > 0 and totals["contracts"] > 0
            and totals["reviewed_observed"] == totals["observed"] > 0, "Incomplete integration evidence")


def render(report):
    t = report["totals"]
    lines = [
        "# Native coverage by subsystem",
        "",
        "Reproduce with `make regression`. After that, `make integration` refreshes this view in "
        "`build/integration/coverage.md` using the existing paired captures. The ten original groups exclude the [extended routes](phase6.md#6i--gameplay).",
        "",
        "## Reviewed assembly",
        "",
        "Each module has one primary role. Shared routines count once. An entry is a unique named "
        "JSR, JSL or dispatch destination. Several entries can share a body. A live entry means the "
        "address executed at least once on any measured path. It does not prove every incoming edge.",
        "",
        "| Subsystem | Modules | Starts | Bytes | Live starts | Live bytes | Entries | Live entries |",
        "| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |",
    ]
    cols = ("modules", "starts", "bytes", "observed", "observed_bytes", "entries", "observed_entries")
    def row(title, counts, keys):
        lines.append("| "+title+" | "+" | ".join(f"{counts.get(k, 0):,}" for k in keys)+" |")
    groups = report["subsystems"]
    for key in sorted(groups):
        row(key, groups[key], cols)
    row("**Total**", {k: sum(g.get(k, 0) for g in groups.values()) for k in cols}, cols)
    lines.extend(["", f"The original register (see [expanded contracts](routines.md)) covers {t['contracts']:,} routines "
                  f"({t['contract_bytes']:,} bytes). {t['isolated_sections']:,} section starts lack "
                  "a known incoming edge under the current static model. See the integration notes "
                  "for the interpretation of alternate entries and overlapping streams.",
                  "", "## Scenario groups", "",
                  "These rows overlap. Bytes refer to distinct physical instructions per group. "
                  "Fixtures count only as evidence for the paths they exercise.", "",
                  "| Group | Live starts | Live bytes | Reviewed starts | Pending |",
                  "| --- | ---: | ---: | ---: | ---: |"])
    for key, counts in sorted(report["groups"].items()):
        row(key, counts, ("observed", "bytes", "reviewed", "pending"))
    lines.extend(["", "## Bank ownership", "",
                  "Other includes VM records, names, the battle directory, header and vectors. "
                  "Resources are exact Phase 5 encodings. SPC includes driver tables. Copies derive from encoded products. Opaque counts include unassigned FF runs. All sizes are in bytes.", "",
                  "| Bank | Starts | Live starts | CPU | Native tables | Resources | SPC | Copies | Other | Opaque |",
                  "| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |"])
    for bank, counts in sorted(report["banks"].items()):
        other = sum(v for k, v in counts.items()
                    if k.endswith("_bytes") and k not in ("cpu_bytes", "table_bytes", "resource_bytes", "spc_bytes", "spc_table_bytes", "replica_bytes", "opaque_bytes"))
        row(bank, dict(counts, other=other, spc=counts.get("spc_bytes",0)+counts.get("spc_table_bytes",0)), ("reviewed", "observed", "cpu_bytes", "table_bytes",
                                               "resource_bytes", "spc", "replica_bytes", "other", "opaque_bytes"))
    return "\n".join(lines)+"\n"
