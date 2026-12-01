# Panduan pengumpulan UTS Pemrograman Mobile 2

**Aplikasi:** VELOCE. — Motor Gallery
**Kelas:** TIF RM 24B

**Keterangan aset:** empat entri katalog menggunakan empat varian warna dari satu model Ferrari 458 Italia karya vicent091036, berlisensi CC BY 4.0. Material dan render dimodifikasi untuk VELOCE. Nama katalog, kategori, tahun, harga, serta spesifikasi merupakan data dummy, bukan data teknis Ferrari. Kredit, sumber, lisensi, dan perubahan tercantum lengkap di README; pertahankan keterangan tersebut dalam repository dan laporan.

## A. Pengujian sebelum screenshot/demo

1. `flutter pub get`, `flutter analyze`, `flutter test`. Perbaiki setiap error yang muncul pada instalasi Anda.
2. Jalankan `flutter run` pada emulator/HP Android atau `flutter run -d chrome` pada Chrome. Gunakan mode portrait sekitar 390 × 844 untuk preview web.
3. Pastikan saat awal terdapat Rosso R-01 dan empat entri varian warna di katalog.
4. Geser mobil ke kiri/kanan dan gunakan panah. Indikator sudut berubah, berputar kembali setelah 345°.
5. Cari `vanta` — hasil satu mobil. Cari teks yang tidak ada — tampil status kosong. Reset filter.
6. Pilih kategori Electric — satu mobil. Pilih mobil Eclipse E-03 — hero menjadi biru, spesifikasi berubah dan sudut kembali nol.
7. Favoritkan mobil, aktifkan filter favorit; hapus favorit, pastikan status kosong benar. Nonaktifkan filter.
8. Uji layar kecil dan scroll vertikal saat drag pada mobil. Tidak boleh terjadi overflow atau crash.
9. Pastikan hasil build menggunakan aset lokal. Setelah dependensi terunduh, runtime tidak membutuhkan jaringan untuk data atau gambar.

## B. Screenshot yang disarankan (dari Flutter nyata)

- Screenshot 1: halaman utama Rosso R-01 beserta model 3D dan spesifikasi.
- Screenshot 2: hasil pencarian atau filter kategori Electric yang memperlihatkan perubahan katalog.
- Screenshot 3: Eclipse E-03 dengan sudut 360° berbeda atau koleksi favorit.

Jika screenshot dari browser Flutter Web, sebutkan platformnya. Jika dari Android, sebutkan nama perangkat atau emulator. Jangan menggunakan screenshot HTML preview sebagai bukti hasil Flutter.

## C. Alur video demo (sekitar 60–90 detik)

- 00:00–00:12: perkenalkan identitas dan tujuan aplikasi; tunjukkan halaman utama.
- 00:12–00:28: demonstrasikan rotasi 360° dan indikator sudut.
- 00:28–00:42: tunjukkan pencarian dan filter kategori, termasuk hasil kosong bila perlu.
- 00:42–00:58: pilih mobil lain; tampilkan perubahan spesifikasi, warna, dan harga.
- 00:58–01:10: tambahkan favorit lalu aktifkan filter favorit.
- 01:10–01:25: tunjukkan struktur `lib/`, Provider/ChangeNotifier, dan aset lokal. Jelaskan aplikasi tidak memakai API/database dan hanya satu screen.

Saat menjelaskan aset, sebutkan bahwa rotasi menggunakan 24 hasil render model 3D per varian. Model dasar menggunakan aset berlisensi, sedangkan material, warna, pencahayaan, dan render telah diubah. Jangan menyebut keempat entri sebagai empat model kendaraan orisinal atau memakai data dummy sebagai spesifikasi asli Ferrari.

Unggah video hasil rekaman Anda (misalnya YouTube dengan visibilitas Unlisted atau Google Drive dengan izin lihat untuk pemilik link), lalu uji link di jendela privat/incognito.

## D. Repository

Buat repository GitHub dengan nama misalnya `veloce-mobile-gallery`. Gunakan akun Anda sendiri, pilih akses yang memungkinkan dosen membuka source. Setelah menyiapkan platform Android dan menjalankan pengujian, dari folder `veloce_flutter`:

```bash
git init
git add .
git commit -m "Implement Veloce single-screen Flutter motor gallery"
git branch -M main
git remote add origin https://github.com/USERNAME/veloce-mobile-gallery.git
git push -u origin main
```

Ganti `USERNAME` dengan nama akun Anda. Jangan memasukkan kredensial, token, `local.properties`, folder build, atau cache ke repository. Periksa bahwa `lib/`, `pubspec.yaml`, aset, `test/`, README, kredit dan lisensi aset, serta wrapper platform sudah ada di repository.

## E. PDF akhir

Gunakan template laporan yang disediakan sebagai draf. Isilah identitas mahasiswa, deskripsi, screenshot Flutter, link demo, link repository. Ganti semua placeholder. Ekspor ke PDF dan pastikan tautannya dapat dibuka. Jangan menyebut `flutter test` lulus sebelum benar-benar menjalankannya.

Draf yang disertakan sudah menjelaskan empat entri simulasi dari satu model dasar dalam pilihan warna berbeda dan memuat kredit model beserta tautan sumber serta lisensi. Pertahankan keterangan tersebut ketika melengkapi laporan. Jika memakai salinan draf dari versi lama, sesuaikan deskripsi dan kreditnya dengan versi ini.
