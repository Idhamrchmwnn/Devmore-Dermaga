# Dermaga

Panel Android untuk server PaaS yang kamu host sendiri. Dukungan pertama adalah
Coolify, lalu Dokploy dan CapRover.

**Status: tahap awal, belum bisa dipakai.** Penyimpanan server dan token sudah
ada, tetapi layar untuk menambah server belum.
Urutan pengerjaannya ada di [ROADMAP.md](ROADMAP.md).

*An Android panel for self-hosted PaaS servers, starting with Coolify. Early
stage: server and token storage exist, but there is no screen to add a server.*

## Rencana versi pertama

- Melihat daftar aplikasi dan statusnya
- Deploy dan restart, selalu dengan konfirmasi
- Riwayat deployment dan notifikasi saat gagal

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
