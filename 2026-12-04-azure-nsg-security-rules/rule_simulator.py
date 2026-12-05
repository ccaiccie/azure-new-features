#!/usr/bin/env python3
"""Offline educational model of Azure NSG first-match rule-priority evaluation.

No network calls are made. Reads sample rules from a local text file and prints
which rule matches each sample 5-tuple flow (lowest priority number first).
"""

from __future__ import annotations

import ipaddress
import pathlib
import sys
from dataclasses import dataclass


# Educational placeholder tag mappings (RFC 5737 ranges + Azure host probe IP)
SAMPLE_TAG_PREFIXES = {
    "VirtualNetwork": ["192.0.2.0/24"],
    "AzureLoadBalancer": ["168.63.129.16/32"],
    "Storage.EastUS2": ["203.0.113.128/25"],
    "Internet": ["198.51.100.0/24", "203.0.113.0/24"],
}


@dataclass(frozen=True)
class Rule:
    priority: int
    direction: str
    name: str
    protocol: str
    source: str
    src_port: str
    destination: str
    dst_port: str
    access: str


def load_rules(path: pathlib.Path) -> list[Rule]:
    rules: list[Rule] = []
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        parts = [p.strip() for p in line.split("|")]
        if len(parts) != 9:
            raise ValueError(f"Expected 9 pipe-separated fields, got: {line}")
        rules.append(
            Rule(
                priority=int(parts[0]),
                direction=parts[1],
                name=parts[2],
                protocol=parts[3],
                source=parts[4],
                src_port=parts[5],
                destination=parts[6],
                dst_port=parts[7],
                access=parts[8],
            )
        )
    return sorted(rules, key=lambda r: (r.direction, r.priority))


def match_port(spec: str, port: int) -> bool:
    for token in spec.split(","):
        token = token.strip()
        if token in ("*", "Any", "0-65535"):
            return True
        if "-" in token:
            lo, hi = token.split("-", 1)
            if int(lo) <= port <= int(hi):
                return True
        elif int(token) == port:
            return True
    return False


def match_address(spec: str, ip_str: str) -> bool:
    ip = ipaddress.ip_address(ip_str)
    for token in spec.split(","):
        token = token.strip()
        if token in ("*", "Any", "0.0.0.0/0"):
            return True
        if token in SAMPLE_TAG_PREFIXES:
            for cidr in SAMPLE_TAG_PREFIXES[token]:
                if ip in ipaddress.ip_network(cidr, strict=False):
                    return True
        else:
            if ip in ipaddress.ip_network(token, strict=False):
                return True
    return False


def match_protocol(rule_proto: str, flow_proto: str) -> bool:
    return rule_proto.lower() in ("*", "any") or rule_proto.lower() == flow_proto.lower()


def evaluate_flow(
    rules: list[Rule],
    direction: str,
    protocol: str,
    src_ip: str,
    src_port: int,
    dst_ip: str,
    dst_port: int,
) -> Rule | None:
    directional = [r for r in rules if r.direction.lower() == direction.lower()]
    for rule in sorted(directional, key=lambda r: r.priority):
        if (
            match_protocol(rule.protocol, protocol)
            and match_address(rule.source, src_ip)
            and match_port(rule.src_port, src_port)
            and match_address(rule.destination, dst_ip)
            and match_port(rule.dst_port, dst_port)
        ):
            return rule
    return None


def main() -> int:
    rules_file = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path(__file__).with_name("sample_rules.txt")
    rules = load_rules(rules_file)

    sample_flows = [
        ("Inbound HTTPS from trusted CIDR (shows priority 100 beats shadowed deny at 200)", "Inbound", "TCP", "198.51.100.25", 51234, "192.0.2.10", 443),
        ("Inbound SSH from trusted admin host", "Inbound", "TCP", "198.51.100.10", 52000, "192.0.2.10", 22),
        ("Inbound SSH from untrusted host (hits DenyAllInbound 65500)", "Inbound", "TCP", "203.0.113.55", 53000, "192.0.2.10", 22),
        ("Inbound Azure Load Balancer health probe (hits AllowAzureLoadBalancerInBound 65001)", "Inbound", "TCP", "168.63.129.16", 49152, "192.0.2.10", 80),
        ("Outbound HTTPS to regional Storage tag (hits priority 200)", "Outbound", "TCP", "192.0.2.10", 54000, "203.0.113.140", 443),
        ("Outbound HTTPS to general Internet (hits DenyInternetOutboundOverride 4096)", "Outbound", "TCP", "192.0.2.10", 54001, "198.51.100.80", 443),
    ]

    print("=== Offline Azure NSG Rule-Priority Simulator (Educational Model) ===")
    print(f"Loaded {len(rules)} rules from {rules_file.name}\n")
    for label, direction, proto, sip, sport, dip, dport in sample_flows:
        matched = evaluate_flow(rules, direction, proto, sip, sport, dip, dport)
        verdict = f"{matched.access.upper()} via [{matched.priority}] {matched.name}" if matched else "NO MATCH"
        print(f"Flow: {label}")
        print(f"  5-tuple : {direction} {proto} {sip}:{sport} -> {dip}:{dport}")
        print(f"  Result  : {verdict}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
