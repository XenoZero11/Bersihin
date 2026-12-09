# Midtrans Webhook (backend)

Kontrak ini untuk **tim backend**. Aplikasi Flutter tidak pernah menerima
webhook dan tidak pernah menyimpan *server key*.

---

## 1. Endpoint

```
POST /api/webhook/midtrans
Content-Type: application/json
Accept: application/json
```

Daftarkan URL ini di Midtrans Dashboard →

- Sandbox: **Settings → Payment → Notification URL**
- Production: setelah *go-live*.

Midtrans memanggilnya setiap kali status transaksi berubah
(`pending` → `settlement`, `expire`, `deny`, dst.). Balasan harus `2xx`; kalau
tidak, Midtrans me-retry dengan backoff. **Wajib idempoten**: notifikasi yang
sama bisa datang lebih dari sekali.

Contoh body (HTTP notification):

```json
{
  "transaction_time": "2026-12-08 01:12:45",
  "transaction_status": "settlement",
  "transaction_id": "57d51b7c-1d5c-4e0f-9a2f-2e8a1f4b1c11",
  "status_message": "midtrans payment notification",
  "status_code": "200",
  "signature_key": "4b1aaceb7d5a154168e1650230a95f79ec66bdf4cfc0c550c3f38ab2861b06c9892f9d17c9af21965a1fe1166831a1beeb93c97080eb9377376b484472ef3184",
  "payment_type": "qris",
  "order_id": "BR-1765153965000",
  "merchant_id": "G000000000",
  "gross_amount": "150000.00",
  "fraud_status": "accept",
  "currency": "IDR"
}
```

---

## 2. Verifikasi signature (WAJIB, sebelum apa pun)

```
signature_key = SHA512(order_id + status_code + gross_amount + server_key)
```

Aturan:

- `gross_amount` dipakai **apa adanya** sebagai string (`"150000.00"`, dua
  desimal) — jangan di-parse ke `150000` sebelum hashing, hasilnya beda.
- `server_key` = Midtrans **Server Key** sandbox/production, hanya ada di
  backend (env `MIDTRANS_SERVER_KEY`).
- Bandingkan dengan **constant-time compare**.
- Gagal verifikasi → balas `401` dan jangan sentuh data apa pun.

Implementasi acuan (Node/TypeScript):

```ts
import { createHash, timingSafeEqual } from 'node:crypto';

export function verifySignature(body: MidtransNotification): boolean {
  const expected = createHash('sha512')
    .update(
      `${body.order_id}${body.status_code}${body.gross_amount}${process.env.MIDTRANS_SERVER_KEY}`,
    )
    .digest('hex');
  const received = Buffer.from(body.signature_key ?? '', 'utf8');
  const computed = Buffer.from(expected, 'utf8');
  return (
    received.length === computed.length &&
    timingSafeEqual(received, computed)
  );
}
```

Versi Dart (untuk unit test / tooling lokal):

```dart
import 'dart:convert';
import 'package:crypto/crypto.dart';

String webhookSignature({
  required String orderId,
  required String statusCode,
  required String grossAmount,
  required String serverKey,
}) =>
    sha512.convert(utf8.encode('$orderId$statusCode$grossAmount$serverKey')).toString();
```

`MidtransService.verifyWebhookSignature(...)` di aplikasi memakai rumus yang
sama persis, sehingga perilakunya bisa diuji dari sisi klien
(`test/payment_test.dart`).

---

## 3. Pemetaan status

`transaction_status` (dan `status_code`) menentukan status booking:

| `transaction_status` | `status_code` | Arti                              | Aksi backend                                                        |
| -------------------- | ------------- | --------------------------------- | ------------------------------------------------------------------- |
| `capture`            | `200`         | Kartu kredit berhasil di-otorisasi | `fraud_status == "accept"` → booking **paid**; `challenge` → review |
| `settlement`         | `200`         | Dana sudah diterima              | booking **paid**, simpan `transaction_id`, kirim receipt            |
| `pending`            | `201`         | Menunggu pembayaran              | booking tetap `pending_payment`; simpan VA/QRIS + `expiry_time`     |
| `deny`               | `202`         | Ditolak bank                     | booking `payment_failed`; izinkan retry                             |
| `cancel`             | `202`         | Dibatalkan (user/merchant)       | booking `payment_failed`; lepas slot jadwal                         |
| `expire`             | `407`         | Kedaluwarsa                      | booking `payment_failed`; **lepas slot jadwal**                     |
| `failure`            | `2xx/4xx`     | Gagal teknis                     | booking `payment_failed`; izinkan retry                             |
| `refund`             | —             | Dana dikembalikan                | booking `refunded`; catat di ledger                                 |
| `chargeback`         | —             | Chargeback bank                  | tandai `disputed`, blokir payout ke cleaner                         |

Catatan penting:

- `capture` + `fraud_status = challenge` **bukan** sukses; tunggu keputusan
  Midtrans berikutnya.
- `pending` untuk QRIS/VA bukan API error — jangan kirim notifikasi "gagal".
- Setelah `expire`, slot waktu cleaner harus dibebaskan agar bisa dipesan lagi.
- Hanya transisi `paid` yang memicu pembuatan booking aktif + assignment
  cleaner. Semua status lain hanya mengubah status pembayaran.

---

## 4. Alur yang diharapkan

```
Flutter (Snap token)  ──► Midtrans ──► user bayar
        │                   │
        │                   └──► POST /api/webhook/midtrans   (status final)
        │                                  │ verify signature
        │                                  ├─ update payment row
        │                                  └─ booking: pending_payment → paid
        │◄── GET /api/payments/midtrans/{orderId}/status ──┘ (polling aplikasi)
```

Aplikasi hanya memakai dua endpoint:

| Endpoint (backend)                                  | Dipakai oleh                     | Fungsi                                        |
| --------------------------------------------------- | -------------------------------- | --------------------------------------------- |
| `POST /api/payments/midtrans`                       | `PaymentScreen` (opsional)       | Membuat Snap token di server (disarankan)     |
| `GET  /api/payments/midtrans/{orderId}/status`      | `PaymentRepository.waitForFinalStatus` | Meneruskan status Midtrans (server key aman) |

`GET` tersebut yang dipakai saat `MidtransConfig.enableDirectApi == false`
(kondisi produksi). Aplikasi kemudian memanggil `confirmBooking()` hanya
ketika status `capture`/`settlement`.

Implementasi server-side Snap yang disarankan (Node):

```ts
const auth = Buffer.from(`${process.env.MIDTRANS_SERVER_KEY}:`).toString('base64');
const res = await fetch(`${MIDTRANS_BASE}/snap/v1/transactions`, {
  method: 'POST',
  headers: { Authorization: `Basic ${auth}`, 'Content-Type': 'application/json' },
  body: JSON.stringify({
    transaction_details: { order_id: orderId, gross_amount: total },
    item_details: items,
    customer_details: customer,
    callbacks: {
      finish: 'https://app.bersihin.id/payment/result',
      unfinish: 'https://app.bersihin.id/payment/result?outcome=pending',
      error: 'https://app.bersihin.id/payment/result?outcome=failure',
    },
  }),
});
```

Karena `/snap/v1/transactions` tidak butuh server key (cukup client key),
aplikasi prototipe memanggilnya langsung. Begitu backend siap, ganti
`MidtransConfig.enableDirectApi`/endpoint di `MidtransService.createTransaction`
ke proxy di atas tanpa mengubah UI.

---

## 5. Idempotensi & keamanan

1. Simpan `order_id` sebagai kunci unik; `UPDATE ... WHERE status <> 'paid'`
   agar notifikasi berulang tidak menggandakan booking.
2. Tolak `gross_amount` yang tidak sama dengan total booking (cegah manipulasi).
3. Jangan percaya `transaction_status` sebelum signature valid.
4. Timeout request webhook ≤ 5 detik; proses berat (email, FCM) antre di job.
5. Log `order_id`, `transaction_status`, `status_code`, `transaction_id` —
   **jangan** log `signature_key`/`server_key`.
6. Whitelist IP Midtrans bila kebijakan keamanan memungkinkan.
