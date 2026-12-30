"""Generate relaxed-tempo prosody-engineered micro-chunk VO for Technopreneur v2 (105.0s target)."""
import asyncio
import json
import pathlib
import subprocess
import edge_tts

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "vo_tp_v2"
OUT.mkdir(exist_ok=True)
CHUNKS_DIR = OUT / "chunks"
CHUNKS_DIR.mkdir(exist_ok=True)

VOICE = "id-ID-ArdiNeural"

# Relaxed, poised keynote prosody (NO rushing!)
PROSODY = {
    "hook":  ("-2%", "+3Hz"),
    "emph":  ("-5%", "+2Hz"),
    "info":  ("-2%", "+0Hz"),
    "close": ("-6%", "-2Hz"),
}

# (id, scene, prosody, pause_after_s, subtitle_text, phonetic_tts_text)
# Fixes: "MVP" -> "em fi pi", "margin" -> "marjin"
CHUNKS = [
    # --- Scene 1: Problem Statement, Kesibukan & Celah Pasar (~20-22s) ---
    ("s1_0", "scene1", "hook",  0.30, "Padatnya jadwal kuliah dan kerja",
     "Padatnya jadwal kuliah dan kerja,"),
    ("s1_1", "scene1", "hook",  0.55, "sering membuat kamar kos terbengkalai karena tidak sempat dibersihkan.",
     "sering membuat kamar kos terbengkalai karena tidak sempat dibersihkan."),
    ("s1_2", "scene1", "info",  0.30, "Di sisi lain, di kota berkembang seperti Magelang,",
     "Di sisi lain, di kota berkembang seperti Magelang,"),
    ("s1_3", "scene1", "info",  0.55, "jasa kebersihan yang siap menangani hunian ringkas masih jarang.",
     "jasa kebersihan yang siap menangani hunian ringkas masih jarang."),
    ("s1_4", "scene1", "emph",  0.45, "Kalaupun ada, prosesnya masih manual.",
     "Kalaupun ada, prosesnya masih manual."),
    ("s1_5", "scene1", "info",  0.30, "Harga tidak jelas di awal, pesan lewat chat berbelit,",
     "Harga tidak jelas di awal, pesan lewat cet berbelit,"),
    ("s1_6", "scene1", "info",  0.00, "dan paketnya sering tidak cocok untuk ukuran kamar kos.",
     "dan paketnya sering tidak cocok untuk ukuran kamar kos."),

    # --- Scene 2: Solusi & Diagram Ekosistem BersihIn (~14s) ---
    ("s2_0", "scene2", "emph",  0.52, "Di sinilah BersihIn hadir.",
     "Di sinilah BersihIn hadir."),
    ("s2_1", "scene2", "info",  0.30, "Sebuah platform mobile yang menangkap peluang tersebut",
     "Sebuah pletform mobail yang menangkap peluang tersebut,"),
    ("s2_2", "scene2", "info",  0.30, "dengan menyederhanakan pemesanan jasa kebersihan,",
     "dengan menyederhanakan pemesanan jasa kebersihan,"),
    ("s2_3", "scene2", "info",  0.00, "menstandarkan layanan, dan menyesuaikan paket sesuai tipe hunian.",
     "menstandarkan layanan, dan menyesuaikan paket sesuai tipe hunian."),

    # --- Scene 3: Bukti Produk & 5-Step User Journey (~26-27s) ---
    ("s3_0", "scene3", "emph",  0.28, "Saat ini, prototipe aplikasi mobile BersihIn",
     "Saat ini, prototipe aplikasi mobail BersihIn"),
    ("s3_1", "scene3", "emph",  0.55, "sudah dirancang mencakup alur pemesanan utuh.",
     "sudah dirancang mencakup alur pemesanan utuh."),
    ("s3_2", "scene3", "info",  0.32, "Pengguna cukup memilih tipe hunian dari kos, apartemen, hingga rumah,",
     "Pengguna cukup memilih tipe hunian dari kos, apartemen, hingga rumah,"),
    ("s3_3", "scene3", "info",  0.55, "melihat harga transparan lengkap dengan layanan tambahan dan promo.",
     "melihat harga transparan lengkap dengan layanan tambahan dan promo."),
    ("s3_4", "scene3", "info",  0.35, "Lalu atur jadwal fleksibel,",
     "Lalu atur jadwal fleksibel,"),
    ("s3_5", "scene3", "info",  0.50, "bayar praktis lewat QRIS, e-wallet, atau Virtual Account,",
     "bayar praktis lewat Kris, i-wolet, atau Virtual Ekaun,"),
    ("s3_6", "scene3", "info",  0.00, "hingga pantau petugas secara real-time.",
     "hingga pantau petugas secara ril taim."),

    # --- Scene 4: Matriks Kompetitor 2x2 & Peta Klaster Magelang (~16s) ---
    ("s4_0", "scene4", "hook",  0.55, "Lalu, mengapa BersihIn punya peluang?",
     "Lalu, mengapa BersihIn punya peluang?"),
    ("s4_1", "scene4", "info",  0.50, "Jasa konvensional memang dekat secara lokal, tapi belum terstandar.",
     "Jasa konvensional memang dekat secara lokal, tapi belum terstandar."),
    ("s4_2", "scene4", "info",  0.55, "Sementara aplikasi besar masih terpusat di kota metropolitan.",
     "Sementara aplikasi besar masih terpusat di kota metropolitan."),
    ("s4_3", "scene4", "emph",  0.30, "BersihIn mengisi ruang kosong di antaranya",
     "BersihIn mengisi ruang kosong di antaranya,"),
    ("s4_4", "scene4", "emph",  0.00, "lewat pendekatan hyper-local, dimulai dari Magelang.",
     "lewat pendekatan haiper lokal, dimulai dari Magelang."),

    # --- Scene 5: Diagram Alur Model Bisnis & Sumber Pendapatan (~16s) ---
    ("s5_0", "scene5", "emph",  0.55, "Dari sisi model bisnis, BersihIn bertumpu pada tiga sumber pendapatan.",
     "Dari sisi model bisnis, BersihIn bertumpu pada tiga sumber pendapatan."),
    ("s5_1", "scene5", "info",  0.50, "Pertama, komisi platform dari setiap transaksi mitra cleaner.",
     "Pertama, komisi pletform dari setiap transaksi mitra kliner."),
    ("s5_2", "scene5", "info",  0.50, "Kedua, margin dari layanan tambahan seperti cuci AC dan deep cleaning.",
     "Kedua, marjin dari layanan tambahan seperti cuci AC dan dip klining."),
    ("s5_3", "scene5", "emph",  0.28, "Ketiga, paket langganan bulanan bagi anak kos",
     "Ketiga, paket langganan bulanan bagi anak kos,"),
    ("s5_4", "scene5", "emph",  0.00, "dan kerja sama pengelola kos.",
     "dan kerja sama pengelola kos."),

    # --- Scene 6: Roadmap Eksekusi & Penutup Pitching (~12s) ---
    ("s6_0", "scene6", "info",  0.30, "Ke depan, fokus kami adalah validasi MVP",
     "Ke depan, fokus kami adalah validasi em fi pi,"),
    ("s6_1", "scene6", "info",  0.30, "dan uji coba di kawasan kampus serta kos-kosan Magelang,",
     "dan uji coba di kawasan kampus serta kos-kosan Magelang,"),
    ("s6_2", "scene6", "info",  0.60, "sebelum berekspansi ke kota berkembang lainnya.",
     "sebelum berekspansi ke kota berkembang lainnya."),
    ("s6_3", "scene6", "close", 0.35, "BersihIn.",
     "BersihIn."),
    ("s6_4", "scene6", "close", 0.00, "Clean space, clear mind.",
     "Klin speis, klir main."),
]


def probe_dur(path: pathlib.Path) -> float:
    out = subprocess.check_output(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)],
        text=True,
    ).strip()
    return float(out)


async def synth_chunk(cid: str, prosody: str, tts_text: str):
    mp3_path = CHUNKS_DIR / f"{cid}.mp3"
    wav_path = CHUNKS_DIR / f"{cid}.wav"
    meta_path = CHUNKS_DIR / f"{cid}.json"
    if wav_path.exists() and meta_path.exists():
        return json.loads(meta_path.read_text(encoding="utf-8"))

    rate, pitch = PROSODY[prosody]
    last_err = None
    for attempt in range(1, 6):
        try:
            comm = edge_tts.Communicate(tts_text, VOICE, rate=rate, pitch=pitch, boundary="WordBoundary")
            words = []
            with open(mp3_path, "wb") as f:
                async for ch in comm.stream():
                    if ch["type"] == "audio":
                        f.write(ch["data"])
                    elif ch["type"] in ("WordBoundary", "SentenceBoundary"):
                        words.append({
                            "text": ch["text"],
                            "start": ch["offset"] / 1e7,
                            "end": (ch["offset"] + ch["duration"]) / 1e7,
                        })
            if not words:
                raise RuntimeError("No word boundaries returned")
            break
        except Exception as e:
            last_err = e
            print(f"  retry {attempt}/5 for {cid}: {type(e).__name__}")
            await asyncio.sleep(1.4 * attempt)
    else:
        raise last_err

    trim_start = max(0.0, words[0]["start"] - 0.03)
    trim_end = words[-1]["end"] + 0.09
    seg_dur = max(0.15, trim_end - trim_start)
    subprocess.run(
        [
            "ffmpeg", "-y", "-hide_banner", "-loglevel", "error",
            "-ss", f"{trim_start:.3f}",
            "-i", str(mp3_path),
            "-t", f"{seg_dur:.3f}",
            "-ar", "48000", "-ac", "2",
            "-af", f"afade=t=in:st=0:d=0.015,afade=t=out:st={max(0.05, seg_dur - 0.025):.3f}:d=0.025",
            "-c:a", "pcm_s16le",
            str(wav_path),
        ],
        check=True,
    )
    dur = probe_dur(wav_path)
    meta = {
        "id": cid,
        "prosody": prosody,
        "dur": round(dur, 3),
        "wav": str(wav_path),
        "words": words,
    }
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=1), encoding="utf-8")
    await asyncio.sleep(0.55)
    return meta


async def main():
    by_scene = {}
    for cid, scene, prosody, pause, sub, tts in CHUNKS:
        meta = await synth_chunk(cid, prosody, tts)
        rec = {
            "id": cid,
            "scene": scene,
            "prosody": prosody,
            "dur": meta["dur"],
            "pause_after": pause,
            "sub": sub,
            "tts": tts,
            "wav": meta["wav"],
        }
        by_scene.setdefault(scene, []).append(rec)
        print(f"  {cid:5s} [{prosody:5s}] dur={meta['dur']:5.2f}s (+{pause:.2f}s) | {sub}")

    print("\n--- SCENE TOTALS (RAW RELAXED PACE) ---")
    summary = {}
    grand = 0.0
    for sc, items in by_scene.items():
        tot = sum(x["dur"] + x["pause_after"] for x in items)
        grand += tot
        summary[sc] = {"total_vo_dur": round(tot, 3), "chunks": items}
        print(f"  {sc}: {tot:.3f}s ({len(items)} chunks)")
    print(f"  GRAND TOTAL VO (with internal pauses): {grand:.3f}s")
    (OUT / "manifest.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")


if __name__ == "__main__":
    asyncio.run(main())
