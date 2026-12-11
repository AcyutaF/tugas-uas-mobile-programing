# FaaStore UAS - Tahap 5B

Pengembangan source code UTS FaaStore dengan Flutter dan Dart. Pada tahap ini sumber data katalog dialihkan dari LioGames (domain tidak dapat diakses pada pemeriksaan pengguna) ke API PlayPay. Tema hitam-emas serta dua halaman UTS dipertahankan dan dua halaman (simulasi pemesanan dan riwayat) ditambahkan. Proyek akademik, tanpa transaksi atau pembayaran sungguhan.

## Fitur tahap ini
- Katalog top-up dari API, gambar dengan placeholder, pencarian seluruh katalog yang diterima, tarik untuk menyegarkan.
- FutureBuilder untuk kondisi loading, success, empty dan error.
- Detail game: daftar nominal, harga USD dan informasi persyaratan input yang dimuat saat detail dibuka.
- Pemilihan nominal dan navigasi ke halaman simulasi pemesanan (tombol aktif setelah nominal dipilih).
- Form dinamis berdasarkan `info.fields`, validasi wajib isi (termasuk spasi kosong), dialog konfirmasi dan pemberitahuan SnackBar setelah simulasi selesai.
- Data input hanya digunakan pada perangkat untuk simulasi; tidak dikirim ke API. Ringkasan simulasi disimpan lokal dengan shared_preferences (nama produk, nominal, harga, dan waktu). User ID dan Server ID tidak disimpan. Riwayat dapat dibuka melalui ikon jam di katalog; status selalu Simulasi selesai.

## Sumber data
- `GET https://playpay.uz/api/v1/games`
- `GET https://playpay.uz/api/v1/games/{code}/catalogue`
- `POST https://playpay.uz/api/v1/games/fields`, body JSON `{"game":"mlbb_id"}` (hanya membaca persyaratan).
- Dokumentasi: https://playpay.uz/app/api

API publik tidak memerlukan API key untuk tiga endpoint tersebut. Harga USD berdasarkan dokumentasi. Katalog game diterima sekaligus; aplikasi hanya mengambil entri `kind=topup` dan menghapus duplikasi kode karena endpoint detail memakai kode. Harga dan persyaratan diambil ketika halaman detail dibuka, bukan untuk seluruh game. Informasi base pada detail berasal dari respons detail. Tidak ada klasifikasi H2H dari API baru. Voucher dari endpoint terpisah belum diintegrasikan pada tahap ini. Tidak ada akses endpoint pembelian atau pengiriman ID pengguna ke server.

## Struktur
- `lib/main.dart`: entry point
- `lib/models/product.dart`: model game, nominal dan persyaratan
- `lib/services/product_service.dart`: HTTP dan penanganan respons
- `lib/pages/home_page.dart`: katalog
- `lib/pages/product_detail_page.dart`: detail, pilihan nominal dan navigasi
- `lib/pages/order_page.dart`: form dinamis, validasi, dialog konfirmasi
- `lib/models/order.dart`: model ringkasan simulasi
- `lib/services/order_service.dart`: simpan dan baca riwayat lokal
- `lib/pages/order_history_page.dart`: tampilan riwayat dan kondisi kosong/error
- `lib/theme/app_theme.dart`: tema UTS
- `lib/widgets/product_card.dart`: kartu dan gambar
- `test/`: 20 pengujian sebelumnya dan 5 pengujian riwayat tambahan (target 25).

Package: `http` untuk permintaan API, `cupertino_icons` bawaan template. `shared_preferences` untuk menyimpan riwayat sederhana (https://pub.dev/packages/shared_preferences).

## Menjalankan
Buka folder yang berisi pubspec.yaml menggunakan Android Studio. Gunakan Flutter SDK yang sama dengan UTS.

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d emulator-5554
```

Pengujian tahap ini perlu dijalankan oleh pengguna pada laptop dan emulator. Unit test menggunakan respons tiruan, bukan bukti koneksi langsung ke PlayPay. Uji manual: katalog, pencarian Mobile Legends/Free Fire, detail harga, perbedaan persyaratan, pilih nominal, buka halaman simulasi, uji field kosong, isi data contoh, batalkan/konfirmasi, cek SnackBar dan kembali ke katalog. Buka ikon riwayat, cek ringkasan, tutup aplikasi secara penuh lalu buka kembali untuk memeriksa penyimpanan. Data riwayat dapat hilang jika data aplikasi dihapus atau aplikasi di-uninstall.

Tahap 4C: pengguna melaporkan 15 pengujian lulus dan katalog/harga berhasil tampil. Tahap 5A: pengguna melaporkan 20 pengujian lulus, analyze tanpa isu, serta form Free Fire dan SnackBar terlihat di emulator. Tahap 5B belum diuji melalui Flutter SDK; jalankan ulang seluruh pengujian. Validasi hanya memeriksa isian wajib, bukan validitas akun game.
