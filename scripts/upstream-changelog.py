#!/usr/bin/env python3
"""Produit les entrées de CHANGELOG des versions amont de MyElectricalData sorties depuis la version actuelle.

Usage : upstream-changelog.py <CHANGELOG amont> <version actuelle> <dernière version> <CHANGELOG de l'add-on>

Reprend les notes de toutes les versions comprises entre la version actuelle (exclue) et la dernière (incluse),
de la plus récente à la plus ancienne, sans doublonner les versions déjà présentes dans le CHANGELOG de l'add-on.
"""
import re
import sys
from pathlib import Path

upstream_file, current, latest, ours_file = sys.argv[1:5]

TITLES = {
    "Features": "Nouveautés",
    "Bug Fixes": "Corrections",
    "Performance": "Performances",
    "Performance Improvements": "Performances",
    "Refactoring": "Refactorisation",
    "Code Refactoring": "Refactorisation",
    "Documentation": "Documentation",
    "Miscellaneous Chores": "Divers",
    "Reverts": "Annulations",
    "Build System": "Construction",
    "Continuous Integration": "Intégration continue",
    "Tests": "Tests",
    "Styles": "Style",
}
HEADER = re.compile(
    r"^## (?:\[(?P<v1>\d+\.\d+\.\d+)\]\((?P<url>[^)]*)\)|(?P<v2>\d+\.\d+\.\d+)) \((?P<date>\d{4}-\d{2}-\d{2})\)\s*$"
)
COMMIT_LINK = re.compile(r" \(\[[0-9a-f]{7,40}\]\(https?://[^)]*\)\)")


def key(version):
    return tuple(int(part) for part in version.split("."))


def read(path):
    try:
        return Path(path).read_text(encoding="utf-8")
    except OSError:
        return ""


ours = read(ours_file)
upstream = read(upstream_file)

# Découpe du CHANGELOG amont en versions
versions = []  # (version, date, url, lignes)
for line in upstream.splitlines():
    match = HEADER.match(line)
    if match:
        versions.append([match["v1"] or match["v2"], match["date"], match["url"] or "", []])
    elif versions:
        versions[-1][3].append(line)


def already_there(version):
    return re.search(rf"^## {re.escape(version)}(\s|$)", ours, re.M) is not None


def render(version, date, url, lines):
    out = [f"## {version} ({date})", ""]
    intro = f"Mise à jour vers l'image client MyElectricalData {version}."
    if url:
        intro += f" [Détail des changements]({url})"
    out += [intro, ""]
    body = []
    section = None
    for line in lines:
        title = re.match(r"^### (.+?)\s*$", line)
        if title:
            section = TITLES.get(title.group(1), title.group(1))
            body.append(["### " + section, []])
        elif line.strip() and body:
            body[-1][1].append(COMMIT_LINK.sub("", line))
    body = [(head, items) for head, items in body if items]
    if not body:
        out += ["Pas de changement notable côté MyElectricalData.", ""]
    for head, items in body:
        out += [head, ""] + items + [""]
    return "\n".join(out).rstrip("\n")


entries = []
for version, date, url, lines in versions:
    if key(current) < key(version) <= key(latest) and not already_there(version):
        entries.append(render(version, date, url, lines))

# Le CHANGELOG amont est introuvable ou n'a pas la version attendue : entrée minimale
if not entries and not any(v[0] == latest for v in versions) and not already_there(latest):
    entries.append(f"## {latest}\n\n- Mise à jour vers l'image client {latest}.")

print("\n\n".join(entries))
