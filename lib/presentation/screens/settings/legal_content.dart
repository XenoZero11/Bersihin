/// Konten dokumen legal yang ditampilkan langsung di dalam aplikasi.
///
/// Sebelumnya halaman ini memuat URL `https://bersihin.id/...` lewat WebView.
/// Domain tersebut belum ada sehingga pengguna mendapat error 404. Konten
/// disimpan lokal agar layar tetap berfungsi dan bisa dipakai sebagai
/// placeholder sebelum halaman web resminya tersedia.
///
/// Saat website resmi sudah siap, ganti isi [kLegalDocuments] dengan
/// WebView yang menunjuk ke URL produksi (lihat catatan di
/// `legal_screen.dart`).
library;

/// Satu bagian dokumen legal: judul bagian dan isi paragrafnya.
class LegalSection {
  const LegalSection({required this.heading, required this.paragraphs});

  final String heading;
  final List<String> paragraphs;
}

/// Satu dokumen legal lengkap.
class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.updatedAt,
    required this.sections,
  });

  final String title;
  final String updatedAt;
  final List<LegalSection> sections;
}

/// Dokumen "Syarat & Ketentuan".
const LegalDocument kTermsDocument = LegalDocument(
  title: 'Syarat & Ketentuan',
  updatedAt: 'Terakhir diperbarui: 1 Januari 2026',
  sections: <LegalSection>[
    LegalSection(
      heading: '1. Tentang BersihIn',
      paragraphs: <String>[
        'BersihIn adalah platform yang mempertemukan pengguna yang membutuhkan '
            'layanan kebersihan rumah dengan petugas independen yang '
            'menyediakan jasa tersebut di wilayah kota Anda.',
        'Dengan membuat akun dan menggunakan aplikasi BersihIn, Anda menyatakan '
            'bahwa Anda menyetujui seluruh ketentuan yang tertulis dalam '
            'dokumen ini.',
      ],
    ),
    LegalSection(
      heading: '2. Akun pengguna',
      paragraphs: <String>[
        'Anda bertanggung jawab menjaga kerahasiaan kata sandi dan akun Anda. '
            'Segala aktivitas yang dilakukan melalui akun Anda dianggap '
            'dilakukan oleh Anda sendiri.',
        'Anda harus mengisi data profil dengan benar dan dapat diverifikasi. '
            'Informasi yang tidak valid atau menyesatkan dapat menyebabkan '
            'akun Anda dinonaktifkan.',
      ],
    ),
    LegalSection(
      heading: '3. Pemesanan dan jadwal',
      paragraphs: <String>[
        'Pemesanan jasa dimulai setelah Anda memilih jenis layanan, tempat, '
            'jadwal, dan menyelesaikan pembayaran. Jadwal yang telah '
            'dikonfirmasi tidak dapat diubah tanpa menghubungi layanan '
            'pelanggan.',
        'Biaya di aplikasi sudah mencakup biaya layanan yang tercantum. '
            'Biaya tambahan di luar cakupan pekerjaan hanya terjadi jika Anda '
            'sepakat sebelumnya dan telah dikonfirmasi.',
      ],
    ),
    LegalSection(
      heading: '4. Pembayaran',
      paragraphs: <String>[
        'Pembayaran diproses melalui payment gateway pihak ketiga yang '
            'tercatat. Data kartu dan kredensial pembayaran tidak pernah '
            'disimpan di perangkat Anda maupun di server BersihIn.',
        'Jika pembayaran berhasil tetapi pesanan tidak dapat dijadwalkan, '
            'dana Anda dikembalikan secara penuh sesuai metode pembayaran '
            'awal dalam 7 sampai 14 hari kerja.',
      ],
    ),
    LegalSection(
      heading: '5. Pembatalan dan pengembalian dana',
      paragraphs: <String>[
        'Pembatalan tanpa biaya dapat dilakukan paling lambat 12 jam sebelum '
            'jadwal pembersihan dimulai.',
        'Pembatalan dalam waktu kurang dari 12 jam dapat dikenakan biaya 50 '
            'persen dari nilai pesanan karena petugas sudah menyiapkan jadwal '
            'dan perjalanan.',
      ],
    ),
    LegalSection(
      heading: '6. Penilaian dan ulasan',
      paragraphs: <String>[
        'Setelah pembersihan selesai, Anda dapat memberikan penilaian dan '
            'ulasan. Ulasan hanya boleh berisi pengalaman nyata dan tidak '
            'memuat kata kasar atau informasi pribadi pihak lain.',
        'Penilaian yang Anda berikan dapat memengaruhi penempatan petugas di '
            'daftar layanan berikutnya.',
      ],
    ),
    LegalSection(
      heading: '7. Tanggung jawab pengguna',
      paragraphs: <String>[
        'Anda bertanggung jawab memastikan akses yang aman ke properti yang '
            'dibereskan, misalnya dengan memberi kode akses atau instruksi '
            'khusus kepada petugas.',
        'Kerusakan properti yang timbul karena kelalaian dalam komunikasi '
            'akses menjadi tanggung jawab pengguna, sesuai hukum yang '
            'berlaku.',
      ],
    ),
    LegalSection(
      heading: '8. Perubahan ketentuan',
      paragraphs: <String>[
        'BersihIn dapat memperbarui ketentuan ini sewaktu-waktu. Perubahan '
            'materiil akan diinformasikan melalui aplikasi atau email setelah '
            'Anda terdaftar.',
        'Terus penggunaan aplikasi setelah perubahan berlaku berarti Anda '
            'menerima ketentuan yang baru.',
      ],
    ),
    LegalSection(
      heading: '9. Kontak',
      paragraphs: <String>[
        'Pertanyaan mengenai dokumen ini dapat disampaikan melalui menu '
            'Bantuan dan dukungan di dalam aplikasi atau ke surel '
            'legal@bersihin.id.',
      ],
    ),
  ],
);

/// Dokumen "Kebijakan Privasi".
const LegalDocument kPrivacyDocument = LegalDocument(
  title: 'Kebijakan Privasi',
  updatedAt: 'Terakhir diperbarui: 1 Januari 2026',
  sections: <LegalSection>[
    LegalSection(
      heading: '1. Data yang kami kumpulkan',
      paragraphs: <String>[
        'Kami mengumpulkan data yang Anda berikan secara langsung: nama, '
            'alamat email, nomor telepon, alamat properti, serta riwayat '
            'pesanan dan preferensi layanan Anda.',
        'Aplikasi juga mencatat data teknis seperti versi perangkat, model '
            'perangkat, dan log error untuk keperluan perbaikan aplikasi.',
      ],
    ),
    LegalSection(
      heading: '2. Kegunaan data',
      paragraphs: <String>[
        'Data digunakan untuk memproses pesanan, menjadwalkan pembersihan, '
            'memproses pembayaran, memberikan dukungan pelanggan, dan '
            'meningkatkan kualitas layanan.',
        'Kami tidak menjual data pribadi Anda kepada pihak ketiga untuk '
            'tujuan pemasaran.',
      ],
    ),
    LegalSection(
      heading: '3. Penyimpanan dan keamanan',
      paragraphs: <String>[
        'Data disimpan pada penyedia cloud dengan kontrol akses berbasis '
            'peran. Kredensial pembayaran ditangani sepenuhnya oleh payment '
            'gateway dan tidak pernah menyentuh server kami.',
        'Kami menerapkan enkripsi saat pengiriman data dan secara berkala '
            'meninjau hak akses terhadap data pengguna.',
      ],
    ),
    LegalSection(
      heading: '4. Berbagi data',
      paragraphs: <String>[
        'Data dapat dibagikan kepada petugas yang ditugaskan untuk '
            'menyelesaikan pembersihan di alamat Anda, dengan informasi '
            'sedikit mungkin yang diperlukan untuk mengerjakan tugas.',
        'Kami juga dapat mengalihkan data kepada otoritas hukum bila '
            'diwajibkan oleh peraturan yang berlaku.',
      ],
    ),
    LegalSection(
      heading: '5. Hak pengguna',
      paragraphs: <String>[
        'Anda berhak meminta salinan data yang kami simpan, meminta '
            'perbaikan data yang tidak akurat, serta meminta penghapusan '
            'akun dan data terkait.',
        'Permintaan dapat diajukan melalui menu Bantuan dan dukungan. '
            'Penghapusan akun dapat berdampak pada riwayat transaksi yang '
            'wajib disimpan berdasarkan kewajiban hukum.',
      ],
    ),
    LegalSection(
      heading: '6. Cookie dan analitik',
      paragraphs: <String>[
        'Aplikasi ini tidak menggunakan cookie browser untuk pelacakan. Data '
            'analitik yang dikumpulkan bersifat anonim dan hanya digunakan '
            'untuk memahami fitur yang paling sering digunakan.',
      ],
    ),
    LegalSection(
      heading: '7. Perubahan kebijakan',
      paragraphs: <String>[
        'Kebijakan ini dapat diperbarui sewaktu-waktu. Kami akan memberi '
            'tahu Anda tentang perubahan materiel melalui notifikasi di '
            'dalam aplikasi.',
      ],
    ),
    LegalSection(
      heading: '8. Kontak',
      paragraphs: <String>[
        'Pertanyaan mengenai privasi dapat dikirim ke surel '
            'privacy@bersihin.id atau melalui menu Bantuan dan dukungan.',
      ],
    ),
  ],
);
