# Product Requirements Document (PRD) — NewsHub

## 1. Ringkasan & Prinsip Produk
**NewsHub** adalah aplikasi portal berita berbasis **Flutter** yang dapat dijalankan di **Web (Chrome)** dan **Android**, terhubung ke REST API **PHP native** dan database **MySQL (`newshub_rbac`)**.

**Prinsip Pengembangan:**
* **Simpel & Fungsional:** Fokus pada alur baca berita, interaksi pembaca, dan pengelolaan konten yang ringkas serta nyaman dilihat.
* **Konsisten Antarplatform:** Tampilan tetap rapi dan mudah digunakan baik pada layar *mobile* (Android) maupun layar lebar (Web/Chrome).
* **Mudah Dijelaskan & Dipelihara:** Setiap fitur dan komponen memiliki peran yang jelas agar mudah diintegrasikan oleh tim dan mudah dijelaskan saat pengujian.

---

## 2. Arsitektur & Lingkungan Sistem
* **Frontend:** Flutter (Web & Android) dengan konfigurasi URL API dinamis (`localhost` untuk Web, `10.0.2.2` untuk emulator Android, serta dukungan `--dart-define=API_URL`).
* **Backend:** PHP native (`index.php` dengan header CORS & *preflight* `OPTIONS`, `auth.php`, `news.php`, `interaction.php`, `admin.php`).
* **Database:** MySQL `newshub_rbac` dengan tabel `articles`, `categories`, `users`, `bookmarks`, `comments`, `reactions`, dan `sessions`.
* **Akun Uji Awal:** 1 akun *Admin* dan 2 akun *Member* (*Pembaca Demo* & *Mahasiswa Satu*), ditambah fitur registrasi akun *Member* baru dan akses tanpa akun (*Guest*).

---

## 3. Peran Pengguna (*Role*) & Hak Akses
| Fitur / Aksi | Guest (Tanpa Login) | Member (Pembaca Terdaftar) | Admin (Pengelola Konten) |
| :--- | :---: | :---: | :---: |
| Melihat Beranda & Eksplorasi berita | Ya | Ya | Ya |
| Mencari berita & filter kategori | Ya | Ya | Ya |
| Membaca detail berita & daftar komentar | Ya | Ya | Ya |
| Memberi reaksi (*Like* / *Dislike*) | Tidak (diarahkan masuk) | Ya | Ya |
| Mengirim komentar pada diskusi | Tidak (diarahkan masuk) | Ya | Ya |
| Menyimpan & melihat *Bookmark* (*Reading List*) | Tidak (diarahkan masuk) | Ya | Ya |
| Kelola berita (Tambah, Edit, Hapus) | Tidak | Tidak | Ya |
| Kelola kategori berita | Tidak | Tidak | Ya |

---

## 4. Spesifikasi Fitur Utama & Menu Peran

### 4.1. Fitur Pembaca Umum (*Guest*, *Member*, *Admin*)
* **Beranda:** Menampilkan identitas **NewsHub.**, sorotan utama (*TOP STORY*), daftar berita lainnya, kolom pencarian, dan filter kategori.
* **Eksplorasi Berita:** Halaman penelusuran artikel berdasarkan kata kunci pencarian dan *chip* kategori (*Semua*, *Gaya Hidup*, *Kesehatan*, *Olahraga*, *Pendidikan*, dll.).
* **Detail Berita:** Menampilkan gambar utama, kategori, judul, metadata penulis/tanggal, isi artikel lengkap, tombol aksi (*Like*, *Dislike*, *Simpan*), dan bagian *Diskusi*.
* **State UI Standar:** Menampilkan indikator *loading* saat memuat data, pesan *empty state* yang informatif saat data/komentar/hasil pencarian kosong, serta pesan *error* dengan opsi coba ulang saat koneksi bermasalah.

### 4.2. Fitur & Menu Akun *Guest* (Belum Login)
* Dapat membaca seluruh konten berita dan komentar yang tersedia tanpa perlu masuk akun.
* Tab **Masuk** menampilkan informasi singkat status pengunjung dan tombol akses cepat ke halaman **Masuk** maupun **Buat Akun Baru**.
* Saat menekan tombol *Like*, *Dislike*, *Simpan*, atau *Masuk untuk berkomentar* di detail berita, sistem menampilkan pemberitahuan singkat dan mengarahkan pengguna ke halaman **Masuk**.

### 4.3. Fitur & Menu Akun *Member* (Setelah Login)
* **Halaman Profil / Akun Member:** Menampilkan nama lengkap, email, label peran **Member**, dan tombol **Keluar** (*Logout*).
* **Daftar Berita Tersimpan (*Bookmark / Reading List*):** Menampilkan kumpulan artikel yang disimpan pengguna dari halaman detail berita, lengkap dengan opsi membuka detail atau menghapus dari daftar tersimpan.
* **Interaksi Aktif di Detail Berita:** Dapat menekan *Like/Dislike*, menyimpan/melepas *Bookmark*, serta menulis dan mengirim komentar baru pada bagian *Diskusi*.

### 4.4. Fitur & Menu Akun *Admin* (Setelah Login)
* **Halaman Profil / Akun Admin:** Menampilkan identitas pengguna aktif dengan label peran **Admin**, akses cepat ke pengelolaan konten, serta tombol **Keluar** (*Logout*).
* **Kelola Berita (*CRUD Artikel*):**
  * Menambah artikel baru melalui form ringkas (judul, kategori, URL/gambar, isi berita).
  * Mengedit dan menghapus artikel yang sudah terbit.
* **Kelola Kategori:** Menambah atau mengelola kategori berita agar sinkron dengan filter kategori pembaca.

### 4.5. Fitur Tambahan Ringan (Prioritas Pendukung)
* **Estimasi Waktu Baca (*Read Time*):** Menghitung perkiraan menit baca dari jumlah kata artikel di sisi Flutter tanpa menambah beban tabel database.
* **Tombol Hapus Pencarian (*Clear Search*) & Reset Filter:** Memudahkan pengguna menghapus kata kunci pencarian atau mengembalikan kategori ke *Semua*.

---

## 5. Pembagian Peran Tim
* **UI Designer, Dokumentasi, Laporan & Presentasi:** Menyusun `PRD.md` dan `DESIGN.md`, merancang tampilan di Google Stitch, menjaga keselarasan fitur dengan dokumen, serta menyusun laporan akhir dan materi presentasi/uji kode.
* **GitHub & Project Manager:** Mengatur struktur branch, *commit/pull/merge*, pemantauan progres tim, dan pencegahan konflik kode.
* **Backend Developer (PHP & MySQL):** Menjaga endpoint API, aturan CORS, autentikasi/RBAC, query `newshub_rbac`, serta stabilitas kontrak data JSON.
* **Flutter Developer (Web & Android):** Mengimplementasikan UI sesuai desain Google Stitch dan `DESIGN.md`, menghubungkan API di `api.dart`, dan menjaga struktur widget tetap modular.

---

## 6. Aturan Kolaborasi & Penambahan Fitur
1. **Rujukan Utama:** Dokumen `PRD.md` dan `DESIGN.md` menjadi acuan dasar pengembangan fitur dan antarmuka.
2. **Kepatuhan Terhadap Desain:** Apabila anggota tim menambahkan atau memodifikasi fitur ringan di luar daftar awal, implementasi tampilan **wajib mengikuti aturan gaya, warna, tipografi, dan komponen pada `DESIGN.md`** tanpa merusak halaman yang sudah berjalan.
3. **Koordinasi Hak Akses & Backend:** Perubahan yang memengaruhi peran pengguna (*Guest / Member / Admin*), endpoint baru, atau struktur tabel database wajib didiskusikan terlebih dahulu bersama tim.
4. **Sinkronisasi Dokumen:** Setelah fitur tambahan selesai dibuat dan berjalan dengan baik, tim menginformasikan fitur tersebut kepada pemegang dokumentasi agar daftar fitur di `PRD.md` serta materi laporan/presentasi diperbarui secara akurat.

---

## 7. Riwayat Penambahan Fitur (Diisi Saat Ada Update)
* *Belum ada penambahan di luar daftar awal.*