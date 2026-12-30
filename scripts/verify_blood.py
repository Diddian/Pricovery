"""Run Blood 0.0.26 contracts against observations from production Swift types."""

import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--blood", default="blood", help="Path to the pinned Blood 0.0.26 executable")
    parser.add_argument("--mutations", action="store_true", help="Check that three deliberately wrong observations are rejected")
    args = parser.parse_args()
    tool = shutil.which(args.blood)
    if tool is None:
        parser.error("Blood 0.0.26 executable is required")
    version = subprocess.check_output([tool, "--version"], text=True).split()
    if version[:2] != ["blood", "0.0.26"]:
        parser.error("This contract is tested with Blood 0.0.26")

    trace = subprocess.check_output([sys.executable, "scripts/test_shadow_slot.py"], cwd=ROOT, text=True)
    records = [line.removeprefix("OBSERVATIONS ") for line in trace.splitlines() if line.startswith("OBSERVATIONS ")]
    if len(records) != 1:
        raise ValueError("Expected one observation record from Swift")
    observations = json.loads(records[0])
    contract = (ROOT / "scripts/blood/shadow_refill.blood").read_text()
    expected = set(re.findall(r"observed_([a-z_]+)\(", contract))
    if set(observations) != expected or any(type(value) is not int or not 0 <= value <= 7 for value in observations.values()):
        raise ValueError("Swift observations do not match the Blood contract schema")

    with tempfile.TemporaryDirectory() as temporary:
        work = Path(temporary)
        (work / "package.blood").write_text(
            'Package { name: "contract", version: "0.1.0", entry: "contract.shadow_refill" }\n'
        )

        def run(values, name):
            definitions = "\n".join(f"fn observed_{field}() -> u64 {{ {values[field]}u64 }}" for field in sorted(expected))
            (work / "shadow_refill.blood").write_text(definitions + "\n\n" + contract)
            return subprocess.run(
                [tool, "--db", str(work / name), "test", "--offline", "--engine", "vm", "shadow_refill.blood"],
                cwd=work, text=True, capture_output=True,
            )

        result = run(observations, "verified")
        if result.returncode:
            raise RuntimeError(result.stdout + result.stderr)
        print(result.stdout.strip())
        if args.mutations:
            cases = {
                "stale_generation": (1, "async source action stays on the exact selected tape"),
                "overlapping_claim": (1, "one lease with browser borrowing and seven eligible sources"),
                "append_only_sources": (6, "mixed refill and append-only tail coalesce without losing owners"),
                "resumed_tail_mode": (0, "mixed refill and append-only tail coalesce without losing owners"),
            }
            for field, (wrong, test) in cases.items():
                result = run({**observations, field: wrong}, field)
                output = result.stdout + result.stderr
                if result.returncode == 0 or test not in output or "assertion_failed" not in output or "failed=1" not in output:
                    raise RuntimeError(f"Mutation {field} did not fail its contract:\n{output}")
                print(f"PASS mutation rejected: {field}")


if __name__ == "__main__":
    main()
