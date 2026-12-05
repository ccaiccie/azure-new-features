#!/usr/bin/env python3
"""Offline educational helper: expands Azure Firewall rules that reference IP Groups
into the resulting source/destination prefix table.

Makes zero network calls and uses only RFC 5737 documentation ranges.
"""

IP_GROUPS = {
    "ipg-branch-offices-lab": [
        "192.0.2.0/26",
        "192.0.2.64/26",
        "192.0.2.128-192.0.2.143",
    ],
    "ipg-shared-services-lab": [
        "198.51.100.10",
        "198.51.100.64/26",
    ],
    "ipg-partner-ingress-lab": [
        "203.0.113.10/32",
        "203.0.113.64/28",
    ],
}

RULES = [
    {
        "collection": "net-branch-to-shared",
        "rule": "allow-branch-https-to-shared",
        "type": "Network",
        "proto_port": "TCP/443",
        "src_group": "ipg-branch-offices-lab",
        "dst_group": "ipg-shared-services-lab",
    },
    {
        "collection": "net-branch-to-shared",
        "rule": "allow-branch-dns-to-shared",
        "type": "Network",
        "proto_port": "UDP,TCP/53",
        "src_group": "ipg-branch-offices-lab",
        "dst_group": "ipg-shared-services-lab",
    },
    {
        "collection": "app-branch-egress",
        "rule": "allow-branch-to-portal",
        "type": "Application",
        "proto_port": "HTTPS/443",
        "src_group": "ipg-branch-offices-lab",
        "dst_literal": "portal.example.com",
    },
    {
        "collection": "dnat-partner-ingress",
        "rule": "dnat-partner-to-gateway",
        "type": "DNAT",
        "proto_port": "TCP/443->8443",
        "src_group": "ipg-partner-ingress-lab",
        "dst_literal": "203.0.113.250 -> 198.51.100.20",
    },
]


def expand_table(groups, rules):
    rows = []
    for r in rules:
        srcs = groups.get(r["src_group"], [])
        if not srcs:
            rows.append((r["rule"], r["type"], "(EMPTY GROUP - RULE SKIPPED)", "-", r["proto_port"]))
            continue
        if "dst_group" in r:
            dsts = groups.get(r["dst_group"], [])
            if not dsts:
                rows.append((r["rule"], r["type"], ", ".join(srcs), "(EMPTY GROUP - RULE SKIPPED)", r["proto_port"]))
                continue
            for s in srcs:
                for d in dsts:
                    rows.append((r["rule"], r["type"], s, d, r["proto_port"]))
        else:
            for s in srcs:
                rows.append((r["rule"], r["type"], s, r["dst_literal"], r["proto_port"]))
    return rows


def print_table(title, rows):
    print(f"\n=== {title} ({len(rows)} effective entries) ===")
    header = f"{'Rule':<30} {'Type':<12} {'Source':<25} {'Destination':<32} {'Proto/Port'}"
    print(header)
    print("-" * len(header))
    for rule, rtype, src, dst, pp in rows:
        print(f"{rule:<30} {rtype:<12} {src:<25} {dst:<32} {pp}")


if __name__ == "__main__":
    print_table("Baseline: 3 IP Groups across 4 Rules", expand_table(IP_GROUPS, RULES))

    # Demonstrate how adding ONE prefix to ipg-branch-offices-lab updates every referencing rule
    updated = {k: list(v) for k, v in IP_GROUPS.items()}
    updated["ipg-branch-offices-lab"].append("192.0.2.192/26")
    print_table("After Adding 192.0.2.192/26 to ipg-branch-offices-lab", expand_table(updated, RULES))
