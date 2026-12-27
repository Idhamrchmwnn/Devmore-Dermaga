// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Dermaga';

  @override
  String get homeEmptyTitle => 'Belum ada server';

  @override
  String get homeEmptyBody => 'Tambahkan server untuk melihatnya di sini.';

  @override
  String get homeErrorTitle => 'Daftar server gagal dimuat';

  @override
  String get homeErrorBody =>
      'Daftar yang tersimpan di HP ini tidak bisa dibaca.';

  @override
  String get retryAction => 'Coba lagi';

  @override
  String get addServerAction => 'Tambah server';

  @override
  String get addServerTitle => 'Tambah server Coolify';

  @override
  String get serverNameLabel => 'Nama';

  @override
  String get serverNameHelp => 'Hanya tampil di aplikasi ini';

  @override
  String get serverNameMissing => 'Isi namanya';

  @override
  String get serverAddressLabel => 'Alamat server';

  @override
  String get serverAddressHelp =>
      'Contoh: https://coolify.example.com atau http://192.168.1.10:8000. Alamat LAN dan VPN bisa dipakai selama HP ini ada di jaringan itu.';

  @override
  String get serverAddressMissing => 'Isi alamat servernya';

  @override
  String get serverAddressScheme => 'Awali dengan https:// atau http://';

  @override
  String get serverAddressInvalid => 'Alamat ini tidak valid';

  @override
  String get serverAddressCredentials =>
      'Hapus nama pengguna dan sandi dari alamat';

  @override
  String get httpWarning =>
      'HTTP tidak terenkripsi. Orang lain di jaringan bisa membaca token kamu. Pakai HTTPS, atau sambungkan hanya lewat VPN atau jaringan yang kamu percaya.';

  @override
  String get serverTokenLabel => 'Token API';

  @override
  String get serverTokenHelp =>
      'Disimpan terenkripsi di HP ini dan hanya dikirim ke server ini';

  @override
  String get serverTokenMissing => 'Isi token API-nya';

  @override
  String get serverTokenInvalid => 'Token tidak berisi spasi atau baris baru';

  @override
  String get showTokenAction => 'Tampilkan token';

  @override
  String get hideTokenAction => 'Sembunyikan token';

  @override
  String get tokenGuideTitle => 'Cara mendapatkan token';

  @override
  String get tokenGuideEnableApi =>
      'Di Coolify, buka Settings > Advanced lalu ubah API access menjadi Enabled. Kalau Allowed IPs terisi, alamat yang dipakai HP ini harus termasuk di dalamnya. Lewati langkah ini di Coolify Cloud.';

  @override
  String get tokenGuideCreate =>
      'Buka Keys & Tokens > API Tokens lalu buat token baru. Nama menu bisa berbeda di tiap versi Coolify.';

  @override
  String get tokenGuidePermissions =>
      'Pilih izin read dan deploy saja. Dermaga tidak butuh write, delete, atau root. Izin read:sensitive hanya untuk log dan juga membuka rahasia lain, jadi tambahkan nanti kalau memang perlu.';

  @override
  String get tokenGuideCopy =>
      'Salin tokennya saat itu juga. Coolify hanya menampilkannya sekali.';

  @override
  String get testAndSaveAction => 'Uji dan simpan';

  @override
  String get testingConnection => 'Menguji koneksi…';

  @override
  String get saveAnywayAction => 'Tetap simpan';

  @override
  String get serverSaveFailed => 'Server gagal disimpan di HP ini. Coba lagi.';

  @override
  String connectionSucceeded(String version) {
    return 'Tersambung ke Coolify $version';
  }

  @override
  String get connectionInvalidToken =>
      'Server menolak token ini. Pastikan tokennya tersalin utuh dan belum kedaluwarsa.';

  @override
  String get connectionMissingReadPermission =>
      'Token ini tidak punya izin read. Buat token dengan izin read dan deploy.';

  @override
  String get connectionApiDisabled =>
      'Akses API di server ini mati. Aktifkan di Coolify lewat Settings > Advanced.';

  @override
  String get connectionAddressNotAllowed =>
      'Server ini tidak menerima permintaan API dari jaringan kamu saat ini. Periksa Allowed IPs di Coolify lewat Settings > Advanced.';

  @override
  String get connectionForbidden =>
      'Server menolak akses. Bisa jadi firewall atau proxy di depan Coolify memblokirnya.';

  @override
  String connectionRedirected(String address) {
    return 'Alamat ini mengalihkan ke $address. Kalau itu memang server kamu, pakai sebagai alamat server.';
  }

  @override
  String get connectionNotCoolify =>
      'Alamat ini merespons, tetapi bukan seperti server Coolify. Periksa alamat dan portnya.';

  @override
  String get connectionServerError =>
      'Server mengalami kesalahan internal. Coba lagi nanti.';

  @override
  String get connectionSecureConnectionFailed =>
      'Koneksi aman gagal dibuat. Sertifikatnya mungkin tidak valid atau dibuat sendiri, atau servernya hanya mendukung HTTP.';

  @override
  String get connectionTimedOut =>
      'Server terlalu lama merespons. Periksa alamatnya dan apakah kamu perlu VPN.';

  @override
  String get connectionUnreachable =>
      'Server tidak bisa dijangkau. Periksa alamatnya, koneksi internet kamu, dan apakah kamu perlu VPN.';

  @override
  String serverOptionsTooltip(String name) {
    return 'Opsi untuk $name';
  }

  @override
  String get removeServerAction => 'Hapus dari HP ini';

  @override
  String removeServerTitle(String name) {
    return 'Hapus $name?';
  }

  @override
  String get removeServerBody =>
      'Server ini dan tokennya akan dihapus dari HP ini. Tidak ada yang berubah di server. Tokennya tetap berlaku sampai kamu mencabutnya di Coolify.';

  @override
  String get removeServerConfirm => 'Hapus';

  @override
  String removeServerFailed(String name) {
    return '$name gagal dihapus';
  }

  @override
  String get cancelAction => 'Batal';

  @override
  String get refreshAction => 'Perbarui';

  @override
  String get appsEmptyTitle => 'Tidak ada aplikasi';

  @override
  String get appsEmptyBody =>
      'Token ini hanya melihat aplikasi di tim Coolify-nya sendiri. Database dan service tidak ditampilkan di sini.';

  @override
  String get appsErrorTitle => 'Daftar aplikasi gagal dimuat';

  @override
  String appsOutdated(String reason) {
    return 'Status di bawah mungkin sudah lama. $reason';
  }

  @override
  String get serverBusy =>
      'Server menerima terlalu banyak permintaan. Tunggu sebentar, lalu coba lagi.';

  @override
  String get tokenUnavailable =>
      'Token untuk server ini tidak bisa dibaca di HP ini. Kalau mencoba lagi tidak membantu, hapus server ini lalu tambahkan lagi.';

  @override
  String get appStateRunning => 'Berjalan';

  @override
  String get appStateStarting => 'Sedang dimulai';

  @override
  String get appStateRestarting => 'Sedang dimulai ulang';

  @override
  String get appStateDegraded => 'Berjalan sebagian';

  @override
  String get appStatePaused => 'Dijeda';

  @override
  String get appStateStopped => 'Berhenti';

  @override
  String get appStateUnknown => 'Status tidak diketahui';

  @override
  String get appHealthHealthy => 'Sehat';

  @override
  String get appHealthUnhealthy => 'Tidak sehat';

  @override
  String get appHealthStarting => 'Memeriksa kesehatan';

  @override
  String get deployAction => 'Deploy';

  @override
  String deployTitle(String app) {
    return 'Deploy $app?';
  }

  @override
  String deployBody(String server) {
    return '$server akan membangun ulang aplikasi ini dan mengganti versi yang sedang berjalan.';
  }

  @override
  String deployAuthReason(String app, String server) {
    return 'Deploy $app di $server';
  }

  @override
  String get deployQueued =>
      'Deployment masuk antrean. Statusnya bisa butuh beberapa menit untuk berubah.';

  @override
  String get restartAction => 'Mulai ulang';

  @override
  String restartTitle(String app) {
    return 'Mulai ulang $app?';
  }

  @override
  String restartBody(String server) {
    return '$server akan memulai ulang aplikasi ini tanpa men-deploy kode baru. Aplikasinya mungkin tidak bisa diakses sebentar.';
  }

  @override
  String restartAuthReason(String app, String server) {
    return 'Mulai ulang $app di $server';
  }

  @override
  String get restartQueued =>
      'Mulai ulang masuk antrean. Statusnya bisa butuh waktu sebentar untuk berubah.';

  @override
  String get authTitle => 'Pastikan ini kamu';

  @override
  String get authHint => 'Pakai sidik jari, wajah, atau kunci layar';

  @override
  String get authNotSetUp =>
      'Pasang kunci layar di HP ini dulu. Dermaga memintanya sebelum setiap deploy dan mulai ulang. Tidak ada yang dikirim ke server.';

  @override
  String get authLockedOut =>
      'Terlalu banyak percobaan. Kunci HP kamu lalu buka dengan PIN, pola, atau sandi, kemudian coba lagi. Tidak ada yang dikirim ke server.';

  @override
  String get authFailed =>
      'HP ini tidak bisa memastikan bahwa ini kamu. Tidak ada yang dikirim ke server.';

  @override
  String get actionMissingPermission =>
      'Token ini tidak punya izin deploy. Buat token dengan izin read dan deploy di Coolify, lalu hapus server ini dari Dermaga dan tambahkan lagi.';

  @override
  String get actionForbidden =>
      'Server menolak. Pemilik token ini mungkin tidak boleh men-deploy aplikasi ini, atau firewall maupun proxy di depan Coolify memblokirnya.';

  @override
  String actionRejected(String message) {
    return 'Server menolak: $message';
  }

  @override
  String actionUncertain(String reason) {
    return '$reason Permintaannya mungkin tetap sampai ke server, jadi periksa di Coolify sebelum mencoba lagi.';
  }

  @override
  String actionResultFor(String app, String message) {
    return '$app: $message';
  }

  @override
  String get appNotFound =>
      'Aplikasi ini sudah tidak ada di server, atau token ini tidak bisa melihatnya.';

  @override
  String get deploymentsTitle => 'Riwayat deployment';

  @override
  String get deploymentsEmptyTitle => 'Belum ada deployment';

  @override
  String get deploymentsEmptyBody =>
      'Deployment dan mulai ulang aplikasi ini akan muncul di sini.';

  @override
  String get deploymentsErrorTitle => 'Riwayat deployment gagal dimuat';

  @override
  String get deploymentsLoadMore => 'Muat deployment yang lebih lama';

  @override
  String get deploymentQueued => 'Dalam antrean';

  @override
  String get deploymentInProgress => 'Sedang berjalan';

  @override
  String get deploymentFinished => 'Selesai';

  @override
  String get deploymentFailed => 'Gagal';

  @override
  String get deploymentCancelled => 'Dibatalkan';

  @override
  String get deploymentSkipped => 'Dilewati';

  @override
  String get deploymentUnknown => 'Status tidak diketahui';

  @override
  String get deploymentRestart => 'Hanya mulai ulang';

  @override
  String get deploymentRollback => 'Kembali ke versi lama';

  @override
  String deploymentPreview(String id) {
    return 'Pratinjau PR #$id';
  }

  @override
  String get deploymentTimeUnknown => 'Waktu tidak diketahui';

  @override
  String get logsTitle => 'Log';

  @override
  String get logsRiskTitle => 'Baca log di Dermaga?';

  @override
  String get logsRiskBody =>
      'Log bersifat opsional dan butuh token dengan izin read:sensitive. Izin itu tidak hanya membuka log: siapa pun yang mendapatkan tokennya juga bisa membaca kata sandi, kunci privat, dan nilai environment lewat API Coolify. Log juga bisa berisi rahasia atau data pengguna aplikasi kamu. Dermaga hanya memuatnya selama layar ini terbuka dan tidak menyimpannya di HP ini.';

  @override
  String get logsPermissionGuide =>
      'Untuk mengizinkannya, buka Keys & Tokens > API Tokens di Coolify, edit tokennya, lalu tambahkan read:sensitive. Kalau versi Coolify kamu tidak bisa mengedit token, buat token baru, lalu hapus server ini dari Dermaga dan tambahkan lagi. Fitur Dermaga yang lain tetap jalan tanpa izin ini.';

  @override
  String get logsHttpWarning =>
      'Server ini memakai HTTP, jadi orang lain di jaringan bisa membaca log dan token kamu.';

  @override
  String get logsShowAction => 'Tampilkan log';

  @override
  String logsMissingPermission(String guide) {
    return 'Token ini tidak punya izin read:sensitive. $guide';
  }

  @override
  String get logsNotRunning =>
      'Aplikasi ini tidak berjalan, jadi server tidak punya log untuk ditampilkan.';

  @override
  String get logsErrorTitle => 'Log gagal dimuat';

  @override
  String get logsEmptyTitle => 'Belum ada log';

  @override
  String get logsEmptyBody =>
      'Teks yang dicetak aplikasi ini akan muncul di sini.';

  @override
  String logsLineLimit(int count) {
    return 'Maksimal $count baris terakhir, yang terbaru di bawah';
  }

  @override
  String logsOutdated(String reason) {
    return 'Log di atas mungkin sudah lama. $reason';
  }

  @override
  String get alertsTitle => 'Peringatan deployment gagal';

  @override
  String get alertsSwitch => 'Beri tahu saat deployment gagal';

  @override
  String get alertsExplanation =>
      'Dermaga memeriksa server kamu dari HP ini kira-kira setiap 15 menit selama HP online. Android bisa menunda pemeriksaan untuk menghemat baterai. Server di LAN atau VPN hanya bisa diperiksa selama HP ini ada di jaringan itu. Kegagalan sebelum fitur ini diaktifkan tidak dilaporkan.';

  @override
  String alertsHttpWarning(String servers) {
    return 'Server ini memakai HTTP: $servers. Selama peringatan aktif, HP ini rutin mengirim token-nya tanpa enkripsi lewat jaringan apa pun yang sedang tersambung, termasuk Wi-Fi umum. Pakai HTTPS atau VPN yang terenkripsi.';
  }

  @override
  String get alertsBlocked =>
      'Android memblokir notifikasi dari Dermaga, jadi tidak ada yang diperiksa. Izinkan notifikasinya supaya peringatan jalan.';

  @override
  String get alertsOpenSettings => 'Buka pengaturan notifikasi';

  @override
  String get alertsChangeFailed => 'Peringatan gagal diubah. Coba lagi.';

  @override
  String get alertsErrorTitle => 'Peringatan gagal dimuat';

  @override
  String get alertsErrorBody => 'Pengaturan di HP ini tidak bisa dibaca.';

  @override
  String get alertsNeverChecked => 'Belum pernah diperiksa lengkap';

  @override
  String alertsLastChecked(String time) {
    return 'Terakhir diperiksa lengkap: $time';
  }

  @override
  String get alertsCheckFailed =>
      'Pemeriksaan terbaru gagal. Buka server ini dari layar utama untuk melihat sebabnya.';

  @override
  String get alertChannelName => 'Deployment gagal';

  @override
  String alertDeploymentFailed(String app) {
    return '$app: deployment gagal';
  }

  @override
  String alertPreviewFailed(String app, String id) {
    return '$app: pratinjau PR #$id gagal';
  }

  @override
  String alertRestartFailed(String app) {
    return '$app: mulai ulang gagal';
  }

  @override
  String alertBody(String server) {
    return 'Di $server. Buka Dermaga untuk melihat riwayat deployment.';
  }
}
