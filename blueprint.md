# Blueprint: Aplikasi E-Commerce Flutter

## Ikhtisar

Ini adalah aplikasi e-commerce seluler yang dibangun dengan Flutter dan terintegrasi dengan Firebase. Aplikasi ini menyediakan antarmuka bagi pengguna untuk menjelajahi produk, menambahkannya ke keranjang, dan melakukan proses checkout. Firebase digunakan untuk otentikasi pengguna dan sebagai database backend (Firestore) untuk mengelola data produk dan pengguna.

## Desain & Fitur

*   **UI Modern & Responsif:** Desain yang bersih dan modern, beradaptasi dengan baik di berbagai ukuran layar.
*   **Tema Terpusat:** Menggunakan sistem tema untuk konsistensi visual (warna, font) di seluruh aplikasi, dengan dukungan mode terang dan gelap.
*   **Otentikasi Pengguna:** Halaman login dan pendaftaran menggunakan otentikasi Firebase.
*   **Tampilan Produk:** Menampilkan daftar produk dari database Firestore.
*   **Navigasi:** Menggunakan `StatefulShellRoute` dari `go_router` untuk navigasi berbasis tab (Beranda, Keranjang, Profil).

## Rencana Saat Ini: Memperbaiki Konfigurasi Firebase

**Masalah:** Proyek gagal dikompilasi karena file `firebase_options.dart` yang diperlukan tidak ada. Ini terjadi karena proses konfigurasi Firebase (flutterfire configure) belum dijalankan.

**Langkah-langkah Perbaikan:**

1.  **Instal Ketergantungan:** Pastikan `firebase_core` dan `firebase_cli` terinstal.
2.  **Login ke Firebase:** Lakukan autentikasi dengan akun Firebase melalui CLI.
3.  **Konfigurasi Proyek:** Jalankan perintah `flutterfire configure` untuk membuat file `firebase_options.dart` yang menghubungkan aplikasi Flutter dengan proyek Firebase yang sesuai.
4.  **Inisialisasi di main.dart:** Perbarui file `lib/main.dart` untuk menginisialisasi Firebase dengan benar menggunakan opsi yang baru dibuat.
5.  **Verifikasi & Analisis:** Jalankan `flutter analyze` untuk memastikan semua error terkait konfigurasi telah teratasi.
