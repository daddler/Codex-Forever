"""Loescht die alten Tags aus .github/data/alte_tags.txt.

Aufruf: python3 .github/scripts/cleanup_tags.py [--loeschen] [--remote origin]

Ohne --loeschen wird nur gezeigt, was wegkaeme. Ein Tag faellt nur weg, wenn
er noch auf genau den Commit der Liste zeigt (--force-with-lease: der Server
prueft es beim Loeschen noch einmal). Ein neuer Tag mit altem Namen bleibt
also stehen, auch wenn der Lauf spaeter noch einmal gestartet wird.
Zu welchen Tags ein Release gehoert, steht in der Umgebung RELEASES
(durch Leerraum getrennt); auch die bleiben.
"""
import os
import pathlib
import re
import subprocess
import sys

LIST = pathlib.Path(__file__).resolve().parent.parent / "data" / "alte_tags.txt"
BATCH = 40


def remote_tags(remote):
    out = subprocess.run(["git", "ls-remote", "--tags", remote], check=True, capture_output=True, text=True).stdout
    pairs = (line.split() for line in out.splitlines())
    return {ref[len("refs/tags/"):]: sha for sha, ref in pairs if not ref.endswith("^{}")}


def main():
    delete = "--loeschen" in sys.argv
    remote = sys.argv[sys.argv.index("--remote") + 1] if "--remote" in sys.argv else "origin"
    releases = set(os.environ.get("RELEASES", "").split())
    wanted = []
    for line in LIST.read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        tag, sha = line.split()
        if not re.fullmatch(r"v\d+(\.\d+){3}", tag) or not re.fullmatch(r"[0-9a-f]{40}", sha):
            sys.exit(f"Unlesbare Zeile: {line}")
        wanted.append((tag, sha))

    now = remote_tags(remote)
    drop, gone = [], 0
    for tag, sha in wanted:
        if tag not in now:
            gone += 1
        elif now[tag] != sha:
            print(f"bleibt: {tag} zeigt inzwischen auf einen anderen Commit")
        elif tag in releases:
            print(f"bleibt: {tag} gehoert zu einem Release")
        else:
            drop.append((tag, sha))
    print(f"Tags auf GitHub: {len(now)}, auf der Liste: {len(wanted)}, schon weg: {gone}, zu loeschen: {len(drop)}")

    if not delete:
        print("Nur gezeigt, nichts geloescht:")
        print("\n".join(tag for tag, _ in drop))
        return
    failed = False
    for i in range(0, len(drop), BATCH):
        part = drop[i:i + BATCH]
        cmd = ["git", "push", "--quiet"]
        cmd += [f"--force-with-lease=refs/tags/{t}:{s}" for t, s in part]
        cmd += [remote] + [f":refs/tags/{t}" for t, _ in part]
        failed = subprocess.run(cmd).returncode != 0 or failed
    left = remote_tags(remote)
    rest = [t for t, s in drop if left.get(t) == s]
    print(f"Geloescht: {len(drop) - len(rest)}, uebrig auf GitHub: {len(left)}")
    if rest or failed:
        sys.exit("Nicht geloescht: " + (", ".join(rest) or "siehe Meldungen oben"))


if __name__ == "__main__":
    main()
