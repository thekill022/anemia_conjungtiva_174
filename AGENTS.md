# AGENTS.md

Panduan ini ditujukan untuk AI coding agent (Claude Code, dll) yang bekerja di repo ini.
Tujuannya: konsisten dengan konvensi proyek, bukan menebak-nebak pola sendiri.

## Project Overview

Aplikasi mobile untuk skrining mandiri risiko anemia berbasis federated learning, dengan
fusi citra konjungtiva mata dari kamera HP dan data tabular kuesioner gizi. Aplikasi
menjalankan model CNN (MobileNetV2) secara **lokal di perangkat** untuk memproses citra
konjungtiva, menggabungkannya dengan skor dari model/scoring kuesioner (XGBoost atau
model regresi), lalu menghasilkan estimasi risiko anemia: rendah, sedang, atau tinggi.

Apabila hasil risiko sedang atau tinggi, aplikasi menyediakan fitur pencarian fasilitas
kesehatan terdekat (puskesmas, klinik, laboratorium, rumah sakit) berbasis OpenStreetMap
untuk mendukung tindak lanjut pemeriksaan hemoglobin. Sistem ini **bukan alat diagnosis
medis** — hasil skrining selalu disertai disclaimer bahwa pemeriksaan Hb di fasilitas
kesehatan tetap diperlukan untuk konfirmasi.

Backend (NestJS, lihat `AGENTS.md` di repo backend) menangani autentikasi JWT,
penyimpanan hasil skrining, riwayat pemeriksaan, manajemen profil, dan bertindak sebagai
proxy untuk pencarian fasilitas kesehatan via OpenStreetMap. Spesifikasi lengkap ada di
Software Requirement Specification pada file
"C:\Users\HP\Downloads\SRS_PAML_20230140174 (1).pdf".

## Tech Stack

- **Framework:** Flutter (versi lihat `pubspec.yaml`)
- **Bahasa:** Dart
- **State management:** flutter_bloc (BLoC pattern)
- **Networking:** package `http`
- **Dependency injection:** Manual via `BlocProvider` / `RepositoryProvider`
  (tidak pakai `get_it` atau service locator)
- **Auth:** JWT — token diterima dari backend NestJS, disimpan di secure storage lokal
- **ML on-device:**
  - Image classification (citra konjungtiva): MobileNetV2 — [TODO: `tflite_flutter` +
    model `.tflite`, sesuai SRS Section 4.3 yang merekomendasikan TensorFlow Lite
    sebagai runtime model lokal]
  - Tabular prediction (kuesioner gizi): XGBoost — [TODO: belum ditentukan, kandidat:
    convert model ke ONNX lalu pakai `onnxruntime`/`onnxruntime_genai`, atau convert
    ke TFLite supaya satu runtime dengan MobileNetV2. **Riset & putuskan sebelum
    implementasi, update bagian ini begitu sudah fix.**]
- **Maps & lokasi fasilitas kesehatan:** OpenStreetMap — **diakses lewat backend NestJS
  sebagai proxy, bukan query langsung dari Flutter** (lihat section "Maps & Location
  Recommendation" di bawah; ini sudah final, sejalan dengan `AGENTS.md` backend).
  Package rendering peta: [TODO: tentukan, kandidat umum `flutter_map`]
- **Testing:** `flutter_test` + `bloc_test` + `mocktail`/`mockito`

## Setup & Commands

```bash
# Install dependencies
flutter pub get

# Jalankan app (debug)
flutter run

# Jalankan di device/emulator tertentu
flutter devices
flutter run -d <device_id>

# Build APK (Android)
flutter build apk --release

# Build App Bundle (Android, untuk Play Store)
flutter build appbundle --release

# Build iOS
flutter build ios --release

# Unit & widget test
flutter test

# Test dengan coverage
flutter test --coverage

# Analyze (static analysis / lint)
flutter analyze

# Format code
dart format .

# Generate code (jika pakai freezed/json_serializable/build_runner)
dart run build_runner build --delete-conflicting-outputs
```

## Project Structure (Feature-First)

```
lib/
  core/
    constants/
    errors/
      exceptions.dart
      failures.dart
    network/
      api_client.dart        # wrapper di atas package http
      network_info.dart
    usecases/
      usecase.dart           # base abstract usecase
    utils/
    theme/
    widgets/                 # shared/reusable widgets lintas fitur

  features/
    auth/
      data/
        datasources/
          auth_remote_data_source.dart
        models/
          user_model.dart
        repositories/
          auth_repository_impl.dart
      domain/
        entities/
          user_entity.dart
        repositories/
          auth_repository.dart
        usecases/
          login.dart
          register.dart
          logout.dart
      presentation/
        bloc/
        pages/
          login_page.dart
          register_page.dart

    anemia_screening/                 # citra konjungtiva + kuesioner + ensemble
      data/
        datasources/
          mobilenet_inference_service.dart
          xgboost_inference_service.dart
          screening_remote_data_source.dart   # kirim hasil ke backend
        models/
          screening_result_model.dart
        repositories/
          screening_repository_impl.dart
      domain/
        entities/
          screening_result_entity.dart
        repositories/
          screening_repository.dart
        usecases/
          classify_image.dart
          predict_from_questionnaire.dart
          combine_screening_scores.dart       # logic ensemble
          submit_screening_result.dart
      presentation/
        bloc/
        pages/
          camera_capture_page.dart
          questionnaire_page.dart
          screening_result_page.dart
        widgets/

    screening_history/
      data/
      domain/
      presentation/
        bloc/
        pages/
          history_page.dart
          history_detail_page.dart

    profile/
      data/
      domain/
      presentation/
        bloc/
        pages/
          profile_page.dart
          edit_profile_page.dart

    health_facility_recommendation/   # rekomendasi faskes via backend proxy OSM
      data/
        datasources/
          health_facility_remote_data_source.dart  # call backend, BUKAN Overpass langsung
        models/
          health_facility_model.dart
        repositories/
          health_facility_repository_impl.dart
      domain/
        entities/
          health_facility_entity.dart
        repositories/
          health_facility_repository.dart
        usecases/
          get_nearby_health_facilities.dart
      presentation/
        bloc/
        pages/
          health_facility_map_page.dart
        widgets/
          facility_map_view.dart        # wrapper flutter_map
          facility_list_item.dart

  app.dart
  main.dart

assets/
  models/
    mobilenet_v2.tflite       # [TODO: sesuaikan nama & format final]
    xgboost_model.[ext]       # [TODO: sesuaikan setelah riset format]
```

Setiap fitur baru **wajib** mengikuti 3 layer ini (`data` / `domain` / `presentation`),
termasuk fitur yang berkaitan dengan ML inference maupun maps — perlakukan model ML
dan health-facility data source sebagai "data source" di layer `data`, bukan dipanggil
langsung dari widget/bloc.

## Coding Conventions

- **Naming file:** snake_case (`user_profile_bloc.dart`)
- **Naming class:** PascalCase (`UserProfileBloc`)
- **Naming variabel/fungsi:** camelCase
- **Setiap fitur BLoC wajib punya 3 file terpisah:** `*_bloc.dart`, `*_event.dart`,
  `*_state.dart` — jangan digabung dalam satu file kecuali bloc sangat sederhana.
- **Event** memakai past-tense/imperative jelas, contoh: `FetchUserRequested`,
  `LoginButtonPressed` — bukan generik seperti `LoadData`.
- **State** sebaiknya pakai sealed class / union pattern (`Initial`, `Loading`,
  `Loaded`, `Error`) — gunakan `freezed` jika proyek sudah pakai, atau extends
  `Equatable` minimal supaya state comparison benar.
- **Bloc tidak boleh memanggil `http`/datasource langsung** — selalu lewat
  Repository (domain layer), yang di-inject lewat constructor.
- **DI manual:** repository & datasource di-construct di level atas (`main.dart`
  atau di parent widget) lalu di-pass via `RepositoryProvider`/`BlocProvider`.
  Jangan buat instance baru repository di dalam widget/page secara langsung.
- **UI (presentation) tidak boleh ada business logic** — semua logic ada di
  bloc/usecase. Widget hanya `context.read<XBloc>().add(...)` dan
  `BlocBuilder`/`BlocListener` untuk render.
- **Model vs Entity:** `Entity` (domain) adalah representasi murni data,
  `Model` (data layer) adalah entity + serialization (`fromJson`/`toJson`).
  Jangan expose `Model` ke domain/presentation layer.

## Networking (`http` package)

- Semua call API wajib lewat `ApiClient` wrapper di `core/network/`, jangan
  panggil `http.get`/`http.post` langsung di datasource.
- Error handling: HTTP error → lempar custom `Exception` (`core/errors/exceptions.dart`)
  di data layer → ditangkap di repository → dikonversi jadi `Failure`
  (`core/errors/failures.dart`) yang dikembalikan via `Either`/result type
  ke domain layer.
- Base URL & endpoint config: `http://10.0.2.2:3000` — disimpan di variable `baseUrl`.
  > Catatan: `10.0.2.2` adalah alias localhost khusus Android emulator. Kalau test
  > di device fisik atau iOS simulator, ganti ke IP LAN mesin development
  > (iOS simulator bisa langsung pakai `localhost`/`127.0.0.1`).
- Setiap request ke endpoint terlindungi wajib menyertakan JWT pada header
  `Authorization`, sesuai SRS Communications Interface — jangan ada endpoint yang
  butuh auth tapi dipanggil tanpa token dari client.

### Timeout

Gunakan timeout berbeda sesuai berat request — jangan satu angka untuk semua.
Definisikan sebagai konstanta di `core/network/`, jangan hardcode di datasource:

```dart
class ApiConfig {
  static const String baseUrl = 'http://10.0.2.2:3000';

  static const Duration defaultTimeout = Duration(seconds: 15);   // GET/POST biasa
  static const Duration uploadTimeout = Duration(seconds: 60);    // submit hasil screening
  static const Duration facilitySearchTimeout = Duration(seconds: 8); // sesuai NFR SRS: 5-8 detik
}
```

Pakai dengan `.timeout()` di tiap call:
```dart
final response = await http
    .get(Uri.parse(url))
    .timeout(ApiConfig.defaultTimeout);
```

> Acuan performa dari SRS (Section 5.1): pengambilan riwayat ditargetkan ≤3 detik,
> pencarian fasilitas kesehatan ditargetkan 5–8 detik. Timeout di atas mengikuti angka
> ini sebagai batas atas yang wajar, bukan target performa itu sendiri.

### Retry Policy

**Boleh di-retry otomatis:**
- `TimeoutException`
- `SocketException` (tidak ada koneksi)
- HTTP 5xx (server error sementara)
- HTTP 429 (rate limited)

**TIDAK boleh di-retry:**
- HTTP 4xx selain 429 (400, 401, 403, 404, 422) — request salah, retry tidak akan
  mengubah hasil
- Request yang mengirim data baru / non-idempoten (misal submit hasil skrining)
  — retry otomatis berisiko data tersimpan dobel di `screening_results`

Konfigurasi default:
```dart
class RetryConfig {
  static const int maxRetries = 2;             // total 3 percobaan
  static const Duration initialDelay = Duration(seconds: 1);
  static const double backoffMultiplier = 2.0; // exponential backoff: 1s, 2s, 4s
}
```

- Retry otomatis di level `ApiClient` **hanya untuk GET** (termasuk pencarian faskes
  lewat backend, dan pengambilan riwayat).
- Retry untuk POST (submit hasil skrining, edit profil) **manual/opsional**, bukan
  otomatis global — sesuai FR-RESULT-005: kegagalan penyimpanan harus ditangani
  dengan pesan jelas **tanpa menghapus hasil prediksi yang sudah ditampilkan**.

## ML Model Integration

- **Model files** disimpan di `assets/models/`, didaftarkan di `pubspec.yaml`
  pada bagian `assets:`.
- **Inference logic dibungkus sebagai service** di `data/datasources/`
  (`MobilenetInferenceService`, `XgboostInferenceService`) — bukan dipanggil
  langsung dari bloc atau UI.
- **Seluruh inference citra konjungtiva wajib berjalan lokal di perangkat** —
  gambar mentah **tidak boleh dikirim ke server** dalam kondisi apa pun secara
  default (FR-PRED-003, Design Constraint Section 2.5, NFR Security 5.3). Yang
  dikirim ke backend hanya skor/hasil, bukan file gambar.
- **Load model sekali saja** (singleton/lazy-load di service), jangan reload
  model di setiap kali inference dipanggil — mahal secara performa, dan SRS
  menargetkan prediksi citra lokal selesai maksimal 5–10 detik (NFR 5.1) di
  perangkat Android kelas menengah.
- **Preprocessing & postprocessing** (resize image konjungtiva, normalisasi,
  encoding fitur tabular dari kuesioner) ditulis sebagai fungsi terpisah & wajib
  ada unit test sendiri — krusial karena konteksnya screening kesehatan, dan bug
  diam-diam di tahap ini (model jalan tapi hasil salah) tidak akan terlihat dari UI.
- **Jalankan inference berat di luar main isolate** jika menyebabkan jank UI —
  pertimbangkan `compute()` atau isolate terpisah untuk inference MobileNetV2/XGBoost.
- **Logika ensemble (FR-PRED-006):** skor citra dan skor kuesioner digabung
  menggunakan **weighted average**, dengan bobot disimpan sebagai **konfigurasi**
  (bukan hardcoded), supaya dapat disesuaikan tanpa mengubah source code aplikasi
  (Section 6 SRS). [TODO: tentukan dari mana bobot ini diambil — fetch dari backend
  saat app start, atau bundled sebagai local config — dan dokumentasikan di sini
  begitu fix.]
- **Threshold klasifikasi risiko (FR-PRED-007):** skor akhir dikelompokkan menjadi
  risiko rendah/sedang/tinggi berdasarkan threshold yang juga harus berupa
  konfigurasi, bukan angka hardcoded di kode Flutter.
- **Disclaimer wajib ditampilkan** di setiap halaman hasil prediksi (FR-PRED-008):
  hasil adalah skrining awal, bukan diagnosis medis — jangan ada copy di UI yang
  menyiratkan ini diagnosis final.

## Maps & Location Recommendation (OpenStreetMap)

Fitur ini aktif **hanya** ketika hasil prediksi = **risiko sedang atau tinggi**
(FR-MAPS, Section 3.6 SRS).

- **Akses OpenStreetMap WAJIB lewat backend NestJS sebagai proxy** — Flutter
  **tidak pernah** memanggil Overpass API atau OSM langsung. Ini keputusan final,
  sejalan dengan `AGENTS.md` backend dan activity diagram resmi SRS
  (Flutter App → Backend → OpenStreetMap API → Backend → Flutter App).
- Datasource (`health_facility_remote_data_source.dart`) memanggil endpoint
  backend (`modules/health-facility/` di sisi backend), mengirim koordinat
  device + radius, lalu menerima daftar fasilitas yang sudah diformat.
- **Map rendering:** [TODO: tentukan package, kandidat umum: `flutter_map`]
- **Lokasi pengguna:** wajib minta permission lokasi (`geolocator` atau sejenis)
  sebelum query faskes terdekat (FR-MAPS-001) — handle case permission ditolak
  dengan jelas di UI (FR-MAPS-004 / Hardware Interface Section 4.2), jangan
  crash/silent fail. Sediakan opsi pencarian manual sebagai fallback.
- **Kategori fasilitas** yang ditampilkan: clinic, hospital, doctors, pharmacy,
  healthcare laboratory (FR-MAPS-002) — filtering kategori dilakukan di backend,
  Flutter hanya menampilkan hasil yang sudah difilter.
- **Informasi yang ditampilkan per fasilitas** (FR-MAPS-003): nama fasilitas,
  jarak perkiraan, jenis fasilitas jika tersedia, dan opsi membuka rute.
- **Fallback:** kalau backend mengembalikan error (Overpass gagal/timeout di sisi
  server), tampilkan pesan jelas dan beri opsi membuka aplikasi peta eksternal
  atau mencoba lagi (FR-MAPS-004) — jangan biarkan user di state loading tanpa
  akhir.
- **Privasi lokasi:** koordinat pengguna dikirim ke backend hanya untuk keperluan
  query faskes saat itu juga; Flutter tidak perlu menyimpan riwayat koordinat
  presisi secara lokal kecuali untuk kebutuhan UI sementara (misal pin di peta
  sesi berjalan).

## Testing Requirements

- Setiap **Bloc** wajib ada test pakai `bloc_test` package — cover state
  transition untuk setiap event (initial → loading → loaded/error).
- Setiap **UseCase** wajib unit test dengan repository di-mock.
- Setiap **Repository** wajib unit test dengan datasource di-mock.
- **Preprocessing/postprocessing ML** wajib unit test dengan input/output yang
  sudah diketahui hasilnya (golden value) — krusial karena konteksnya screening
  kesehatan, kesalahan diam-diam berisiko ke pengguna.
- **Logika ensemble (weighted average skor citra + kuesioner) dan threshold
  klasifikasi risiko** wajib ada test kasus untuk tiap kombinasi level risiko
  yang mungkin muncul, termasuk kasus di sekitar batas threshold.
- Widget test untuk page dengan logic kondisional penting: loading/error state,
  serta kemunculan rekomendasi faskes yang hanya boleh tampil untuk risiko
  sedang/tinggi (jangan sampai muncul untuk risiko rendah).
- Jalankan `flutter analyze` dan `flutter test` sebelum dianggap selesai
  mengerjakan task.

## State Management Rules (BLoC)

- Satu bloc menangani satu domain/fitur — jangan buat "GodBloc" yang menangani
  banyak concern tidak terkait.
- Gunakan `BlocListener` untuk side-effect (navigasi, show snackbar/dialog),
  gunakan `BlocBuilder` murni untuk render UI berdasarkan state.
- Hindari `context.watch` berulang di banyak widget kecil — pertimbangkan
  `BlocSelector` untuk rebuild yang lebih granular kalau ada masalah performa.
- `emit` tidak boleh dipanggil setelah bloc `closed` — pastikan async gap
  (network call, inference call, query faskes) dicek tidak terjadi di luar
  lifecycle bloc.

## What NOT to Do

- Jangan panggil `http` langsung dari widget atau bloc — selalu lewat
  repository/datasource.
- Jangan taruh business logic di widget/page.
- Jangan buat instance repository/service baru di dalam widget — provide dari atas.
- Jangan reload model ML di setiap pemanggilan inference.
- Jangan commit model file besar tanpa mempertimbangkan ukuran app (cek apakah
  perlu git-lfs atau download model saat runtime).
- Jangan gabungkan `Model` (data layer, dengan serialization) dengan `Entity`
  (domain layer) jadi satu class.
- Jangan emit state baru tanpa memastikan bloc masih aktif (cek `isClosed`
  kalau ada async gap panjang, terutama untuk inference ML atau query faskes
  yang potentially lambat).
- **Jangan kirim gambar konjungtiva mentah ke backend dalam kondisi apa pun** —
  ini pelanggaran langsung terhadap requirement privasi SRS (FR-RESULT-004,
  NFR Security 5.3).
- **Jangan query Overpass API/OSM langsung dari Flutter** — selalu lewat
  endpoint backend.
- Jangan hardcode bobot ensemble atau threshold risiko di source code Flutter —
  harus berupa konfigurasi yang bisa diubah tanpa rebuild aplikasi.
- Jangan tampilkan rekomendasi faskes ke pengguna dengan hasil risiko rendah —
  fitur ini hanya untuk risiko sedang/tinggi sesuai SRS.

## Commit & PR Guidelines

- Gunakan bahasa Indonesia
- Gunakan bahasa yang sederhana dan relevan dengan perubahan yang dilakukan