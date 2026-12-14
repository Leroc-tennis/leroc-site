#!/usr/bin/env python3
"""Récupère les métadonnées et images disponibles des flux RSS tennis francophones."""
import json
import re
import urllib.request
import xml.etree.ElementTree as ET
from datetime import datetime, timezone
from email.utils import parsedate_to_datetime
from html import unescape
from pathlib import Path

FEEDS = [
    ("Franceinfo", "https://www.franceinfo.fr/sports/tennis.rss"),
    ("RFI", "https://www.rfi.fr/fr/tag/tennis/rss"),
    ("RTBF", "https://rss.rtbf.be/article/rss/highlight_rtbf_sport-tennis.xml?source=internal"),
]
HEADERS = {"User-Agent": "LEROC-Tennis-News/1.0 (RSS reader; contact: site LEROC)"}

def clean(value):
    value = re.sub(r"<[^>]+>", " ", value or "")
    return re.sub(r"\\s+", " ", unescape(value)).strip()

def parse_date(value):
    if not value:
        return None
    try:
        dt = parsedate_to_datetime(value)
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        return dt.astimezone(timezone.utc).isoformat()
    except Exception:
        return None

def local_name(tag):
    return tag.rsplit("}", 1)[-1].lower()

def find_image(item):
    # Priorité aux images explicitement publiées dans le flux RSS.
    for node in item.iter():
        name = local_name(node.tag)
        candidate = None
        if name in ("content", "thumbnail", "enclosure"):
            candidate = node.attrib.get("url") or node.attrib.get("href")
        if candidate and candidate.startswith("https://"):
            media_type = (node.attrib.get("type") or "").lower()
            if name != "enclosure" or not media_type or media_type.startswith("image/"):
                return candidate
    # Certains flux intègrent directement une image dans la description.
    for field in ("description", "encoded"):
        node = next((child for child in item if local_name(child.tag) == field), None)
        if node is not None:
            match = re.search(r'<img[^>]+(?:src|data-src)=["\\'](https://[^"\\']+)["\\']', node.text or "", re.I)
            if match:
                return unescape(match.group(1))
    return None

items = {}
for source, url in FEEDS:
    try:
        request = urllib.request.Request(url, headers=HEADERS)
        with urllib.request.urlopen(request, timeout=20) as response:
            root = ET.fromstring(response.read())
        for item in root.findall(".//item"):
            title = clean(item.findtext("title"))
            link = (item.findtext("link") or "").strip()
            description = clean(item.findtext("description"))
            pub_date = parse_date(item.findtext("pubDate"))
            if not title or not link.startswith("https://"):
                continue
            key = link.split("#", 1)[0]
            items[key] = {
                "title": title[:240],
                "summary": description[:320],
                "url": link,
                "source": source,
                "published_at": pub_date,
                "image_url": find_image(item),
            }
    except Exception as exc:
        print(f"Flux indisponible ({source}): {exc}")

articles = list(items.values())
articles.sort(key=lambda x: x["published_at"] or "", reverse=True)
articles = articles[:15]
payload = {
    "updated_at": datetime.now(timezone.utc).isoformat(),
    "sources": [name for name, _ in FEEDS],
    "articles": articles,
}
Path("data").mkdir(exist_ok=True)
Path("data/actualites-tennis.json").write_text(
    json.dumps(payload, ensure_ascii=False, indent=2) + "\\n",
    encoding="utf-8",
)
print(f"{len(articles)} articles enregistrés.")
if not articles:
    raise SystemExit("Aucun article récupéré : ne pas remplacer le fichier de données par une liste vide.")
