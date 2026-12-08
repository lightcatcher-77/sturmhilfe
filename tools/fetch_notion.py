#!/usr/bin/env python3
"""Liest die zwei Notion-Datenbanken direkt per API und schreibt tage.json und gedanken.json.

Aufruf: python3 tools/fetch_notion.py AUSGABEORDNER

Der Zugangsschlüssel steht nicht im Code: In GitHub Actions kommt er aus dem Secret NOTION_TOKEN
(Umgebungsvariable), in einer Claude-Umgebung setzt das Netzwerk den Authorization-Header selbst ein. Die Integration braucht nur Leserechte auf beide Datenbanken.
"""
import json, os, sys, pathlib, urllib.request

TAGE_DS = "1080de9a-5751-46bd-ae0b-c1087d8047b9"      # Meine Recovery Zone
GEDANKEN_DS = "eb11de36-ac3b-49ff-a832-271db0ecd1dd"  # Gedanken-Statistik
ITEMS = ["Bilder", "Edging", "Pornografie", "Masturbation", "Lüstern", "Scrollen",
         "Fantasien", "Chaos in mir", "Zeit mit Gott", "Lesen", "Zeit draußen"]


def query(ds):
    out, cursor = [], None
    while True:
        body = {"page_size": 100}
        if cursor:
            body["start_cursor"] = cursor
        headers = {"Notion-Version": "2025-09-03", "Content-Type": "application/json"}
        if os.environ.get("NOTION_TOKEN"):
            headers["Authorization"] = "Bearer " + os.environ["NOTION_TOKEN"]
        req = urllib.request.Request(
            f"https://api.notion.com/v1/data_sources/{ds}/query",
            data=json.dumps(body).encode(), method="POST", headers=headers)
        with urllib.request.urlopen(req, timeout=60) as r:
            d = json.load(r)
        out += d["results"]
        if not d.get("has_more"):
            return out
        cursor = d["next_cursor"]


def text(prop):
    return "".join(x.get("plain_text", "") for x in (prop.get("rich_text") or prop.get("title") or []))


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    out = pathlib.Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    tage = []
    for p in query(TAGE_DS):
        pr = p["properties"]
        row = {"date:Datum:start": ((pr.get("Datum") or {}).get("date") or {}).get("start"),
               "Notiz": text(pr.get("Notiz", {}))}
        for i in ITEMS:
            row[i] = ((pr.get(i) or {}).get("status") or {}).get("name", "Offen")
        tage.append(row)
    gedanken = []
    for p in query(GEDANKEN_DS):
        pr = p["properties"]
        gedanken.append({"Gedanke": text(pr.get("Gedanke", {})),
                         "Einträge": json.dumps([x["id"] for x in pr.get("Einträge", {}).get("relation", [])])})
    (out / "tage.json").write_text(json.dumps({"results": tage}, ensure_ascii=False))
    (out / "gedanken.json").write_text(json.dumps({"results": gedanken}, ensure_ascii=False))
    print(f"{len(tage)} Tage, {len(gedanken)} Gedanken gelesen")


main()
