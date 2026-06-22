# Final UCP - Aplikasi Skrining Risiko Anemia

Aplikasi mobile Flutter untuk skrining mandiri risiko anemia. Aplikasi ini
menggabungkan hasil analisis citra konjungtiva mata dan jawaban kuesioner gizi
untuk menghasilkan estimasi tingkat risiko anemia: rendah, sedang, atau tinggi.

Hasil aplikasi bersifat skrining awal, bukan diagnosis medis. Pengguna tetap
disarankan melakukan pemeriksaan hemoglobin di fasilitas kesehatan untuk
konfirmasi.

## Problem Statement

Anemia masih sering terlambat dikenali karena pemeriksaan hemoglobin tidak
selalu mudah diakses oleh pengguna secara cepat. Di sisi lain, tanda awal seperti
kondisi konjungtiva dan pola kebiasaan makan dapat digunakan sebagai indikator
awal untuk membantu pengguna memahami risiko mereka.

Masalah utama yang ingin diselesaikan:

- Pengguna membutuhkan alat skrining awal yang mudah dipakai dari perangkat
  mobile.
- Data citra mata sebaiknya diproses secara lokal agar privasi pengguna lebih
  terjaga.
- Hasil skrining perlu disimpan agar pengguna bisa melihat riwayat pemeriksaan.
- Pengguna dengan risiko sedang atau tinggi membutuhkan arahan tindak lanjut ke
  fasilitas kesehatan terdekat.

## Fitur Utama

- Autentikasi pengguna: login, register, restore session, dan logout.
- Skrining citra mata: klasifikasi citra konjungtiva menggunakan model lokal.
- Skrining kuesioner: prediksi risiko berdasarkan jawaban pengguna.
- Penggabungan skor: skor citra dan kuesioner digabung dengan bobot konfigurasi.
- Hasil risiko: menampilkan skor akhir, level risiko, rekomendasi, dan disclaimer.
- Simpan hasil skrining: hasil dikirim ke backend tanpa mengirim gambar mentah.
- Riwayat skrining: daftar hasil skrining yang pernah dilakukan pengguna.
- Detail riwayat: melihat detail skor mata, skor kuesioner, skor akhir, dan waktu.
- Hapus riwayat: pengguna dapat menghapus data riwayat dari daftar atau detail.
- Rekomendasi fasilitas kesehatan: pencarian faskes terdekat melalui backend.
- Profil pengguna: melihat dan memperbarui data profil.

## Tech Stack

- Flutter dan Dart
- BLoC untuk state management
- HTTP client wrapper untuk komunikasi backend
- Shared Preferences untuk penyimpanan session lokal
- Model lokal untuk inference citra dan tabular
- Backend NestJS sebagai API autentikasi, penyimpanan hasil, riwayat, profil, dan
  proxy pencarian fasilitas kesehatan

## Struktur Project

Project memakai pendekatan feature-first:

```text
lib/
  core/
    errors/
    network/
    usecases/
  features/
    anemia_screening/
    auth/
    health_facility_recommendation/
    home/
    profile/
    screening_history/
```

Setiap fitur utama dipisah menjadi layer `data`, `domain`, dan `presentation`.
Komunikasi API berada di data source/repository, sedangkan UI berinteraksi lewat
BLoC.

## Progress Mingguan

### Minggu 1

- Menyusun struktur fitur utama aplikasi menggunakan pola feature-first.
- Menghubungkan autentikasi dengan backend, termasuk login, register, logout, dan
  pengecekan session.
- Menyiapkan alur skrining anemia dari input citra, input kuesioner, penggabungan
  skor, sampai halaman hasil.
- Menambahkan konfigurasi bobot skor dan threshold risiko agar logika skrining
  tidak sepenuhnya hardcoded.
- Menyiapkan integrasi penyimpanan hasil skrining ke backend.
- Menambahkan halaman rekomendasi fasilitas kesehatan dan alur pencarian lokasi
  melalui backend.

### Minggu 2

- Memperbaiki format payload hasil skrining agar sesuai kebutuhan backend.
- Memperbaiki flow setelah hasil skrining berhasil disimpan.
- Menambahkan fitur daftar riwayat skrining, empty state, dan detail riwayat.
- Menambahkan endpoint dan usecase untuk menghapus riwayat skrining.
- Menyambungkan fitur hapus riwayat ke BLoC, halaman daftar, dan halaman detail.
- Memperbaiki masalah state saat kembali dari halaman detail riwayat agar data
  daftar tidak kosong.
- Merapikan tampilan card detail riwayat sesuai level risiko.
- Menambahkan dan memperbarui test untuk repository serta BLoC yang terdampak.
- Menjalankan validasi `flutter analyze` dan `flutter test`.

## Cara Menjalankan

Install dependency:

```bash
flutter pub get
```

Jalankan aplikasi:

```bash
flutter run
```

Jalankan analyzer:

```bash
flutter analyze
```

Jalankan test:

```bash
flutter test
```

## Catatan

- Base URL backend dikonfigurasi untuk lingkungan development.
- Pada Android emulator, backend lokal biasanya diakses melalui `10.0.2.2`.
- Gambar mentah konjungtiva tidak dikirim ke backend; yang dikirim hanya skor dan
  hasil skrining.
