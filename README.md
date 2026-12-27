# Dermaga

Panel Android untuk server PaaS yang kamu host sendiri. Dukungan pertama adalah
Coolify, lalu Dokploy dan CapRover.

**Status: tahap awal.** Kamu sudah bisa menambah server Coolify, melihat status
aplikasinya, riwayat deployment, dan log-nya, melakukan deploy dan restart, serta
menerima notifikasi saat deployment gagal. Aplikasi ini belum diuji dengan server
sungguhan.
Urutan pengerjaannya ada di [ROADMAP.md](ROADMAP.md).

*An Android panel for self-hosted PaaS servers, starting with Coolify. Early
stage: you can add a Coolify server, see the status, deployment history, and logs
of its apps, deploy or restart them, and get a notification when a deployment
fails. The app has not been tested with a real server.*

## Rencana versi pertama

- Melihat daftar aplikasi dan statusnya
- Deploy dan restart, selalu dengan konfirmasi dan kunci layar atau biometrik
- Riwayat deployment dan notifikasi saat gagal
- Log, opsional

## Izin token

Token cukup punya izin `read` dan `deploy`. Log butuh izin tambahan
`read:sensitive`, yang juga membuka kata sandi, kunci privat, dan nilai
environment lewat API Coolify. Tambahkan hanya kalau kamu memang perlu membaca
log dari HP. Fitur lain tetap jalan tanpa izin itu.

## Notifikasi deployment gagal

Mati sampai kamu mengaktifkannya lewat ikon lonceng di layar utama. HP kamu
sendiri yang memeriksa server, kira-kira setiap 15 menit selama online, jadi
notifikasinya tidak seketika dan Android bisa menundanya. Pemeriksaan ini hanya
memakai izin `read`. Server di LAN atau VPN hanya bisa diperiksa selama HP ada di
jaringan itu.

Untuk server HTTP, token ikut terkirim tanpa enkripsi di setiap pemeriksaan,
lewat jaringan apa pun yang sedang dipakai HP. Pakai HTTPS atau VPN.

## Data

Data disimpan di HP. Tidak ada akun, server perantara, atau analitik. Token
dienkripsi dengan kunci dari Android Keystore dan disimpan terpisah dari daftar
server. Keduanya tidak ikut cadangan Android, jadi isi ulang setelah ganti HP.

## Pengembangan

Butuh Flutter stable 3.50.4 atau yang lebih baru.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Teks antarmuka ada di `lib/l10n/*.arb`. Berkas `app_localizations*.dart` dibuat
otomatis dari sana, jadi jangan diedit langsung.

Setelah mengubah tabel di `lib/src/storage/app_database.dart`, naikkan
`schemaVersion`, lalu jalankan:

```sh
dart run build_runner build
dart run drift_dev make-migrations
```

Commit hasilnya, termasuk `app_database.g.dart` dan isi `drift_schemas/`.

## Lisensi

[Apache-2.0](LICENSE)
