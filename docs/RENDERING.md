# Regenerasi aset studio 360 derajat

Aset final dibuat dari geometri Ferrari 458 Italia karya **vicent091036**, tersedia melalui contoh resmi three.js dengan lisensi CC BY 4.0. Sumber dan teks atribusi harus dipertahankan bersama model dan hasil turunannya. Nama resmi model sumber digunakan untuk atribusi; berkasnya menampilkan bentuk mobil convertible.

## Jalur render yang digunakan

1. Impor GLB tanpa kompresi Draco ke Blender.
2. Terapkan transformasi model, material cat otomotif, velg logam, rotor rem baja, ban karet, kaca berwarna, dan pencahayaan studio.
3. Render Cycles dengan 16 sampel pada 1200 × 690 piksel. Kamera orthographic mengitari mobil dengan kenaikan 15 derajat, menghasilkan 24 sudut per varian. Sudut elevasi dan skala kamera tetap.
4. Simpan pass EXR scene-linear beauty, denoising albedo, dan denoising normal.
5. Hilangkan noise render menggunakan Intel Open Image Denoise, filter RT HDR dengan kedua pass pembantu.
6. Kembalikan RGB yang telah dibersihkan ke pipeline Blender, pertahankan alpha dari render asli, lalu simpan PNG dengan transformasi AgX.

Gambar tidak dibuat dengan pergantian gambar AI antarsudut. Setiap frame adalah proyeksi dari geometri yang sama. Bayangan berasal dari Cycles shadow catcher.

## Persyaratan opsional

Aset sudah disertakan dalam aplikasi; pengguna aplikasi tidak membutuhkan perangkat lunak berikut. Persyaratan ini hanya untuk regenerasi:

- Blender 4.3.2; modul Python dan NumPy sudah tersedia dalam instalasi Blender yang digunakan.
- Intel Open Image Denoise 2.5.1 atau versi CLI yang kompatibel, dengan executable `oidnDenoise`.
- Model GLB tanpa Draco pada `assets/models/rosso.glb` atau jalur pilihan.

Jalankan skrip yang sudah disertakan dari folder proyek:

```bash
blender --background --factory-startup --python tools/render_cars.py -- \
  --variant all --model assets/models/rosso.glb \
  --oidn /jalur/ke/oidnDenoise --output build/studio-renders
```

Gunakan `--variant all` untuk keempat warna, atau `--variant rosso`, `aurum`, `vanta`, atau `verde` untuk satu warna. Keempat varian menggunakan geometri model yang sama; hanya material cat yang diganti. `--sample` menghasilkan satu frame untuk memeriksa pencahayaan. `--start 0 --stop 24` memilih rentang frame dengan batas akhir eksklusif. `--threads 8` mengatur thread CPU untuk Blender dan OIDN. Default resolusi adalah 1200 × 690, default sampel 16.

Jika executable sudah tersedia di PATH, gunakan `--oidn oidnDenoise`; alternatifnya isi variabel `OIDN_DENOISE` dengan jalur executable. Skrip tidak mengunduh perangkat lunak atau mengakses jaringan.

PNG hasil native render dapat dikonversi ke WebP sesuai skema penamaan `assets/cars/{id}/00.webp` sampai `23.webp`. Pertahankan dimensi, urutan frame, alpha, dan skala yang sama pada seluruh gambar. Jangan memangkas frame secara terpisah karena dapat menyebabkan kendaraan tampak melompat saat diputar.

`tools/render_presets.json` mencatat parameter warna, material, dan kamera dari proses yang digunakan. Komentar dan parameter warna asli harus dipertahankan bila hasil regenerasi akan dibandingkan dengan aset yang disertakan.

## Encoding WebP untuk aplikasi

```bash
python -m pip install pillow
python tools/encode_frames.py --input build/studio-renders --workers 4
python tools/verify_assets.py
```

Unduh OIDN hanya dari rilis resminya: https://github.com/RenderKit/oidn/releases . Biner OIDN tidak disertakan dalam proyek dan tidak diperlukan saat menjalankan aplikasi.

Encoder memproses empat gambar secara paralel secara default. Gunakan `--workers 1` pada komputer dengan memori terbatas; `--variants rosso` membatasi encoding pada satu warna. Kualitas WebP default adalah 94.
