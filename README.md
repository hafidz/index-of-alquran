# Index Al-Quran v2.0

**Cara Tercanggih Mencari Ayat Al-Quran**  
Flutter app — Android & iOS — Offline First

---

## Tech Stack

| Layer | Library |
|-------|---------|
| State Management | `flutter_riverpod` |
| Navigation | `go_router` |
| Database | `sqflite` (SQLite) |
| Fonts | `google_fonts` (Plus Jakarta Sans) |
| Loading | `shimmer` |
| Animation | `flutter_animate` |

---

## Struktur Project

```
lib/
├── main.dart
├── core/
│   ├── database/
│   │   ├── database_helper.dart   ← SQLite copy & query
│   │   ├── models.dart            ← Kategori, Topik, AyatModel
│   │   └── providers.dart        ← Riverpod providers
│   ├── router/
│   │   └── app_router.dart       ← GoRouter config
│   └── theme/
│       └── app_theme.dart        ← Light/dark theme, warna, spacing
│
├── features/
│   ├── home/         → Grid 14 kategori + stats
│   ├── kategori/     → List topik dalam kategori
│   ├── topik/        → Sub-topik + daftar ayat
│   ├── ayat/         → Detail terjemahan 1 ayat
│   └── search/       → Search topik + search teks ayat
│
├── shared/
│   └── widgets/
│       ├── ayat_card.dart
│       ├── loading_shimmer.dart
│       └── error_view.dart
│
assets/
└── db/
    └── quran_index.db   ← 2.4MB, copy dari file hasil konversi
```

---

## Setup & Run

### 1. Prasyarat
```bash
flutter --version   # minimal 3.x
```

### 2. Clone & install
```bash
# Copy quran_index.db ke assets/db/
cp quran_index.db assets/db/

flutter pub get
```

### 3. Run
```bash
flutter run                  # emulator/device terhubung
flutter run -d android       # spesifik Android
flutter run -d ios           # spesifik iOS
```

### 4. Build release
```bash
# Android APK
flutter build apk --release

# Android App Bundle (untuk Play Store)
flutter build appbundle --release

# iOS (butuh Mac + Xcode)
flutter build ios --release
```

---

## Navigasi App

```
Home (grid kategori)
  └── KategoriScreen (list topik)
        └── TopikScreen (sub-topik + ayat)
              └── AyatScreen (detail terjemahan)

SearchScreen (search topik / teks ayat)
  └── → TopikScreen atau AyatScreen
```

---

## Database

File `assets/db/quran_index.db` (2.4MB) berisi:

| Tabel | Isi |
|-------|-----|
| `kategori` | 14 kategori (IMAN, ILMU, dll.) |
| `topik` | 2.698 topik/sub-topik (hierarki 5 level) |
| `topik_ayat` | 24.659 referensi ayat |
| `ayat` | 6.233 teks terjemahan |
| `topik_fts` | Full-text search untuk topik |
| `ayat_fts` | Full-text search untuk teks ayat |

Saat pertama kali app dibuka, DB dicopy dari assets → local storage device.

---

## Color Palette

| Token | Hex | Penggunaan |
|-------|-----|-----------|
| teal900 | `#0D3B38` | AppBar background, header |
| teal700 | `#125E58` | Primary, badge |
| teal500 | `#1A8A82` | Accent, icon |
| teal100 | `#D0EDEB` | Surface tint, border |
| gold500 | `#CBA135` | Ornamen emas |
| cream   | `#F8F4ED` | Background |

---

## Next Steps

- [ ] Tambah font Arab (Amiri) untuk tampilkan teks Arab
- [ ] Fitur Bookmark ayat favorit (SharedPreferences)
- [ ] Share ayat ke WhatsApp/sosial media
- [ ] Notifikasi harian "Ayat of the Day"
- [ ] Tambah data Asmaul Husna
