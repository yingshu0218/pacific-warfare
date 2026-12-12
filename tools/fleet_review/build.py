"""Produce a portable review index from actual Godot screenshots. No web service required."""
import argparse
import csv
import hashlib
import json
import re
from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REFS = ROOT / "docs/references/fleet"
NATIONS = {"us":54, "jp":51, "de":24}
ROSTER_DATES = {"us":"2026-12-03", "jp":"2026-12-03", "de":"2026-12-12"}
VIEWS = ("angle","side","top")
AIR_VIEWS = VIEWS + ("front", "belly", "rear")
AIR_COUNTS = {"US": 11, "JP": 10, "DE": 12}
OVERVIEWS = {"all": "全部", "us": "美国", "jp": "日本", "de": "德国", "all_angled": "全景斜视"}


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def entries(dimensions):
    reviews = read(REFS / "exterior-review.json")
    photos = read(REFS / "exterior-photos.json")
    catalog = read(ROOT / "data/visual_catalogs/all_exteriors.json")
    selected = [e for e in catalog if e["kind"] == "ship"]
    keys = [f"{n}{i+1:02d}" for n, total in NATIONS.items() for i in range(total)]
    if [r["fleet_key"] for r in reviews] != keys or sorted(e.get("fleet_key","") for e in selected) != sorted(keys):
        raise ValueError("Incomplete or duplicated fleet plan")
    if len({e["label"].split(" · ")[0] for e in selected}) != len(keys):
        raise ValueError("A ship appears more than once in the gallery")
    by_key = {entry["fleet_key"]:entry for entry in selected}
    measured_ships = read(dimensions)["ships"]
    by_id = {entry["id"]:entry for entry in measured_ships}
    if len(measured_ships) != len(keys) or set(by_id) != {e["id"] for e in selected}:
        raise ValueError("Rebuild the overview for the current single-edition fleet")
    aliases = {}
    for nation, date in ROSTER_DATES.items():
        source = REFS / f"{date}-{nation}-ship-appearance-readiness-zh.csv"
        with source.open(encoding="utf-8-sig", newline="") as stream:
            roster = list(csv.reader(stream))[1:]
        national = [r for r in reviews if r["fleet_key"].startswith(nation)]
        actual = [(r["plan_id"],r["label"],r["target_period"]) for r in national]
        if actual != [(row[1],row[2],row[4]) for row in roster]:
            raise ValueError(f"{nation} roster and selected editions have diverged")
        if nation == "de":
            for record, row in zip(national, roster):
                if record["evidence"] != row[5] or not row[6]:
                    raise ValueError(f"Check German evidence and aliases for {row[2]}")
                aliases[record["fleet_key"]] = row[6].split("|")
    for record in reviews:
        key = record["fleet_key"]
        exhibit = by_key[key]
        measured = by_id[record["asset_id"]]
        if key in photos:
            pages = {source["url"] for source in record["sources"]}
            if not photos[key] or any(photo["source_page"] not in pages or
                                      len(photo["sha256"]) != 64 for photo in photos[key]):
                raise ValueError(f"Check photographic evidence for {key}")
        if (exhibit["id"] != record["asset_id"] or exhibit["date"] != record["scene_period"]
                or exhibit["scene"] != measured["scene"] or measured["display_country"] != key[:2]
                or not record["sources"] or record["evidence"] not in ("A","B","C","D")):
            raise ValueError(f"Stale model or review for {key}")
        # Retain earlier research requests only in the source ledger.
        public = {k:v for k,v in record.items() if k != "target_period"}
        yield dict(public, title=exhibit["label"], aliases=aliases.get(key, []), kind=measured["display_type"],
                   length=round(measured["hull_length_m"],2), beam=round(measured["hull_width_m"],2))


def aircraft_entries(metrics):
    """Only include current editions, but allocate display numbers in archive order."""
    catalog = [e for e in read(ROOT / "data/visual_catalogs/all_exteriors.json") if e["kind"] == "aircraft"]
    selected = {e["air_key"]: (e, f"{i:02}") for i, e in enumerate(catalog, 1) if not e.get("superseded_by")}
    measured = read(metrics)
    expected = [f"{c}-A{n:02}" for c, count in AIR_COUNTS.items() for n in range(1, count+1)]
    if set(selected) != set(expected) or [m["key"] for m in measured] != expected:
        raise ValueError("Check aircraft editions and regenerate the measurements")
    german = {r["air_key"]: r for r in read(REFS.parent / "aircraft/de_archive/sources.json")["aircraft"]}
    observations = {
        "US-A01": "座舱下方的机号已换成浅色，移到整块深色蒙皮内。",
        "US-A06": "修正桨叶根部与整流罩之间的空隙。正视可检查倒海鸥翼，侧视可检查桨叶衔接。",
        "US-A07": "两侧机号分别贴合左右尾梁外侧，避开正侧视时被遮住的中央座舱。",
        "US-A09": "机号向座舱方向移动，避开机头侧面的深色细节。",
        "JP-A01": "零战只展示现有较晚的五二型甲。二一型场景保留，供旧场景引用。",
        "JP-A03": "机号移到机身后段，避开两侧的螺旋桨和整流罩。",
        "JP-A04": "机号前移后，平尾不再遮挡数字的上缘。",
        "JP-A06": "主起落架和尾轮的支柱现与机体相接。机号位于机身圆标后方。",
        "JP-A07": "已修正尾轮与机腹之间的缝隙，并检查两侧起落架与翼面的衔接。",
        "JP-A08": "机号已前移到水平尾翼前方。侧视可检查机号和机身圆标之间的距离。",
        "JP-A09": "机号已移出平尾遮挡区，座舱后的天线杆与蒙皮相接。",
    }
    for m in measured:
        key = m["key"]
        item, number = selected[key]
        if (m["id"] != item["id"] or m["number"] != number or
                not (m["span"] > 5 and m["length"] > 5 and m["triangles"] > 0)):
            raise ValueError(f"Stale scene or invalid measurements for {key}")
        sources = []
        rechecked = False
        note = observations.get(key, "六个角度均取自同一架展模。尺寸包含可见的外部突出部分。")
        if key.startswith("DE"):
            record = german[key]
            rechecked = record.get("rechecked", False)
            if (record["id"] != item["id"] or record["label"] != item["label"]
                    or record["period"] != item["date"].removesuffix(" · 静态外观")):
                raise ValueError(f"Check German airframe references for {key}")
            note = record["focus"] + "。" + record["limitation"]
            if key == "DE-A12":
                note = "机号移至机身标记后方，避开机翼遮挡。" + note
            urls = dict.fromkeys(r["source_page"] for r in record["references"])
            sources = [{"title": f"外观资料 {i}", "url": url} for i, url in enumerate(urls, 1)]
        date = item["date"].split(" subtype")[0].split(" Model")[0].removesuffix(" · 静态外观")
        yield dict(fleet_key=key, asset_id=item["id"], title=item["label"], label=item["label"], aliases=[],
                   kind="aircraft", evidence="model", scene_period=date, number=number, review=note, sources=sources,
                   length=round(m["length"],2), beam=round(m["span"],2), rechecked=rechecked)


def build_comparison(pictures, data):
    """Reuse the six selected renders and the same sRGB values as the game."""
    palette = (ROOT / "scripts/presentation/models/national_paint.gd").read_text(encoding="utf-8")
    presets = [
        ("美国", "海军蓝灰", "us03", "US-A02"),
        ("日本", "深灰、木色与深绿", "jp02", "JP-A01"),
        ("德国", "浅钢灰与灰绿", "de01", "DE-A05"),
    ]
    sections = []
    for nation, caption, ship, plane in presets:
        code = ship[:2].upper()
        block = palette.split(f"const {code} := {{", 1)[1].split("}", 1)[0]
        colours = dict(re.findall(r'"(\w+)":\s*Color\("([\da-f]{6})"\)', block))
        samples = "".join(f'<i style="--sample:#{colours[role]}" title="{label} · #{colours[role]}"></i>'
                          for role, label in (("hull", "舰体"), ("deck", "甲板"),
                                              ("top", "机身上表面"), ("underside", "机身下表面")))
        parts = [f'<section style="--hull:#{colours["hull"]}"><div class="title"><h2>{nation}</h2>'
                 f'<span>{caption}</span><div class="swatches">{samples}</div></div>']
        for key, label, group in [(ship, "舰船", "ship"), (plane, "飞机", "air")]:
            entries = [r for r in data if r["fleet_key"][:2].upper() == code
                       and (r["kind"] == "aircraft") == (group == "air")]
            options = []
            for item in entries:
                value = item["fleet_key"]
                state = " selected" if value == key else ""
                options.append(f'<option value="{value}"{state}>{escape(item["title"])}</option>')
            if key not in {r["fleet_key"] for r in entries}:
                raise ValueError(f"Unknown comparison preset {key}")
            parts.append(f'<figure class="{group}"><a><img alt=""></a><figcaption>'
                         f'<select aria-label="{nation}{label}">{"".join(options)}</select>'
                         '<a></a></figcaption></figure>')
        sections.append("".join(parts) + "</section>")
    template = Path(__file__).with_name("colours.html").read_text(encoding="utf-8")
    (pictures / "colours.html").write_text(template.replace("<!-- NATIONS -->", "\n".join(sections)),
                                           encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pictures",type=Path,help="Directory written by render_fleet_editions.gd")
    parser.add_argument("dimensions",type=Path,help="static_fleet_dimensions.json from test_static_fleet.gd")
    parser.add_argument("--aircraft",type=Path,help="Include six aircraft views and metrics from test_aircraft_gallery.gd")
    args = parser.parse_args()
    data = list(entries(args.dimensions))
    ship_count = len(data)
    if args.aircraft:
        data.extend(aircraft_entries(args.aircraft))
    hashes = set()
    for entry in data:
        # Optional exports from export_studies.gd travel with the offline gallery.
        model = f"{entry['fleet_key']}-{entry['asset_id'].removesuffix('_study')}.glb"
        path = args.pictures / "models" / model
        if path.is_file():
            with path.open("rb") as f:
                header = f.read(12)
            if (header[:8] != b"glTF\x02\x00\x00\x00" or
                    int.from_bytes(header[8:12], "little") != path.stat().st_size):
                raise ValueError(f"Invalid model {model}")
            entry["model"] = "models/" + model
        for angle in (AIR_VIEWS if entry["kind"]=="aircraft" else VIEWS):
            file = args.pictures / f"{entry['fleet_key']}-{angle}.webp"
            raw = file.read_bytes()
            digest = hashlib.sha256(raw).digest()
            if raw[8:12]!=b"WEBP" or len(raw)<4096 or digest in hashes:
                raise ValueError(f"Invalid or duplicate image {file}")
            hashes.add(digest)
    template = Path(__file__).with_name("review.html").read_text(encoding="utf-8")
    total = f"{ship_count} 艘舰 · {len(data)-ship_count} 型飞机" if args.aircraft else f"{ship_count} 艘 · 静态展模"
    template = template.replace("<!-- TOTAL -->", total)
    template = template.replace("<!-- HEADING -->", "海空展厅" if args.aircraft else "三国舰影")
    if args.aircraft:
        build_comparison(args.pictures, data)
        template = template.replace("<!-- COMPARE -->", '<a href="colours.html">三国涂装对照 ↗</a>')
    charts = []
    for mode, caption in OVERVIEWS.items():
        file = args.pictures / f"fleet_{mode}.png"
        if file.is_file():
            charts.append(f'<a href="{file.name}" target="_blank" rel="noopener">{caption}</a>')
    if charts:
        template = template.replace(
            "<!-- CHARTS -->",
            f'<nav aria-label="舰船等比例总览"><strong>舰船等比例总览 · {ship_count} 艘</strong>'
            + "".join(charts) + "</nav>",
        )
    records = json.dumps(data,ensure_ascii=False,separators=(",",":")).replace("<","\\u003c")
    target = args.pictures / "index.html"
    target.write_text(template.replace("/* RECORDS */[]",records),encoding="utf-8")
    print(f"Verified {len(data)} entries and {len(hashes)} unique captures in {target}")


if __name__ == "__main__":
    main()
