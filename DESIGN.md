# DESIGN.md: SISKAMLING (AKAR Mobile)

## Brand Identity & Direction

- **Product:** SISKAMLING (Aplikasi Keamanan & Aduan Lingkungan Rakyat / AKAR)
- **Users:** Petugas Linmas (pengamanan wilayah, ronda malam, jaga tanah, bank sampah, demografi, aktivasi, presensi, SOS) dan Masyarakat (layanan Dumas / pengaduan warga).
- **Visual Language:** Layanan publik yang tenang, terpercaya, kontras tinggi di luar ruangan, dan konsisten lintas fitur.
- **Dial:** `ENERGY 1 / RHYTHM 1 / MOTION 1` (tenang, terstruktur, transisi fungsional tanpa dekorasi berlebihan).

## Color System (`lib/core/theme/app_colors.dart`)

- **Core Palette:**
  - `AppColors.primary` (`#0D8E34`): Aksi primer, tombol utama, fokus input.
  - `AppColors.primaryDark` (`#114C30`): Teks & ikon beraksen hijau di atas latar terang atau gradien AppBar (menjamin kontras WCAG AA `>= 4.5:1`), serta status aktif tombol header.
  - `AppColors.secondary` (`#1E293B`): Aksen netral gelap pendukung & notifikasi feedback.
- **Background & Surfaces:**
  - `AppColors.background` (`#F4F6F9`): Alas kanvas utama aplikasi dan alas dasar di bawah gradien AppBar.
  - `AppColors.surface` / `AppColors.white` (`#FFFFFF`): Kartu, bottom sheet, dan panel input.
  - `AppColors.topHeaderGradient`: Gradien vertikal lembut `primary` (alpha `0.4`) menuju transparan di atas `AppColors.background` untuk memisahkan zona header tanpa garis keras.
- **Typography & Semantic Tokens:**
  - `AppColors.textPrimary` (`#1A1A2E`): Judul, label utama, dan ikon standar.
  - `AppColors.textSecondary` (`#4B5563`): Teks pendukung dan label tab pasif.
  - Semantic states: `success` (`#2E7D32`), `successLight` (`#E8F5E9`), `warning` (`#F57F17`), `warningDark` (`#92400E`), `warningLight` (`#FFF8E1`), `warningBorder` (`#FDE68A`), `error` (`#C62828`), `errorDark` (`#991B1B`), `errorLight` (`#FFEBEE`), `errorBorder` (`#FCA5A5`), `info` (`#0277BD`), `infoLight` (`#E1F5FE`).

## Typography (`lib/core/theme/app_text_styles.dart`)

- **Font Family:** `Roboto`
- **Header & Navigation Hierarchy:**
  - Shell Title (`CustomAppBar`): `AppTextStyles.headlineSmall` (`18px Bold`, `AppColors.textPrimary`).
  - Shell Role Subtitle (`CustomAppBar`): `AppTextStyles.labelSmall` disesuaikan ke `11px SemiBold`, `AppColors.primaryDark`.
  - Sub-Page Title (`AppPageBar`): Terpusat (`centerTitle: true`), `AppTextStyles.headlineSmall` (`18px Bold`, `AppColors.textPrimary`, 1 baris dengan elipsis).

## AppBar & Navigation Standards (`lib/core/widgets/`)

- **Main Shell (`CustomAppBar`):** Tinggi tetap `60dp` (`toolbarHeight: 60.0`), logo brand `38x38dp` radius `10dp` (`AppLogoBadge.dumas` / `AppLogoBadge.linmas`), dan tombol notifikasi dengan badge unread count reaktif.
- **Sub-Pages (`AppPageBar`):** Tinggi `kToolbarHeight` (`56dp`) + tinggi opsional `bottom` (misal `TabBar` `48dp`), alas `AppColors.background` di bawah `AppColors.topHeaderGradient` (kecuali layar gradient penuh Auth memakai `transparentBackground: true`).
- **Header Action & Back Buttons (`AppBarCircleButton`):** Visual lingkaran `36x36dp` tanpa border (`side: BorderSide.none`), latar `AppColors.white` (`0.9` alpha, atau `AppColors.primaryDark` saat `isActive`), dan area sentuh minimum aksesibel `48x48dp`, simetris `8dp` dari tepi kiri dan kanan.
- **Fullscreen / Camera / Media Exclusions:** `SplashScreen`, `WelcomeScreen`, `DisasterEmergencyWarningPage`, `KtpCameraPage`, `FullscreenImageViewer`, dan `FullscreenVideoViewer` dikecualikan dari `AppPageBar` standar.

## Dialog & Modal Standards (`lib/core/widgets/app_dialogs.dart`)

- **Floating Dialog (`AppDialogs`):** Seluruh dialog aplikasi wajib memakai `AppDialogs` (`showSuccess`, `showFailed`, `showConfirmation`, `showAlert`, `showLoading`, `showCustom`).
- **Geometri & Gerakan:** Posisi mengambang di `Alignment.bottomCenter`, margin luar `16dp`, lebar maksimum `440dp`, tinggi maksimum `85%` viewport, sudut kartu `BorderRadius.circular(32)`, blur latar `BackdropFilter(sigma: 5)` dengan scrim gelap `45%`, serta animasi slide-up + fade (`260ms`).
- **Larangan `showDialog` Mentah:** Fitur tidak boleh memanggil `showDialog` / `AlertDialog` / `Dialog` mentah secara langsung.
- **Pemisahan Peran Modal:** `showModalBottomSheet` tetap digunakan khusus untuk detail sheet, filter, form bersarang, dan pemilih opsi (`ImageSource`, dsb.), sedangkan picker tanggal/waktu native memakai `showDatePicker`, `showTimePicker`, dan `showDateRangePicker`.

## Button & Action Color Standards (`lib/core/theme/app_theme.dart`)

- **Primary CTA & FAB:** Seluruh tombol aksi utama (`ElevatedButton`, `FilledButton`, `FloatingActionButton`) wajib memakai `AppColors.primary` (`#0D8E34`) dengan teks/ikon `AppColors.white` (termasuk `filledButtonTheme` dan `floatingActionButtonTheme` di `AppTheme.lightTheme`).
- **Aksen Hijau Kontras (`AppColors.primaryDark`):** Dikhususkan hanya untuk teks, ikon, atau indikator aktif di atas latar terang atau gradien (seperti subtitle `CustomAppBar`, tab aktif `TabBar`, atau teks pada banner/tombol putih), bukan `backgroundColor` CTA primer.
- **Destructive & Emergency Actions:** Tombol hapus/bahaya/darurat memakai `AppColors.error` (`#C62828`) solid atau latar lembut `AppColors.errorLight` (`#FFEBEE`) dengan border `AppColors.errorBorder` (`#FCA5A5`) serta teks `AppColors.error` / `AppColors.errorDark`.
- **Neutral Secondary / Cancel Buttons:** Tombol batal atau tutup netral memakai foreground `AppColors.secondary` (atau `AppColors.textPrimary`) dan border `AppColors.grey300`.

## Dynamic Theming & Dark Mode (`lib/core/theme/app_color_scheme.dart`, `ThemeBloc`)

- **Theme Modes & Persistence:** `ThemeBloc` mendukung 3 mode (`Ikuti Sistem` sebagai default, `Terang`, dan `Gelap`) yang disimpan persisten di `SharedPreferences` (`app_theme_mode`) serta dimuat sinkron pada cold start untuk mencegah flicker.
- **Extension Access:** Seluruh widget dinamis membaca warna melalui `context.appColors` (`AppColorScheme` ThemeExtension) yang otomatis mengikuti tema Light atau Dark pada pohon widget.
- **Deep Slate Forest Dark Palette:**
  - Kanvas utama `background` `#0F172A`, permukaan kartu/sheet `surface` `#1E293B`, isian input `surfaceVariant` `#162032`, permukaan terangkat `surfaceElevated` `#263548`, garis batas/divider `border` `#334155`.
  - Brand primer dinaikkan menjadi `primary` `#22C55E` dengan foreground `onPrimary` `#052E16` (rasio kontras `6.54:1`), serta `textPrimary` `#F8FAFC`, `textSecondary` `#CBD5E1`, dan `textMuted` `#94A3B8` yang menjaga kontras WCAG AA (`>= 4.5:1`) di seluruh pasangan teks, tombol, dan badge semantik.
  - Aksi solid destruktif/SOS memakai `errorSolid` `#DC2626` dengan `onErrorSolid` `#FFFFFF` (`4.83:1`).

## Layout & Form Architecture (Patokan Modul Masa Depan)

### 1. Screen Grid, Viewport & Responsive Rules
- **Baseline & Stress-Test Viewport:** Desain dirancang pada **`390×844`** dan wajib bebas overflow/clipping pada **`320×640`** dengan **`textScaleFactor: 1.3`**.
- **Grid & Gutter:** Seluruh margin dan spacing wajib kelipatan **`4px`** (`AppSpacing`: `4, 8, 12, 16, 20, 24, 32`). Gutter tepi horizontal layar standar adalah **`16dp`**.
- **Anti-Overflow Teks:** Teks dinamis di dalam `Row` wajib dibungkus `Expanded`/`Flexible` serta diberi `maxLines` dan `TextOverflow.ellipsis`. Area sentuh interaktif minimal **`48×48dp`**.

### 2. Form Layout Rules (`Flat` vs `SectionCard`)
- **Form Flat (Single-Screen, Ringkas, & Upload Dokumen):**
  - Gunakan untuk form 1 layar atau langkah upload dokumen (contoh: Pengaduan PIP, Step 2 Upload Dokumen).
  - Field diletakkan langsung di atas `AppColors.background` (`#F4F6F9`) dengan gutter `16dp` dan jarak vertikal antar field **`16dp`** — tanpa pembungkus kartu luar agar tampilan tetap ringan.
- **Form `SectionCard` (Multi-Step, Data Kompleks, & Review):**
  - Gunakan untuk form panjang berkelompok atau halaman ringkasan review (contoh: Jaga Tanah, JIP Step 1 & Step 3).
  - Bungkus tiap grup logis dalam `SectionCard` (`surface`, `r=16`, padding `16dp`, border `1px border`, jarak antar section **`16dp`**).
  - Indikator langkah multi-step (*Step Pill*): langkah selesai menampilkan **ikon ceklis saja tanpa angka**.
- **Anatomi Field & Validasi:**
  - `FormLabel` (tanda `*` merah untuk wajib) → **`6–8dp`** → Field/Dropdown (`height: 48dp`, `r=14`) → **`4–6dp`** → pesan error/helper (`error` `#C62828` atau `textSecondary`) di **bawah** kotak input (nilai input pengguna tidak boleh diganti teks error).
  - **2-Column Field Split:** Hanya untuk pasangan field sangat pendek (mis. `RT` / `RW`, `Kode Pos`) dengan gap **`12dp`**; jika konten berisiko memotong di `320w @ 1.3x`, kembalikan ke 1 kolom penuh.
  - **Input Sensitif:** Password, PIN, dan OTP wajib `obscureText: true`, `enableSuggestions: false`, `autocorrect: false`.
- **Scroll, Keyboard & Sticky Submit Bar:**
  - Seluruh halaman form wajib scrollable dengan `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag`.
  - Tombol submit utama menempel di bawah dalam **Sticky Bottom Bar** (`SafeArea` + `Elevation/StickyBar`, tombol tinggi min `48dp` via `CustomButton` anti-double-click).
  - Pengiriman data penting wajib melalui `AppDialogs.showConfirmation` (`r=32`, tombol sekunder `Periksa Lagi` + primer `Ya, Kirim`).

### 3. Four Standard Screen Archetypes
1. **Hub / Menu Grid:** `CustomAppBar` (`60dp`) atau `AppPageBar` (`56dp`) + Hero/Status Summary Card (`r=18`) + Grid `AkarMenuCard (01C)` (`2 kolom` atau `3 kolom`, gap `12dp`, `r=22`) + `BottomNav` (`SafeArea`).
2. **List + Search & Filter:** `AppPageBar` (`56dp`) + `CustomSearchField` (debounce `500ms`) + Filter Chips horizontal + `ListView.builder`/`separated` (dilarang `Column`) + `RefreshIndicator` + kelengkapan state via `lib/core/widgets/state_views.dart` (`EmptyStateView` & `ErrorStateView`). **Aturan Empty State & FAB:** terapkan 1 aksi primer per state: sembunyikan FAB setiap kali tampilan list kosong (*first-run empty*, *search/filter empty*, *loading* awal, *error* awal) agar fokus aksi berada pada tombol solid primer di tengah layar (`Buat/Tambah ...`, `Reset Pencarian`/`Reset Filter`, atau `Coba Lagi`), dan tampilkan FAB hanya saat daftar berisi data (khusus layar multi-tab, visibilitas FAB mengikuti tab aktif).
3. **Form + Sticky Footer:** `AppPageBar` (`56dp`) + opsional Stepper Pill + `SingleChildScrollView(onDrag)` berisi **Flat** atau **`SectionCard`** + **Sticky Bottom Bar** (`SafeArea`).
4. **Detail + Tab / Timeline:** `AppPageBar` (`56dp`) + opsional `TabBar` (`48dp`) + Kartu Ringkasan Status + blok Key-Value / Timeline vertikal + aksi lanjutan di Sticky Bar atau `showModalBottomSheet`.

## Menu Card, Icon & FigCraft SSOT Governance (`/Users/saddam/Documents/akar_mobile.figcraft`)

- **Struktur 8 Kategori Resmi FigCraft (SSOT):**
  - `00 · Cover` (opening page dengan version badge, legend status, & changelog).
  - **Discovery:** `01 · Research & References`, `02 · User Flow & Wireframe` (termasuk starter Lo-Fi `390×844`).
  - **Design System:** `03 · Foundations` (`AppColorScheme` Light/Dark, `AppSpacing`, `AppRadius`, 14 Text Styles `AppTextStyles/*`, 4 Effect Styles `Elevation/*`, `03B` Governance Rules, & `03C · Layout & Form Patterns`), `04 · Components` (UI Kit Master Components), dan `04b · Icons (99×3)`.
  - **UI Design (Sub-Page per Modul):** `↳ Core & Auth`, `↳ Pengajuan Linmas`, `↳ Jaga Indonesia Pintar` (setiap modul wajib memakai `Handoff/SectionHeader` dengan status `Ready for Dev` / `In Review` / `WIP` serta menaruh wire prototype langsung di sub-page modul tanpa menduplikasi layar).
  - **Prototype & Sandbox:** `05 · Prototype` (Launchpad flow & checklist QA) dan `06 · Archive / Playground` (arsip eksplorasi historis & kanvas eksperimen).
- **Menu Card Standard (`AkarMenuCard` — Gaya `01C Clean White`):**
  - Seluruh kartu menu grid (`HomeMenuGrid`, `AllServicesSheet`, hub sub-modul) wajib memakai `AkarMenuCard` (`lib/core/widgets/akar_menu_card.dart`): permukaan `colors.surface`, radius `22dp`, tanpa lingkaran glow dan tanpa dot subtitle, badge solid `34×34dp` radius `10dp` berisi ikon SVG `Bold` putih, judul maks 2 baris + subtitle 1 baris, dan watermark SVG `Bulk` miring `-12°`.
- **3-Style SVG Icon System (`AkarSvgIcon`):**
  - Ikon fitur dan UI memakai aset SVG `assets/icons/{outline,bold,bulk}/` yang diekspor dari katalog `04b · Icons (99×3)` (98 set SVG unik / 294 file dengan penamaan objek bahasa Inggris universal di `AkarIconName`, plus alias kompatibilitas sementara untuk nama fitur lama) via `AkarSvgIcon` (`lib/core/widgets/akar_svg_icon.dart`). Hanya kontrol form/indikator bawaan Flutter (`radio_button_*`, `check_box_*`, `fiber_manual_record`) yang tetap memakai `Icons.*`.
- **5 Pilar Design System Governance Rules (Patokan Modul Masa Depan):**
  1. **Token & Dual-Theme:** 100% warna terikat ke `AppColorScheme` (0 hardcoded hex di luar `lib/core/theme/`), wajib Light & Deep Slate Forest Dark, kontras WCAG AA `>= 4.5:1`.
  2. **Grid, Auto Layout & Scale:** Kelipatan grid `4px`, tap target minimal `48×48dp`, uji overflow pada `320×640` `textScale: 1.3`, font `Roboto` terikat `AppTextStyles`.
  3. **Component Governance:** Wajib `AkarMenuCard (01C)`, `AppDialogs` (`r=32`), pola form baku (`SectionCard` untuk multi-step/review, `Flat` layout untuk form single-screen), dan `AkarSvgIcon` 3-style.
  4. **Handoff & State Completeness:** Wajib `SectionHeader + Status Badge`, lengkap state `Loading`, `Empty`, & `Error + Retry`, serta penamaan layer semantik.
  5. **Copywriting Hygiene:** Hindari menyebut `"AKAR"` pada copy operasional modul (kecuali Splash, Welcome, & AppBar) dan hindari angka/istilah teknis statis (*hardcoded*).

