"""Mux Technopreneur v2 105.0s rendered Hyperframes video + 105.0s studio-mastered audio -> pitching_bersihin_technopreneur_v2.mp4."""
import json
import os
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DEFAULT_RAW = ROOT / "build" / "video_raw_tp_v2.mp4"
RAW_VIDEO = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path(os.environ.get("RAW_VIDEO_PATH", str(DEFAULT_RAW)))
MIXED_AUDIO = ROOT / "build" / "mixed_audio_tp_v2.wav"
FINAL_OUT = ROOT / "pitching_bersihin_technopreneur_v2.mp4"


def probe_video(path: pathlib.Path):
    out = subprocess.check_output(
        [
            "ffprobe", "-v", "error", "-select_streams", "v:0",
            "-show_entries", "stream=codec_name,pix_fmt,width,height,r_frame_rate,duration",
            "-of", "json", str(path),
        ],
        text=True,
    )
    return json.loads(out)["streams"][0]


def main():
    if not RAW_VIDEO.exists():
        print(f"ERROR: Raw video not found at {RAW_VIDEO}", file=sys.stderr)
        sys.exit(1)
    if not MIXED_AUDIO.exists():
        print(f"ERROR: Mixed audio not found at {MIXED_AUDIO}", file=sys.stderr)
        sys.exit(1)

    st = probe_video(RAW_VIDEO)
    print("Raw video stream:", st)
    can_copy = (
        st.get("codec_name") == "h264"
        and st.get("pix_fmt") == "yuv420p"
        and st.get("width") == 1920
        and st.get("height") == 1080
        and st.get("r_frame_rate") == "30/1"
    )
    v_args = ["-c:v", "copy"] if can_copy else [
        "-c:v", "libx264", "-preset", "medium", "-crf", "17",
        "-pix_fmt", "yuv420p", "-r", "30", "-s", "1920x1080",
    ]
    print("Video mode:", "lossless stream-copy" if can_copy else "re-encode H.264 CRF 17")

    cmd = [
        "ffmpeg", "-y", "-hide_banner", "-loglevel", "warning", "-stats",
        "-i", str(RAW_VIDEO),
        "-i", str(MIXED_AUDIO),
        "-map", "0:v:0",
        "-map", "1:a:0",
        *v_args,
        "-c:a", "aac",
        "-b:a", "192k",
        "-ar", "48000",
        "-ac", "2",
        "-t", "105.000",
        "-movflags", "+faststart",
        str(FINAL_OUT),
    ]
    subprocess.run(cmd, cwd=str(ROOT), check=True)
    size_mb = FINAL_OUT.stat().st_size / (1024 * 1024)
    print(f"Done -> {FINAL_OUT} ({size_mb:.2f} MB)")


if __name__ == "__main__":
    main()
