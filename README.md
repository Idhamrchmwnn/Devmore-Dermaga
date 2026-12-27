# Dermaga

Panel Android untuk server PaaS yang kamu host sendiri. Dukungan pertama adalah
Coolify, lalu Dokploy dan CapRover.

**Status: versi percobaan.** Semua fitur versi pertama sudah ada, tetapi belum
diuji di HP atau dengan server sungguhan.

*An Android panel for self-hosted PaaS servers, starting with Coolify. See the
status, deployment history, and logs of your apps, deploy or restart them, and
get a notification when a deployment fails. This is a trial version: it has not
been tested on a phone or with a real server yet. The app is in Indonesian and
English. Issues and pull requests in English are welcome.*

## Fitur

- Daftar aplikasi dan statusnya, dari beberapa server
- Deploy dan restart, selalu dengan konfirmasi dan biometrik atau kunci layar
- Riwayat deployment dan notifikasi saat gagal
- Log, opsional

Dermaga tidak punya fitur untuk menghapus apa pun di server kamu. Rencana
berikutnya ada di [ROADMAP.md](ROADMAP.md).

## Mencoba APK

Butuh Android 7.0 atau yang lebih baru dan akun GitHub.

1. Buka [build terbaru di branch main](https://github.com/Idhamrchmwnn/Devmore-Dermaga/actions/workflows/ci.yml?query=branch%3Amain)
   lalu pilih yang bertanda centang hijau.
2. Di bagian **Artifacts**, unduh berkas `dermaga-<commit>.apk`. Berkas ini
   tersedia selama 30 hari dan hanya bisa diunduh setelah masuk ke GitHub.
3. Buka berkasnya di HP dan izinkan pemasangan dari sumber itu kalau diminta.

Tiap APK percobaan ditandatangani dengan kunci yang berbeda, jadi Android menolak
memasangnya di atas versi lama. Hapus Dermaga dulu, pasang APK baru, lalu isi
ulang server dan token kamu.

## Menghubungkan Coolify

1. Di Coolify, buka **Settings > Advanced** lalu ubah **API access** menjadi
   Enabled. Kalau **Allowed IPs** terisi, alamat yang dipakai HP kamu harus
   termasuk di dalamnya. Lewati langkah ini di Coolify Cloud.
2. Buka **Keys & Tokens > API Tokens** lalu buat token dengan izin `read` dan
   `deploy`.
3. Di Dermaga, tambahkan server dengan alamat dan token itu. Alamat LAN dan VPN
   juga bisa dipakai. Pakai HTTPS kalau bisa, karena HTTP mengirim token tanpa
   enkripsi.

Nama menu bisa berbeda di tiap versi Coolify.

Log butuh izin tambahan `read:sensitive`, yang juga membuka kata sandi, kunci
privat, dan nilai environment lewat API Coolify. Tambahkan hanya kalau kamu
memang perlu membaca log dari HP. Fitur lain tetap jalan tanpa izin itu.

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

## Ikut mengembangkan

Cara menyiapkan proyek dan menambah dukungan platform ada di
[CONTRIBUTING.md](CONTRIBUTING.md). Untuk celah keamanan, baca
[SECURITY.md](SECURITY.md) dan jangan menulis detailnya di issue publik.

## Lisensi

[Apache-2.0](LICENSE)
