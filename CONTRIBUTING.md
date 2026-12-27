# Berkontribusi ke Dermaga

*Issues and pull requests in English are welcome.*

Laporan bug, terjemahan, dan dukungan platform baru sama-sama membantu. Untuk
perubahan besar, buka issue dulu supaya arahnya disepakati sebelum kamu menulis
kode. Untuk celah keamanan, ikuti [SECURITY.md](SECURITY.md).

## Jangan sertakan rahasia

Repositori ini publik. Jangan memasukkan token, kunci, keystore, alamat server,
atau nama aplikasi asli ke kode, tes, tangkapan layar, atau issue. Pakai data
buatan, misalnya `coolify.example.com` dan `1|fake-token`.

## Menyiapkan proyek

Butuh Flutter stable 3.50.4 atau yang lebih baru, dan Android SDK untuk
menjalankan aplikasinya.

```sh
flutter pub get
flutter run
```

Jalankan pemeriksaan ini sebelum membuka pull request. GitHub juga
menjalankannya, lalu membangun APK-nya.

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

## Aturan kode

- Nama di kode memakai Bahasa Inggris. Teks antarmuka ada di `lib/l10n/*.arb`,
  selalu dalam Bahasa Indonesia dan Inggris. Berkas `app_localizations*.dart`
  dibuat otomatis dari sana, jadi jangan diedit langsung.
- State memakai Riverpod.
- Token hanya disimpan di `TokenVault`, dan tidak pernah masuk ke database, log,
  atau pesan kesalahan.
- Deploy dan restart selalu meminta konfirmasi, lalu biometrik atau kunci layar.
- Dermaga tidak punya fitur hapus di server, akun, analitik, atau server
  perantara.
- Perubahan perilaku disertai tes. Jangan menghapus atau melonggarkan tes supaya
  lulus.

## Menambah platform

Satu platform adalah satu adaptor, contoh respons, dan tes. Dokploy lalu CapRover
ada di urutan berikutnya.

1. Baca dokumentasi API resminya dan sertakan tautannya di pull request. Jangan
   menebak endpoint.
2. Buat adaptor yang mengisi kontrak `PlatformAdapter` di
   `lib/src/platform/platform_adapter.dart`. Contohnya
   `lib/src/coolify/coolify_adapter.dart`.
3. Ubah setiap kegagalan menjadi `PlatformException`. Jangan mengulang deploy
   atau restart otomatis, karena server mungkin sudah menerimanya.
4. Tambahkan nilai di `ServerPlatform`, pemilihan adaptornya di
   `lib/src/apps/app_providers.dart`, dan uji koneksinya. Layar tambah server
   saat ini hanya mengenal Coolify, jadi perlu pilihan platform.
5. Tulis tes dengan respons tiruan, seperti
   `test/coolify/coolify_adapter_test.dart`. Tes tidak boleh menghubungi server
   sungguhan.

## Mengubah database

Setelah mengubah tabel di `lib/src/storage/app_database.dart`, naikkan
`schemaVersion`, lalu jalankan:

```sh
dart run build_runner build
dart run drift_dev make-migrations
```

Commit hasilnya, termasuk `app_database.g.dart` dan isi `drift_schemas/`.

## Commit dan lisensi

Pakai format [Conventional Commits](https://www.conventionalcommits.org/),
misalnya `feat: add Dokploy adapter`. Kontribusi kamu dirilis dengan lisensi
[Apache-2.0](LICENSE).
