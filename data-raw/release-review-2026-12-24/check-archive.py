"""Compare a local .jmo with the checkout, then test its actual teaching workbooks."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import zipfile

import yaml


def require(ok, message):
    if not ok:
        raise ValueError(message)


def validate(archive, root, meta, output):
    name = meta["name"]
    require(archive.testzip() is None, "Archive CRC check failed")
    names = archive.namelist()
    require(len(names) == len(set(names)), "Duplicate archive paths")
    require(not any(part.startswith("._") or part in {".DS_Store", "__MACOSX"}
                    for path in names for part in Path(path).parts), "Finder metadata in module")
    for manifest in ["jamovi.yaml", "jamovi-full.yaml"]:
        actual = yaml.safe_load(archive.read(f"{name}/{manifest}"))
        for field in ["name", "version", "datasets"]:
            require(actual[field] == meta[field], f"{manifest} differs on {field}")
        expected = sorted(x["name"] for x in meta["analyses"])
        require(len(expected) == 14, "Review the expected set of analyses")
        require(sorted(x["name"] for x in actual["analyses"]) == expected, manifest)
    for lang in ["en", "tr"]:
        catalog = archive.read(f"{name}/R/{name}/i18n/{lang}.json")
        require(catalog == (root / "inst/i18n" / f"{lang}.json").read_bytes(),
                f"Stale {lang} catalog")
        messages = json.loads(catalog)["locale_data"]["messages"]
        empty = sum(1 for k, v in messages.items() if k and not any(v))
        if lang == "tr":
            require(empty == 0, f"Empty Turkish entries: {empty}")
        print(lang, "untranslated entries", empty)
    paths = {x["path"] for x in meta["datasets"]}
    copies = [p for p in names if p.endswith(".omv")]
    require(len(paths) == 9 and {Path(x).name for x in copies} == paths,
            "Unexpected workbook inventory")
    for path in paths:
        require(Path(path).name == path, "Expected a workbook filename")
        data = archive.read(f"{name}/data/{path}")
        require(data == (root / "data" / path).read_bytes(), f"Stale workbook {path}")
        for copy in copies:
            if Path(copy).name == path:
                require(archive.read(copy) == data, f"Different copy in {copy}")
        (output / path).write_bytes(data)
    print(len(paths), "workbooks in", len(copies), "locations", flush=True)
    subprocess.run(["Rscript", "--vanilla", str(root / "data-raw/validate-gui-examples.R"),
                    str(output)], check=True)


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[2]
    meta = yaml.safe_load((root / "jamovi/0000.yaml").read_text(encoding="utf-8"))
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, nargs="?",
                        default=root / f"{meta['name']}_{meta['version']}.jmo")
    path = parser.parse_args().archive
    with tempfile.TemporaryDirectory() as folder, zipfile.ZipFile(path) as archive:
        validate(archive, root, meta, Path(folder))
    print("SHA256", hashlib.sha256(path.read_bytes()).hexdigest())
