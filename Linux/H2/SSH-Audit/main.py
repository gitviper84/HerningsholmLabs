#!/usr/bin/env python3
"""H2 SSH audit: synthetic evidence and banner-only local endpoints.
No SSH authentication, shell, credentials, or exploit implementations.
"""
import argparse
import copy
import json
from pathlib import Path
import socket
import socketserver
import threading
import time

BASE = Path(__file__).resolve().parent
PORTS = {"A": 2222, "B": 2223, "C": 2224}
BANNER = b"SSH-2.0-OpenSSH_10.3\r\n"
FIXED_PACKAGE = "10.3_p1-r2"


def load():
    with (BASE / "cases.json").open(encoding="utf-8") as f:
        baseline = json.load(f)
    with (BASE / "changes.json").open(encoding="utf-8") as f:
        changes = json.load(f)
    if baseline.get("synthetic") is not True or set(baseline["cases"]) != set(PORTS):
        raise ValueError("Invalid synthetic baseline")
    if set(changes) != set(PORTS):
        raise ValueError("Changes must contain exactly A, B and C")
    for case, values in changes.items():
        if set(values) != {"vendor_update", "disable_password_login"}:
            raise ValueError(f"{case}: unknown change")
        if any(type(v) is not bool for v in values.values()):
            raise ValueError(f"{case}: expected true/false")
    return baseline["cases"], changes


def evidence(case, baseline=None, changes=None):
    if baseline is None or changes is None:
        baseline, changes = load()
    d = copy.deepcopy(baseline[case])
    c = changes[case]
    if c["vendor_update"]:
        # This is an evidence model, not an actual package installer.
        d["package_version"] = FIXED_PACKAGE
        d["package_transaction"] = "simulated vendor update; daemon restarted"
    if c["disable_password_login"]:
        d["effective_password_authentication"] = "no"
        d["configuration_transaction"] = "simulated policy change; daemon restarted"
    return {"case": case, "synthetic": True, **d,
            "changes_applied": c, "banner": BANNER.decode().strip(),
            "authentication_service": "not implemented"}


class Banner(socketserver.BaseRequestHandler):
    def handle(self):
        try:
            self.request.settimeout(1)
            self.request.sendall(BANNER)
        except OSError:
            pass
        # The connection ends here; never accept credentials or commands.


class Server(socketserver.TCPServer):
    allow_reuse_address = True


def probe(port):
    with socket.create_connection(("127.0.0.1", port), timeout=2) as s:
        received = b""
        while len(received) < len(BANNER):
            chunk = s.recv(64)
            if not chunk:
                break
            received += chunk
    return received


def self_test():
    # The existing Executor worker copies only main.py. Test that fixed
    # entry point with inert in-memory data when both lab fixtures are absent.
    # Serving and evidence export always require the actual fixture files.
    have = [(BASE / n).is_file() for n in ("cases.json", "changes.json")]
    if all(have):
        baseline, changes = load()
    elif not any(have):
        baseline = {c: {"package_version": "test-only-version",
                        "effective_password_authentication": "yes"}
                    for c in PORTS}
        changes = {c: {"vendor_update": False, "disable_password_login": False}
                   for c in PORTS}
    else:
        raise ValueError("Incomplete fixture pair")
    for case in PORTS:
        assert evidence(case, baseline, changes)["synthetic"] is True
    modified = copy.deepcopy(changes)
    modified["A"] = {"vendor_update": True, "disable_password_login": True}
    amended = evidence("A", baseline, modified)
    assert amended["package_version"] == FIXED_PACKAGE
    assert amended["effective_password_authentication"] == "no"
    assert baseline["A"]["package_version"] != FIXED_PACKAGE
    with Server(("127.0.0.1", 0), Banner) as server:
        t = threading.Thread(target=server.handle_request, daemon=True)
        t.start()
        assert probe(server.server_address[1]) == BANNER
        t.join(timeout=3)
        assert not t.is_alive()


def serve():
    load()
    servers = []
    try:
        for port in PORTS.values():
            server = Server(("0.0.0.0", port), Banner)
            servers.append(server)
            threading.Thread(target=server.serve_forever, daemon=True).start()
        print("H2 synthetic banner endpoints ready; no authentication implemented", flush=True)
        while True:
            time.sleep(60)
    finally:
        for server in servers:
            server.shutdown()
            server.server_close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--serve", action="store_true")
    modes.add_argument("--evidence", choices=(*PORTS, "all"))
    modes.add_argument("--self-test", action="store_true")
    modes.add_argument("--health", action="store_true")
    args = parser.parse_args()
    if args.serve:
        serve()
    elif args.evidence:
        selected = PORTS if args.evidence == "all" else (args.evidence,)
        print(json.dumps([evidence(c) for c in selected], indent=2, ensure_ascii=False))
    elif args.health:
        if not all(probe(p) == BANNER for p in PORTS.values()):
            raise SystemExit("banner endpoint unavailable")
        print("H2_LAB_HEALTH_OK")
    elif args.self_test:
        self_test()
        print("APP_TEST_OK")
    else:
        self_test()
        print("APP_RUN_OK")


if __name__ == "__main__":
    main()
