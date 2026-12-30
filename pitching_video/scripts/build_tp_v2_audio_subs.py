"""Build exact 105.0s relaxed-pace studio-mastered Technopreneur v2 audio + SFX + strictly non-overlapping subtitles."""
import json
import pathlib
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
TP_DIR = ROOT / "vo_tp_v2"
PACED_DIR = TP_DIR / "paced"
PACED_DIR.mkdir(exist_ok=True)
SFX_DIR = ROOT / "sfx"
OUT_DIR = ROOT / "build"
OUT_DIR.mkdir(exist_ok=True)

TOTAL_DURATION = 105.0

# Gentle pitch-preserving fine-tune accounting for 0.12s silence baked into edge-tts chunks:
# Effective speed vs neutral ArdiNeural: hook ~1.10x, info ~1.12x, emph ~1.05x, close 0.94x (untouched!)
# Dramatically calmer & more poised than v1 (~1.27x) while hitting EXACT 105.000s with full 26.6s Scene 3!
TEMPO = {
    "hook":  1.12,
    "info":  1.14,
    "emph":  1.11,
    "close": 1.00,
}

# WAV-to-WAV gaps (each chunk already contains ~0.03s lead + ~0.09s tail = 0.12s baked silence)
# So 0.18s WAV gap = 0.30s audible phrase breath; 0.38-0.43s WAV gap = 0.50-0.55s audible sentence breath!
PAUSE_OVERRIDE = {
    "s1_0": 0.18, "s1_1": 0.40, "s1_2": 0.18, "s1_3": 0.40, "s1_4": 0.35, "s1_5": 0.18,
    "s2_0": 0.38, "s2_1": 0.18, "s2_2": 0.18,
    # Scene 3: natural UI-demo beats after Jadwal (1.35s for 10:00 tap) & Bayar (1.15s for Chime success modal)
    # so EVERY screen matches its exact subtitle 100%!
    "s3_0": 0.18, "s3_1": 0.38, "s3_2": 0.20, "s3_3": 0.40, "s3_4": 1.35, "s3_5": 1.15,
    "s4_0": 0.40, "s4_1": 0.38, "s4_2": 0.40, "s4_3": 0.18,
    "s5_0": 0.38, "s5_1": 0.36, "s5_2": 0.36, "s5_3": 0.18,
    "s6_0": 0.18, "s6_1": 0.18, "s6_2": 0.48, "s6_3": 0.22,
}


def probe_dur(path: pathlib.Path) -> float:
    out = subprocess.check_output(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)],
        text=True,
    ).strip()
    return float(out)


def fmt_srt(sec: float) -> str:
    ms = int(round(sec * 1000))
    h, ms = divmod(ms, 3600000)
    m, ms = divmod(ms, 60000)
    s, ms = divmod(ms, 1000)
    return f"{h:02d}:{m:02d}:{s:02d},{ms:03d}"


def prepare_chunks():
    manifest = json.loads((TP_DIR / "manifest.json").read_text(encoding="utf-8"))
    timeline = []
    scene_bounds = {}

    # Compute each scene dynamically so every scene has >= 0.70s gap and fits cleanly in 105.0s!
    # First measure paced duration of every chunk
    paced_by_scene = {}
    for sc in ["scene1", "scene2", "scene3", "scene4", "scene5", "scene6"]:
        items = manifest[sc]["chunks"]
        out_items = []
        for item in items:
            cid = item["id"]
            src = pathlib.Path(item["wav"])
            dst = PACED_DIR / f"{cid}.wav"
            spd = TEMPO[item["prosody"]]
            af = "anull" if spd == 1.0 else f"atempo={spd:.3f}"
            subprocess.run(
                [
                    "ffmpeg", "-y", "-hide_banner", "-loglevel", "error",
                    "-i", str(src), "-af", af,
                    "-ar", "48000", "-ac", "2", "-c:a", "pcm_s16le",
                    str(dst),
                ],
                check=True,
            )
            dur = probe_dur(dst)
            pause = PAUSE_OVERRIDE.get(cid, item["pause_after"])
            out_items.append({**item, "dur": round(dur, 3), "pause_after": pause, "wav": str(dst)})
        paced_by_scene[sc] = out_items

    # Auto-layout scenes: 0.56s WAV gap + 0.12s baked silence = ~0.68-0.70s audible scene transition breath!
    # Scene 3 gets +3.80s visual tail after "real-time" so Live Tracking (2.9s solo) + Rating Bintang 5 (2.75s) breathe cleanly!
    EXTRA_VISUAL_TAIL = {
        "scene1": 0.56,
        "scene2": 0.56,
        "scene3": 3.80,
        "scene4": 0.56,
        "scene5": 0.56,
        "scene6": 0.00,
    }
    cursor = 0.30
    for sc in ["scene1", "scene2", "scene3", "scene4", "scene5", "scene6"]:
        sc_start = round(cursor, 3)
        for item in paced_by_scene[sc]:
            st = round(cursor, 3)
            en = round(cursor + item["dur"], 3)
            timeline.append({
                "id": item["id"],
                "scene": sc,
                "prosody": item["prosody"],
                "start": st,
                "end": en,
                "dur": item["dur"],
                "wav": item["wav"],
                "text": item["sub"],
            })
            cursor = en + item["pause_after"]
        sc_end = round(timeline[-1]["end"], 3)
        scene_bounds[sc] = (sc_start, sc_end)
        cursor = sc_end + EXTRA_VISUAL_TAIL[sc]

    print("--- EXACT 105.0s CHUNK TIMELINE ---")
    for t in timeline:
        print(f"  {t['id']:4s} [{t['prosody']:5s}] {t['start']:6.2f} -> {t['end']:6.2f} ({t['dur']:4.2f}s) | {t['text']}")
    print("\n--- SCENE VO BOUNDS ---")
    scs = list(scene_bounds.keys())
    for i, sc in enumerate(scs):
        a, b = scene_bounds[sc]
        print(f"  {sc}: {a:6.2f} -> {b:6.2f} (VO span {b-a:5.2f}s)")
        if i < len(scs) - 1:
            nxt_a = scene_bounds[scs[i + 1]][0]
            print(f"    gap {sc}->{scs[i+1]}: +{nxt_a - b:.2f}s")
    last_end = timeline[-1]["end"]
    print(f"\nLast spoken word ends at {last_end:.2f}s | Calm silence tail before 105.0s: {TOTAL_DURATION - last_end:.2f}s")
    assert last_end <= TOTAL_DURATION - 0.50, f"VO exceeds 105s target: {last_end:.2f}s"
    return timeline, scene_bounds


def build_subtitles(timeline):
    FADE_IN = 0.12
    FADE_OUT = 0.10
    MIN_GAP = 0.06  # strictly >= 60ms blank clearance between consecutive pills

    cues = []
    for t in timeline:
        in_st = max(0.0, round(t["start"] - 0.05, 3))
        out_st = round(t["end"] + 0.06, 3)
        cues.append({
            "id": t["id"],
            "in_start": in_st,
            "out_start": out_st,
            "out_end": round(out_st + FADE_OUT, 3),
            "text": t["text"],
        })

    for i in range(len(cues) - 1):
        nxt = cues[i + 1]["in_start"]
        max_out_st = round(nxt - FADE_OUT - MIN_GAP, 3)
        if cues[i]["out_start"] > max_out_st:
            cues[i]["out_start"] = max(round(cues[i]["in_start"] + FADE_IN + 0.04, 3), max_out_st)
            cues[i]["out_end"] = round(cues[i]["out_start"] + FADE_OUT, 3)
        if cues[i]["out_end"] + MIN_GAP > cues[i + 1]["in_start"]:
            cues[i + 1]["in_start"] = round(cues[i]["out_end"] + MIN_GAP, 3)

    for i in range(len(cues) - 1):
        gap = cues[i + 1]["in_start"] - cues[i]["out_end"]
        assert gap >= MIN_GAP - 0.002, f"Overlap at {i}->{i+1}: gap={gap:.3f}s"

    (OUT_DIR / "subtitles_tp_v2.json").write_text(json.dumps(cues, ensure_ascii=False, indent=2), encoding="utf-8")
    srt = [f"{i}\n{fmt_srt(c['in_start'])} --> {fmt_srt(c['out_end'])}\n{c['text']}\n" for i, c in enumerate(cues, 1)]
    (OUT_DIR / "subtitles_tp_v2.srt").write_text("\n".join(srt), encoding="utf-8")
    print(f"Verified {len(cues)} strictly non-overlapping subtitle cues (min gap >= 60ms).")
    return cues


def build_audio(timeline, sfx_events):
    vo_inputs = []
    vo_filters = [f"anullsrc=r=48000:cl=stereo:d={TOTAL_DURATION:.3f}[vobase]"]
    vo_labels = ["[vobase]"]

    for i, t in enumerate(timeline):
        vo_inputs += ["-i", t["wav"]]
        ms = int(round(t["start"] * 1000))
        lbl = f"c{i}"
        vo_filters.append(f"[{i}:a]aresample=48000,aformat=channel_layouts=stereo,adelay={ms}|{ms}[{lbl}]")
        vo_labels.append(f"[{lbl}]")

    vo_filters.append(
        "".join(vo_labels)
        + f"amix=inputs={len(vo_labels)}:duration=first:normalize=0,"
        + "highpass=f=80,"
        + "equalizer=f=200:t=q:w=1.2:g=1.8,"
        + "equalizer=f=3000:t=q:w=1.4:g=1.2,"
        + "acompressor=threshold=-18dB:ratio=2.5:attack=12:release=140:makeup=2,"
        + "loudnorm=I=-14:TP=-1.5:LRA=9[vo_master]"
    )
    vo_fc = OUT_DIR / "vo_master_tp_v2.fc"
    vo_fc.write_text(";\n".join(vo_filters), encoding="utf-8")
    vo_master = OUT_DIR / "vo_master_tp_v2.wav"
    subprocess.run(
        [
            "ffmpeg", "-y", "-hide_banner", "-loglevel", "warning",
            *vo_inputs, "-/filter_complex", str(vo_fc), "-map", "[vo_master]",
            "-ar", "48000", "-ac", "2", "-t", f"{TOTAL_DURATION:.3f}", "-c:a", "pcm_s16le",
            str(vo_master),
        ],
        check=True,
    )

    mix_inputs = ["-i", str(vo_master)]
    mix_filters = [
        f"anullsrc=r=48000:cl=stereo:d={TOTAL_DURATION:.3f}[base]",
        "[0:a]aresample=48000,aformat=channel_layouts=stereo,volume=1.0[vo]",
    ]
    mix_labels = ["[base]", "[vo]"]

    for idx, (t_s, fname, gain) in enumerate(sfx_events, start=1):
        mix_inputs += ["-i", str(SFX_DIR / fname)]
        ms = int(round(t_s * 1000))
        lbl = f"s{idx}"
        mix_filters.append(
            f"[{idx}:a]aresample=48000,aformat=channel_layouts=stereo,volume={gain:.2f},adelay={ms}|{ms}[{lbl}]"
        )
        mix_labels.append(f"[{lbl}]")

    mix_filters.append(
        "".join(mix_labels)
        + f"amix=inputs={len(mix_labels)}:duration=first:normalize=0,"
        + "alimiter=limit=0.94:attack=3:release=50,"
        + "afade=t=out:st=104.5:d=0.5[aout]"
    )
    mix_fc = OUT_DIR / "audio_mix_tp_v2.fc"
    mix_fc.write_text(";\n".join(mix_filters), encoding="utf-8")
    out_wav = OUT_DIR / "mixed_audio_tp_v2.wav"
    subprocess.run(
        [
            "ffmpeg", "-y", "-hide_banner", "-loglevel", "warning",
            *mix_inputs, "-/filter_complex", str(mix_fc), "-map", "[aout]",
            "-ar", "48000", "-ac", "2", "-t", f"{TOTAL_DURATION:.3f}", "-c:a", "pcm_s16le",
            str(out_wav),
        ],
        check=True,
    )
    vo_master.unlink(missing_ok=True)
    print(f"Mixed audio -> {out_wav} ({probe_dur(out_wav):.3f}s)")


if __name__ == "__main__":
    tl, bounds = prepare_chunks()
    cues = build_subtitles(tl)
    t = {x["id"]: x for x in tl}

    # Exact dynamic visual anchor timestamps derived directly from VO bounds!
    s1_end = bounds["scene1"][1]
    s2_st, s2_end = bounds["scene2"]
    s3_st, s3_end = bounds["scene3"]
    s4_st, s4_end = bounds["scene4"]
    s5_st, s5_end = bounds["scene5"]
    s6_st, s6_end = bounds["scene6"]

    # 100% VO-synchronized AND proportionally balanced 5-Step Journey in Scene 3!
    # Step 1 (Tipe Hunian): enters on s3_0, taps Kamar Kos as s3_2 begins (~5.9s total, ~5.0s after phone enter)
    # Step 2 (Harga & Promo): Services (~3.1s) + Full Uncropped Promo (~3.2s) dead-on with s3_3 ("harga transparan... dan promo")!
    # Step 3 (Atur Jadwal): dead-on with s3_4 ("Lalu atur jadwal fleksibel") + 1.35s tap beat (~3.4s)!
    # Step 4 (Pembayaran + Berhasil): dead-on with s3_5 ("bayar praktis lewat QRIS, e-wallet, atau VA") + Chime modal (~4.6s)!
    # Step 5 (Live Tracking + Rating Bintang 5): dead-on with s3_6 ("pantau petugas real-time") + 2.75s Rating hold (~5.6s)!
    st3_1 = round(s3_st - 0.25, 2)               # Step 1: Tipe Hunian
    st3_2a = round(t["s3_2"]["start"] + 0.55, 2) # Step 2a: Scroll Services & Harga (right after Kamar Kos tapped!)
    st3_2b = round(t["s3_3"]["start"] - 0.20, 2) # Step 2b: Promo screen full uncropped (dead-on with s3_3!)
    st3_3 = round(t["s3_4"]["start"] - 0.25, 2)  # Step 3: Atur Jadwal (dead-on with s3_4!)
    st3_4 = round(t["s3_5"]["start"] - 0.25, 2)  # Step 4: Pembayaran + Modal Berhasil (dead-on with s3_5!)
    st3_5 = round(t["s3_6"]["start"] - 0.25, 2)  # Step 5: Live Tracking (dead-on with s3_6!)
    st3_rate = round(st3_5 + 2.85, 2)            # Rating Bintang 5 pops and holds ~2.75 FULL SECONDS!
    st3_morph = round(s4_st - 0.40, 2)

    anchors = {
        "s1_chat_end": 4.85,
        "s1_pc1": 5.10, "s1_pc2": 5.85, "s1_pc3": 6.60,
        "s1_gap": 10.25,                         # Pekerja Muda holds 3.65 FULL SECONDS (6.60 -> 10.25)!
        "s1_mp1": round(t["s1_4"]["start"], 2),
        "s1_mp2": round(t["s1_5"]["start"], 2),
        "s1_mp3": round(t["s1_6"]["start"], 2),
        "beam1": round(s1_end + 0.05, 2),
        "s2_st": round(s1_end + 0.05, 2),
        "s2_logo": round(s2_st + 0.05, 2),
        "s2_seg": round(t["s2_1"]["start"], 2),
        "s2_hub": round(t["s2_2"]["start"] - 0.30, 2),
        "s2_right": round(t["s2_3"]["start"] - 0.20, 2),
        "s2_morph": round(s3_st - 0.45, 2),
        "s3_st": st3_1, "st3_2a": st3_2a, "st3_2b": st3_2b,
        "st3_3": st3_3, "st3_4": st3_4, "st3_5": st3_5, "st3_rate": st3_rate, "s3_morph": st3_morph,
        "s4_st": round(s4_st - 0.35, 2),
        "s4_konv": round(t["s4_1"]["start"] + 0.15, 2),
        "s4_big": round(t["s4_2"]["start"] + 0.15, 2),
        "s4_sweet": round(t["s4_3"]["start"] + 0.10, 2),
        "s4_map": round(t["s4_4"]["start"] + 0.05, 2),
        "s5_st": round(s5_st - 0.40, 2),
        "s5_src": round(s5_st + 0.40, 2),
        "s5_p1": round(t["s5_1"]["start"] + 0.05, 2),
        "s5_p2": round(t["s5_2"]["start"] + 0.05, 2),
        "s5_p3": round(t["s5_3"]["start"] + 0.05, 2),
        "beam2": round(s5_end + 0.05, 2),
        "s6_st": round(s5_end + 0.05, 2),
        "s6_rm1": round(t["s6_0"]["start"] + 0.15, 2),
        "s6_rm2": round(t["s6_1"]["start"] + 0.10, 2),
        "s6_rm3": round(t["s6_2"]["start"] + 0.10, 2),
        "s6_close": round(t["s6_3"]["start"] - 0.35, 2),
        "s6_tag": round(t["s6_4"]["start"] - 0.05, 2),
    }
    (OUT_DIR / "anchors_tp_v2.json").write_text(json.dumps(anchors, indent=2), encoding="utf-8")
    print("\n--- VISUAL ANCHORS ---")
    for k, v in anchors.items():
        print(f"  {k:12s}: {v:6.2f}s")
    print(f"  Rating hold: {st3_morph - st3_rate:.2f}s | Closing hold: {TOTAL_DURATION - anchors['s6_close']:.2f}s")

    SFX_EVENTS = [
        # Scene 1
        (0.40, "pop.wav", 0.78),
        (1.65, "pop.wav", 0.50),
        (2.35, "pop.wav", 0.80),
        (anchors["s1_chat_end"], "whoosh.wav", 0.75),
        (anchors["s1_pc1"], "pop.wav", 0.74),
        (anchors["s1_pc2"], "pop.wav", 0.74),
        (anchors["s1_pc3"], "pop.wav", 0.74),
        (anchors["s1_gap"], "whoosh.wav", 0.75),
        (anchors["s1_mp1"], "pop.wav", 0.72),
        (anchors["s1_mp2"], "pop.wav", 0.72),
        (anchors["s1_mp3"], "pop.wav", 0.72),
        (anchors["beam1"], "whoosh.wav", 0.75),

        # Scene 2
        (anchors["s2_logo"], "chime.wav", 0.82),
        (anchors["s2_seg"], "pop.wav", 0.68),
        (anchors["s2_hub"], "pop.wav", 0.75),
        (anchors["s2_right"], "pop.wav", 0.72),
        (anchors["s2_morph"], "whoosh.wav", 0.72),

        # Scene 3 (100% VO-Synced & Balanced 5 Steps!)
        (anchors["s3_st"] + 0.30, "pop.wav", 0.70),
        (anchors["st3_2a"] - 0.70, "click.wav", 0.85),       # Tap Kamar Kos right on "tipe hunian"
        (anchors["st3_2a"], "pop.wav", 0.75),                # Scroll Services + Harga
        (anchors["st3_2b"], "whoosh.wav", 0.50),             # Slide -> Promo (dead-on with s3_3!)
        (anchors["st3_2b"] + 1.90, "click.wav", 0.85),       # Tap Pakai Promo
        (anchors["st3_3"], "whoosh.wav", 0.50),              # Step 3: Atur Jadwal (dead-on with s3_4!)
        (anchors["st3_3"] + 1.85, "click.wav", 0.86),        # Tap 10:00 in clean demo beat!
        (anchors["st3_4"], "whoosh.wav", 0.50),              # Step 4: Pembayaran (dead-on with s3_5!)
        (anchors["st3_4"] + 1.70, "click.wav", 0.86),        # Tap QRIS
        (anchors["st3_4"] + 2.75, "chime.wav", 0.80),        # Pembayaran Berhasil in clean demo beat!
        (anchors["st3_5"], "whoosh.wav", 0.50),              # Step 5: Live Tracking (dead-on with s3_6!)
        (anchors["st3_rate"], "pop.wav", 0.76),              # Rating Bintang 5 (held ~2.75s!)
        (anchors["s3_morph"], "whoosh.wav", 0.75),

        # Scene 4
        (anchors["s4_konv"], "pop.wav", 0.72),
        (anchors["s4_big"], "pop.wav", 0.72),
        (anchors["s4_sweet"], "chime.wav", 0.78),
        (anchors["s4_map"], "pop.wav", 0.76),
        (anchors["s5_st"], "whoosh.wav", 0.80),

        # Scene 5
        (anchors["s5_src"], "pop.wav", 0.74),
        (anchors["s5_p1"], "pop.wav", 0.76),
        (anchors["s5_p2"], "pop.wav", 0.76),
        (anchors["s5_p3"], "pop.wav", 0.78),
        (anchors["beam2"], "whoosh.wav", 0.75),

        # Scene 6
        (anchors["s6_rm1"], "pop.wav", 0.72),
        (anchors["s6_rm2"], "pop.wav", 0.72),
        (anchors["s6_rm3"], "pop.wav", 0.74),
        (anchors["s6_close"] - 0.15, "whoosh.wav", 0.65),
        (anchors["s6_close"] + 0.20, "chime.wav", 0.82),
    ]
    build_audio(tl, SFX_EVENTS)
