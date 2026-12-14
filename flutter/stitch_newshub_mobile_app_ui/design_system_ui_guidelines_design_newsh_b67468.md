---
name: "NewsHub. Warm Editorial"
description: "Sistem desain Warm Editorial Modern untuk aplikasi portal berita NewsHub. yang ramah di mata dan konsisten di Android serta Web."
---

# Design System & UI Guidelines — NewsHub

## 1. Filosofi Desain

**NewsHub** mengusung gaya **Warm Editorial Modern** yang terinspirasi dari kenyamanan membaca media cetak digital. Desain difokuskan pada keterbacaan teks jangka panjang, kejelasan hierarki informasi, kesederhanaan navigasi, serta konsistensi tampilan di **Android** maupun **Web (Chrome)**.

**Prinsip Utama:**
- **Ramah di Mata:** Menghindari putih murni menyilaukan dan hitam pekat ekstrem dengan perpaduan latar krem kertas hangat (*warm cream*) dan teks gelap keabu-abuan (*deep ink*).
- **Konsisten & Modular:** Seluruh halaman dan fitur tambahan wajib menggunakan token warna, tipografi, jarak, dan komponen yang sama agar antarmuka tetap seragam.
- **Adaptif Web & Mobile:** Nyaman digenggam pada layar sempit Android dan tetap proporsional (tidak melebar berlebihan) pada layar lebar Web.

---

## 2. Palet Warna (*Color Tokens*)

| Token | Kode Hex | Peran & Penggunaan |
| :--- | :--- | :--- |
| `bgPrimary` | `#FAF8F5` | Latar belakang utama halaman (*Beranda*, *Eksplorasi*, *Detail Berita*, *Akun*). |
| `surfaceCard` | `#FFFFFF` | Permukaan *card* berita, *input field* pencarian/form, dan *container* baca. |
| `brandInk` | `#16222F` | *Header* utama **NewsHub.**, tombol utama (*primary button*), dan *chip* kategori aktif. |
| `textPrimary` | `#1E2630` | Judul berita, judul halaman, dan paragraf isi artikel. |
| `textSecondary` | `#666D75` | Metadata (penulis, tanggal, estimasi waktu baca), *placeholder*, dan keterangan sekunder. |
| `accentSand` | `#9E8D76` | Label sorotan (`TOP STORY`), *badge* peran (`Member` & `Admin`), dan penanda sorotan utama. |
| `accentSandSoft` | `#EBE5DA` | Latar *soft pill badge* kategori (*Pendidikan*, *Kesehatan*, *Olahraga*, *Gaya Hidup*) dengan teks `#3D3830`, serta *chip* kategori non-aktif. |
| `surfaceMuted` | `#EFECE6` | Latar netral sekunder (jalur tab, tombol sekunder, dan *placeholder* gambar). |
| `statusError` | `#B9382C` | Pesan *error* koneksi/validasi dan aksi hapus (*Admin*). |
| `statusSuccess` | `#2E6F40` | Notifikasi berhasil (login, komentar terkirim, berita tersimpan/terbit). |

*(Catatan kontras: Teks utama di atas `#FAF8F5` dan `#FFFFFF` menggunakan `#1E2630`, teks di atas `accentSandSoft` `#EBE5DA` menggunakan `#3D3830`, teks di atas `accentSand` `#9E8D76` menggunakan `#FFFFFF`, sedangkan teks di atas tombol/chip gelap `#16222F` menggunakan `#FFFFFF`.)*

```yaml
colors:
  bg-primary: "#FAF8F5"
  on-bg-primary: "#1E2630"
  surface-card: "#FFFFFF"
  on-surface-card: "#1E2630"
  brand-ink: "#16222F"
  on-brand-ink: "#FFFFFF"
  text-primary: "#1E2630"
  text-secondary: "#666D75"
  accent-sand: "#9E8D76"
  on-accent-sand: "#FFFFFF"
  accent-sand-soft: "#EBE5DA"
  on-accent-sand-soft: "#3D3830"
  surface-muted: "#EFECE6"
  on-surface-muted: "#1E2630"
  status-error: "#B9382C"
  on-status-error: "#FFFFFF"
  status-success: "#2E6F40"
  on-status-success: "#FFFFFF"
```

---

## 3. Tipografi & Skala Teks

- **Gaya Huruf:** Sans-serif bersih dan mudah dibaca untuk antarmuka serta isi berita (*Plus Jakarta Sans* untuk judul/brand dan *Inter* untuk teks bacaan/label), dengan penekanan tebal (*bold*) pada identitas **NewsHub.** dan judul utama.
- **Skala Ukuran & Hierarki:**
  - **Brand / Judul Halaman Utama:** `22px – 26px`, *Bold*, warna `brandInk` / `textPrimary`.
  - **Judul Artikel (Detail Berita):** `20px – 24px`, *Bold*, *line-height* `1.3`, warna `textPrimary`.
  - **Judul Kartu Berita:** `15px – 16px`, *SemiBold/Bold*, maksimal 2–3 baris (*ellipsis*), warna `textPrimary`.
  - **Isi Artikel (Body Text):** `15px – 16px`, *Regular*, *line-height* `1.65` agar nyaman dibaca panjang, warna `textPrimary`.
  - **Kategori / Label Sorotan:** `11px – 12px`, *Bold*, huruf kapital/tegas, menggunakan `accentSandSoft` (`#EBE5DA` / `#3D3830`) untuk *badge* kategori dan `accentSand` (`#9E8D76` / `#FFFFFF`) untuk sorotan utama.
  - **Metadata & Caption:** `12px – 13px`, *Regular*, warna `textSecondary`.

```yaml
typography:
  brand-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 22px
    fontWeight: 700
    lineHeight: 28.6px
    letterSpacing: -0.3px
  headline-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 18px
    fontWeight: 700
    lineHeight: 24px
    letterSpacing: -0.2px
  title-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: -0.1px
  body-lg:
    fontFamily: "Inter"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 26.4px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 700
    lineHeight: 16px
    letterSpacing: 0.3px
  label-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0px
```

---

## 4. Tata Letak, Spacing & Responsivitas (Web & Android)

- **Skala Jarak (*Spacing*):** Kelipatan `4px` (`8px`, `12px`, `16px`, `20px`, `24px`).
  - Margin luar layar: `16px` (Android) dan `24px` (Web).
  - Jarak antar-*card* berita: `12px – 16px`.
  - *Padding* dalam *card*: `12px – 16px`.
- **Radius Sudut (*Border Radius*):**
  - *Card* berita & *banner*: `20px – 24px` (*soft rounded card*).
  - *Sheet* konten Detail Berita: `28px` (*rounded top sheet*).
  - *Input field* & tombol utama: `12px` atau *pill* (`24px`) secara konsisten per kelompok komponen.
  - *Chip* kategori: `20px` (*pill*).
  - *Thumbnail* gambar kartu: `14px – 16px`.
- **Aturan Responsif:**
  - **Android (Layar Sempit `< 600px`):** Tata letak 1 kolom penuh dengan *bottom navigation bar* 3 tab (**Beranda**, **Eksplorasi**, **Masuk / Akun**). Area sentuh tombol/ikon minimal `44px – 48px`.
  - **Web / Chrome (Layar Lebar `>= 768px`):** Bungkus konten utama dalam *centered container* dengan batas lebar maksimum (`max-width: 840px` untuk daftar berita/eksplorasi, dan `max-width: 720px` untuk isi *Detail Berita*) agar baris bacaan tidak terlalu panjang ke samping.

```yaml
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 20px
  2xl: 24px
```

```yaml
rounded:
  sm: 12px
  DEFAULT: 14px
  md: 16px
  lg: 20px
  xl: 24px
  sheet: 28px
  pill: 20px
  full: 9999px
```

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

---

## 5. Komponen Utama (Standar Stitch & Flutter)

1. **App Header (`NewsHub.`):**
   - Menampilkan logo teks **NewsHub.** di sisi kiri dengan warna `brandInk` dan ikon/indikator ringkas di sisi kanan di atas latar `bgPrimary`.
2. **Search Bar:**
   - Latar `surfaceCard`, *border* `1px` `surfaceMuted`, ikon kaca pembesar di kiri, dan tombol hapus (`X`) di kanan saat kata kunci terisi.
3. **Category Chip Row:**
   - Deretan *chip* horizontal yang dapat digeser (*scrollable*) dengan *padding* kanan agar item terakhir tidak terpotong kaku.
   - Status aktif: latar `brandInk` (`#16222F`), teks `#FFFFFF`. Status pasif: latar `accentSandSoft` (`#EBE5DA`), teks `#3D3830`.
4. **Top Story Card & News List Card:**
   - Latar `surfaceCard` (`#FFFFFF`) bersudut membulat (`20px–24px`) dengan bayangan lembut (*soft shadow*), memuat *thumbnail* gambar dengan rasio tetap, label `TOP STORY` (`accentSand` `#9E8D76`, teks `#FFFFFF`), *soft pill badge* kategori (`accentSandSoft` `#EBE5DA`, teks `#3D3830`), judul berita (`textPrimary`), serta baris metadata (*penulis • estimasi waktu baca*).
5. **Halaman Detail Berita & Action Bar:**
   - Menampilkan gambar utama penuh di atas dengan tombol kembali mengambang, lembar konten melengkung (*rounded top sheet*), *soft pill badge* kategori, judul, metadata penulis/tanggal/waktu baca, paragraf artikel, bar aksi (**Like**, **Dislike**, **Simpan**), serta bagian **Diskusi** (daftar komentar & *input* komentar untuk pengguna masuk atau tombol *Masuk untuk berkomentar* bagi *Guest*).
6. **Halaman Akun (Guest, Member & Admin):**
   - **Guest:** Ringkasan manfaat akun dan tombol akses cepat ke **Masuk** serta **Buat Akun Baru** (menggunakan *banner* identitas `brandInk` `#16222F` yang selaras dengan palet).
   - **Member:** Kartu profil pengguna dengan *badge* peran `accentSand` (`#9E8D76`), daftar **Berita Tersimpan (*Bookmark / Reading List*)**, dan tombol **Keluar**.
   - **Admin:** Kartu profil *Admin* dengan *badge* peran `accentSand` (`#9E8D76`), akses menu ringkas **Kelola Berita (Tambah/Edit/Hapus)** dan **Kelola Kategori**, serta tombol **Keluar**.
7. **State UI Wajib (Loading, Empty, Error):**
   - **Loading:** Indikator muat yang bersih di tengah area konten atau *placeholder* kartu.
   - **Empty State:** Ikon sederhana, pesan jelas (misalnya *"Belum ada berita pada kategori ini"* atau *"Belum ada komentar"*), dan tombol aksi pendukung (*Reset Filter*).
   - **Error State:** Pesan kegagalan yang ramah pengguna beserta tombol **Coba Lagi**.

---

## 6. Panduan Tim Saat Menambah Halaman atau Fitur Baru

Agar antarmuka tetap konsisten dan kode mudah dijelaskan saat pengujian:
1. **Gunakan Token & Tema Terpusat:** Jangan menulis kode warna atau ukuran teks acak di dalam widget halaman; ambil dari tema/konstanta warna `DESIGN.md`.
2. **Gunakan Ulang Komponen yang Ada:** Jika menambah halaman baru (seperti halaman *Bookmark* atau daftar berita *Admin*), gunakan komponen kartu berita dan struktur *header* yang sudah tersedia.
3. **Jaga Kebersihan File:** Pisahkan file halaman baru dan widget bersama secara terstruktur agar tidak merusak halaman yang sudah berjalan.
4. **Pastikan Dua Platform Aman:** Setiap perubahan UI wajib dicek tampilannya di **Web (Chrome)** dan **Android** sebelum dianggap selesai.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Searchbar** → `@components/searchbar.html` — `searchbar-standard`, `searchbar-with-suggestions`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`