"""Copy shared BersihIn brand & UI screenshot assets from the Flutter repo root into video/assets/img/ before rendering."""
import pathlib
import shutil

PITCH_ROOT = pathlib.Path(__file__).resolve().parent.parent
REPO_ROOT = PITCH_ROOT.parent
DST_IMG = PITCH_ROOT / "video" / "assets" / "img"
DST_IMG.mkdir(parents=True, exist_ok=True)

SHARED_ASSETS = [
    REPO_ROOT / "assets" / "icons" / "app_logo_mark.png",
    REPO_ROOT / "assets" / "icons" / "qris.svg",
    REPO_ROOT / "assets" / "icons" / "ewallet.svg",
    REPO_ROOT / "assets" / "icons" / "virtual_account.svg",
    REPO_ROOT / "docs" / "screenshots" / "bersihin_home.png",
    REPO_ROOT / "docs" / "screenshots" / "bersihin_promo.png",
]


def main():
    for src in SHARED_ASSETS:
        if not src.exists():
            raise FileNotFoundError(f"Missing shared asset: {src}")
        dst = DST_IMG / src.name
        shutil.copy2(src, dst)
        print(f"Synced {src.relative_to(REPO_ROOT)} -> {dst.relative_to(PITCH_ROOT)}")


if __name__ == "__main__":
    main()
