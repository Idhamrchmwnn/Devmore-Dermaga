# Keamanan

*To report a vulnerability, use "Report a vulnerability" in the Security tab. If
that button is missing, open an issue that only asks for a private channel, with
no details.*

## Melaporkan celah

Jangan menulis detail celah, token, atau alamat server di issue publik.

1. Buka tab **Security** di repositori ini lalu pilih **Report a vulnerability**.
2. Kalau tombol itu tidak ada, buka issue yang hanya meminta jalur pribadi, tanpa
   detail celahnya.

Sertakan versi atau commit yang kamu pakai, langkah untuk mengulanginya, dan
dampaknya. Dermaga dirawat satu orang di waktu luang, jadi waktu balasan tidak
bisa dijanjikan. Perbaikan hanya dibuat untuk kode terbaru di branch `main`.

## Kalau HP hilang atau token bocor

Cabut token itu di Coolify lewat **Keys & Tokens > API Tokens**. Menghapus server
dari Dermaga hanya menghapus salinan token di HP, bukan token di Coolify.

## Yang dilindungi Dermaga

- Token dienkripsi dengan kunci dari Android Keystore, terpisah dari daftar
  server, dan tidak ikut cadangan Android.
- Token hanya dikirim ke alamat server yang kamu isi.
- Deploy dan restart meminta konfirmasi, lalu biometrik atau kunci layar.
- Log tidak disimpan di HP.
- Tidak ada akun, server perantara, atau analitik.

## Batasannya

- Kunci layar hanya diminta untuk deploy dan restart. Siapa pun yang memegang HP
  dalam keadaan terbuka bisa melihat server, status, riwayat, dan log kalau
  tokennya punya izin untuk itu.
- HTTP mengirim token tanpa enkripsi. Dermaga memberi peringatan, tetapi tidak
  melarangnya, supaya server di LAN dan VPN tetap bisa dipakai.
- Layar log tidak diblokir dari tangkapan layar atau pratinjau aplikasi terakhir.
- Izin `read:sensitive` membuka lebih banyak dari log, termasuk kata sandi dan
  kunci privat. Berikan hanya kalau perlu.
- APK percobaan dari GitHub Actions ditandatangani dengan kunci debug sementara,
  jadi tanda tangannya tidak membuktikan asalnya. Unduh hanya dari repositori ini.
