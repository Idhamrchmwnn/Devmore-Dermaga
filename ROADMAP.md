# Roadmap Dermaga

Satu sesi mengerjakan satu tugas, dari atas ke bawah.

## MVP (Coolify)

- [x] 1. Kerangka Flutter, analisis kode, tes, CI, LICENSE
- [x] 2. Brankas kunci dan daftar server
- [x] 3. Layar tambah server dan uji koneksi
- [x] 4. Adaptor Coolify dan tesnya
- [x] 5. Daftar aplikasi dan status
- [x] 6. Detail aplikasi, deploy, dan restart dengan konfirmasi serta biometrik
- [x] 7. Riwayat deployment
- [x] 8. Log opsional, dengan penjelasan risikonya
- [x] 9. Cek latar dan notifikasi deployment gagal
- [x] 10. README, CONTRIBUTING, SECURITY, dan build APK

## Persetujuan

Hanya Idham yang mencentang kotak ini, setelah mencoba APK di HP.

- [x] Disetujui Idham: lanjut ke aplikasi berikutnya

## Catatan sesi

- 2026-12-22: Tugas 1 selesai. Untuk tugas 3, tambahkan izin `INTERNET` ke manifest utama (templat Flutter hanya memberinya ke build debug dan profile). Untuk tugas 10, build release masih memakai kunci debug.
- 2026-12-22: Tugas 2 selesai. `ServerRepository.add` dan `remove` sudah ada tetapi belum punya layar; keduanya masuk tugas 3. Enkripsi Keystore belum teruji di HP, karena tes memakai penyimpanan tiruan.
- 2026-12-22: Tugas 3 selesai, termasuk menghapus server dari HP. Uji koneksi memakai `GET /api/v1/version`, jadi hanya membuktikan izin `read`; izin `deploy` baru ketahuan saat deploy pertama. Koneksi ke server sungguhan belum teruji. Kalau nanti `targetSdk` naik ke 37, alamat LAN butuh izin `ACCESS_LOCAL_NETWORK`.
- 2026-12-24: Tugas 4 selesai. Adaptor belum dipakai layar mana pun; tugas 5 mulai dari `listApps`. Tes memakai respons tiruan yang mengikuti OpenAPI dan kode sumber Coolify v4.x, jadi server sungguhan dan versi Coolify lama belum teruji. Deploy bisa dijawab 200 walaupun ditolak (`PlatformFailure.rejected`). Setelah `timedOut` atau `unreachable`, jangan ulangi deploy atau restart otomatis, karena server mungkin sudah menerimanya.
- 2026-12-24: Tugas 5 selesai. Ketuk server untuk melihat aplikasinya; status diperbarui saat layar dibuka, ditarik, atau saat kembali ke Dermaga, bukan terus-menerus. Baris aplikasi belum bisa diketuk; detailnya masuk tugas 6. Kalau token hilang dari Keystore, server harus dihapus lalu ditambah lagi karena belum ada layar ubah server. Server sungguhan dan tampilan di HP belum teruji. Proses `flutter test` bisa menggantung setelah ada tes widget yang gagal, jadi jalankan dengan batas waktu.
- 2026-12-26: Tugas 6 selesai. Ketuk aplikasi untuk membuka detailnya. Deploy dan restart selalu lewat dialog, lalu biometrik atau kunci layar; HP tanpa kunci layar ditolak. Kalau server tidak menjawab dengan jelas, pengguna diminta memeriksa Coolify dulu dan permintaan tidak diulang otomatis. Prompt biometrik, tema AppCompat, dan server sungguhan belum teruji di HP. Tugas 7 bisa memakai `serverConnectorProvider` dan `listDeployments`. Di tes, indikator progres yang terus berputar membuat `pumpAndSettle` menggantung.
- 2026-12-27: Tugas 7 selesai. Riwayat dibuka dari detail aplikasi, 20 deployment per halaman, dan diperbarui saat layar dibuka, ditarik, atau saat kembali ke Dermaga, bukan terus-menerus. Restart, rollback, dan pratinjau pull request diberi label. Server sungguhan dan tampilan di HP belum teruji. Tugas 9 perlu membedakan deployment pratinjau (`pullRequestId`) supaya kegagalannya tidak dikira kegagalan aplikasi utama. Di tes, panggil `pumpAndSettle` setelah `ensureVisible`, kalau tidak ketukannya bisa meleset.
- 2026-12-27: Tugas 8 selesai. Log dibuka dari detail aplikasi. Risiko izin `read:sensitive` dijelaskan dulu, dan tidak ada permintaan ke server sebelum pengguna setuju; persetujuan berlaku per server sampai Dermaga ditutup. Yang tampil maksimal 200 baris terakhir, tidak disimpan di HP, dan diperbarui saat layar dibuka, saat tombol perbarui ditekan, atau saat kembali ke Dermaga. Aplikasi Docker Compose dengan banyak container belum bisa dipilih container-nya. Layar log belum diblokir dari tangkapan layar atau pratinjau aplikasi terakhir. Server sungguhan dan tampilan di HP belum teruji.
- 2026-12-27: Tugas 9 selesai. Peringatan mati sampai diaktifkan lewat ikon lonceng di layar utama, lalu HP memeriksa semua server kira-kira tiap 15 menit lewat WorkManager. Kegagalan lama tidak dilaporkan, pratinjau PR dan mulai ulang diberi judul sendiri, dan paling banyak satu notifikasi per aplikasi atau pratinjau di tiap pemeriksaan. Yang dibaca hanya 20 deployment terbaru per aplikasi. Mengetuk notifikasi baru membuka Dermaga, belum langsung ke riwayatnya. Server HTTP tetap diperiksa, dengan peringatan bahwa token terkirim tanpa enkripsi. Skema database naik ke versi 2, dan `compileSdk` ke 37 karena diminta `flutter_local_notifications`. Notifikasi, jadwal latar, ikon di build release, dan server sungguhan belum teruji di HP.
- 2026-12-27: Tugas 10 selesai, jadi semua tugas MVP sudah dikerjakan. Setiap push ke `main` membangun APK release di GitHub Actions dan menyimpannya 30 hari; cara mengunduhnya ada di README. APK ditandatangani kunci debug yang berganti tiap build, jadi versi lama harus dihapus dulu. Sebelum terbit, perlu kunci tetap dan keputusan akhir soal Application ID `com.devmore.dermaga`, yang tidak bisa diganti setelah terbit di Play Store. APK dan server sungguhan belum teruji di HP. Laporan celah lewat GitHub butuh Private vulnerability reporting, yang saat ini mati di pengaturan repo.
- 2027-01-02: Kotak persetujuan dicentang atas permintaan langsung Idham, supaya pengerjaan lanjut ke Takar. APK dan server sungguhan tetap belum teruji di HP.
