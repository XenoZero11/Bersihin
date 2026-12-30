# bersihin

Aplikasi Bersihin

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


figma desaign : https://www.figma.com/design/LvpSZaZQ6Zm0OHxeFCzJf3/BersihIn-App-Design?node-id=0-1&t=zrYDmPKrlH0jiN9e-1

BMC, hasil validasi (pertemuan 13), pitch dack proposal bisnis, video pitching : https://drive.google.com/drive/folders/1Cd3Tz5z0fIp9xPlQRUyjnnlRVMZzwgS1?usp=drive_link

link youtube vido pitching : https://youtu.be/yXSBLUjW0dc

## Video Pitching Technopreneur

Source code pembuatan video pitching mata kuliah Technopreneur BersihIn (durasi 01:45 / 105 detik, 1920x1080, 30 fps) disimpan secara terpisah di folder `pitching_video/` tanpa mengubah struktur proyek Flutter utama:

- `pitching_video/scripts/` — Skrip Python untuk generate voiceover `edge-tts` (`gen_vo_tp_v2.py`), sintesis sound effects (`gen_sfx.py`), audio mastering & generator subtitle (`build_tp_v2_audio_subs.py`), sinkronisasi aset brand/UI dari root repo (`sync_assets.py`), serta muxing video final (`finalize_video_tp_v2.py`).
- `pitching_video/video/` — Source code visual, grafik data, ilustrasi duotone SVG, subtitle overlay, dan animasi HyperFrames/GSAP (`index.html`, konfigurasi HyperFrames, font editorial, dan tekstur pendukung).

### File Video Final (`pitching_bersihin_technopreneur_v2.mp4`)

Karena hasil render final `pitching_bersihin_technopreneur_v2.mp4` berukuran **73.56 MB** (`>= 50 MB`), file video tidak di-commit langsung ke Git dan disediakan melalui halaman **GitHub Releases** repository ini. Untuk me-render ulang secara lokal dari `pitching_video/`, jalankan `sync_assets.py`, `gen_sfx.py`, `gen_vo_tp_v2.py`, `build_tp_v2_audio_subs.py`, render `video/` dengan HyperFrames, lalu jalankan `finalize_video_tp_v2.py`.

