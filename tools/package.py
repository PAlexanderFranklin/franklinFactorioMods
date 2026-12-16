import json
import shutil
import zipfile
from pathlib import Path

def package_mod(mod_dir: Path, dist_dir: Path) -> Path:
    info = json.loads((mod_dir / "info.json").read_text(encoding="utf-8"))
    archive_stem = f"{info['name']}_{info['version']}"
    dist_dir.mkdir(parents=True, exist_ok=True)
    zip_path = dist_dir / f"{archive_stem}.zip"

    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
        for file_path in sorted(mod_dir.rglob("*")):
            if file_path.is_file() and not file_path.name.startswith(".") and not file_path.name.endswith(".py"):
                arcname = Path(archive_stem) / file_path.relative_to(mod_dir)
                zf.write(file_path, arcname)

    return zip_path

if __name__ == "__main__":
    out = package_mod(Path("mods/py-monofuel-converter"), Path("dist"))
    print(f"Built {out}")
    out = package_mod(Path("mods/py-anime-science"), Path("dist"))
    print(f"Built {out}")
