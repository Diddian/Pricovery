"""Package data-only WebKit rules for Pricovery's in-app browser and scanner."""
import hashlib
import json
from pathlib import Path
import re
import sys
import time
import urllib.request

HOSTS = "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts"
LICENSE = "https://raw.githubusercontent.com/StevenBlack/hosts/master/license.txt"
EASYLIST = "https://easylist.to/easylist/easylist.txt"
LIMIT = 16 * 1024 * 1024
DOMAIN = re.compile(r"(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}", re.ASCII)


def read_data(url):
    for attempt in range(3):
        try:
            with urllib.request.urlopen(url, timeout=30) as response:
                if response.geturl().split("/")[0:3] != url.split("/")[0:3]:
                    raise ValueError("Unexpected filter origin")
                data = response.read(LIMIT + 1)
                if len(data) > LIMIT:
                    raise ValueError("Oversized filter data")
                return data.decode("utf-8-sig")
        except OSError:
            if attempt == 2:
                raise
            time.sleep(2 ** attempt)


def domains(steven, easy):
    exact, suffix, excluded = set(), set(), set()
    for line in steven.splitlines():
        parts = line.partition("#")[0].lower().split()
        if len(parts) == 2 and parts[0] == "0.0.0.0" and DOMAIN.fullmatch(parts[1]):
            exact.add(parts[1])
    # Never turn a URL fragment, scriptlet or restriction into a hostname rule.
    # Reduce even scoped exceptions conservatively to a host exemption.
    for line in easy.splitlines():
        line = line.strip().lower()
        if line.startswith("@@||"):
            host = re.split(r"[\^/$:]", line[4:], maxsplit=1)[0]
            if DOMAIN.fullmatch(host):
                excluded.add(host)
        elif line.startswith("||"):
            host, caret, options = line[2:].partition("^")
            if caret and options in ("", "$third-party", "$3p") and DOMAIN.fullmatch(host):
                suffix.add(host)
    for name in list(excluded):
        parts = name.split(".")
        for i in range(len(parts) - 1):
            suffix.discard(".".join(parts[i:]))
    def exempt(name):
        parts = name.split(".")
        return any(".".join(parts[i:]) in excluded for i in range(len(parts) - 1))
    suffix = {host for host in suffix if not exempt(host)}
    exact = {host for host in exact - suffix if not exempt(host)}
    return sorted(exact), sorted(suffix)


def rule(host, children):
    prefix = r"^https?://" + (r"([a-z0-9-]+\.)*" if children else "")
    return {"trigger": {"url-filter": prefix + host.replace(".", r"\.") + "[:/]",
                        "load-type": ["third-party"]}, "action": {"type": "block"}}


def write(output, steven, easy, license_text, fixture=False):
    a, b = domains(steven, easy)
    if not fixture and (len(a) < 1000 or len(b) < 500 or "MIT License" not in license_text or "Title: EasyList" not in easy):
        raise ValueError("Missing or invalid upstream list")
    if len(a) + len(b) > 400000:
        raise ValueError("Excessive number of filters")
    output.mkdir(parents=True, exist_ok=True)
    records = [(h, False) for h in a] + [(h, True) for h in b]
    manifest = {"steven":len(a), "easy":len(b), "parts":[]}
    for start in range(0, len(records), 6000):
        segment = records[start:start+6000]
        payload = json.dumps([rule(*row) for row in segment], separators=(',',':')).encode('ascii')
        key = "pricovery.v8." + hashlib.sha256(payload).hexdigest()[:24]
        (output / (key+".json")).write_bytes(payload)
        manifest["parts"].append(key)
    (output / "index.json").write_text(json.dumps(manifest), encoding="utf-8")
    (output / "NOTICE.txt").write_text(
        "Steven Black unified hosts\n" + HOSTS + "\n" + license_text +
        "\nEasyList by the EasyList authors, https://easylist.to/pages/licence.html\n" + EASYLIST +
        "\nUnrestricted and third-party domain filters converted to WebKit rules by Pricovery. "
        "EasyList data under CC BY-SA 3.0 https://creativecommons.org/licenses/by-sa/3.0/ "
        "with the adapted list distributed under the same license. No endorsement implied.\n",
        encoding="utf-8")
    print("WebKit filters: Steven Black", len(a), "EasyList", len(b), "parts", len(manifest["parts"]))


if __name__ == "__main__":
    if "--fixture" in sys.argv:
        write(Path(sys.argv[1]), "0.0.0.0 ads.example", "||track.example^$third-party", "fixture", True)
    else:
        write(Path(sys.argv[1]), read_data(HOSTS), read_data(EASYLIST), read_data(LICENSE))
