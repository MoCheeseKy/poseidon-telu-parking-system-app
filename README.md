# Poseidon Mobile & Web Client (`poseidon`)

Klien aplikasi Flutter untuk sistem smart parking **Poseidon (Tel-U Park)** di Telkom University Bandung.

## Dependensi Utama

- `flutter_map` & `latlong2` — Render peta OpenStreetMap, marker status parkir, dan polyline rute jalan.
- `geolocator` — Pengambilan posisi GPS pengguna dan pemantauan lokasi langsung.
- `dio` — Klien HTTP untuk komunikasi REST API backend dan layanan routing OSRM.
- `flutter_secure_storage` & `shared_preferences` — Penyimpanan token autentikasi dan cache offline-first.
- `image_picker` & `camera` — Pengambilan foto bukti laporan dari kamera atau galeri.
- `url_launcher` — Handoff navigasi ke Google Maps dan kontak layanan bantuan.
- `flutter_svg` & `iconsax_plus` — Ilustrasi vektor dan ikon antarmuka.

## Struktur Direktori `lib/`

```text
lib/
├── core/        # Konstanta warna (#ED1E28), tema, tipografi, transisi, storage, network
├── data/        # Model data, repository API, store state management, mock fallback
├── services/    # Layanan GPS (LocationService), routing OSRM, rekomendasi, media
├── ui/          # Komponen reusable (navbar, header, sheet, skeleton) & halaman fitur
└── main.dart    # Entry point aplikasi & splash screen inisialisasi
```

## Menjalankan & Menguji

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
