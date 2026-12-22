# Dermaga

Panel Android untuk server PaaS yang kamu host sendiri. Dukungan pertama adalah
Coolify, lalu Dokploy dan CapRover.

**Status: tahap awal, belum bisa dipakai.** Saat ini baru ada kerangka aplikasi.
Urutan pengerjaannya ada di [ROADMAP.md](ROADMAP.md).

*An Android panel for self-hosted PaaS servers, starting with Coolify. Early
stage: only the app skeleton exists so far.*

## Rencana versi pertama

- Melihat daftar aplikasi dan statusnya
- Deploy dan restart, selalu dengan konfirmasi
- Riwayat deployment dan notifikasi saat gagal

Data disimpan di HP. Tidak ada akun, server perantara, atau analitik.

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

## Lisensi

[Apache-2.0](LICENSE)
