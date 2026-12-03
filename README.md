# LibSmart

LibSmart adalah aplikasi perpustakaan digital dengan backend REST API Laravel dan aplikasi mobile Flutter.

## Persiapan backend

Kebutuhan: PHP sesuai `composer.json`, Composer, MySQL, dan ekstensi PHP yang dibutuhkan Laravel.

1. Pastikan server MySQL berjalan, lalu buat database `libsmart` (misalnya lewat phpMyAdmin/HeidiSQL atau MySQL CLI):

   ```sql
   CREATE DATABASE libsmart CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```

2. Dari root repository, pasang dependency dan siapkan environment:

   ```powershell
   composer install
   Copy-Item .env.example .env
   php artisan key:generate
   ```

3. Periksa `.env` dan sesuaikan koneksi MySQL (`DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`, dan `DB_PASSWORD`). Database default pada contoh adalah `libsmart`.
4. Jalankan migrasi dan data demo, lalu tautkan storage untuk sampul buku:

   ```powershell
   php artisan migrate --seed
   php artisan storage:link
   ```

   Jika ingin menghapus semua tabel dan data terlebih dahulu pada database lokal, gunakan `php artisan migrate:fresh --seed` sebagai pengganti `migrate --seed`.
5. Jalankan API:

   ```powershell
   php artisan serve
   ```

   API Explorer interaktif tersedia di `http://127.0.0.1:8000/api`. Pilih endpoint untuk mengisi URL dan body, lalu tekan **Kirim request**. Token dari respons login akan dipakai otomatis untuk request berikutnya pada halaman tersebut. Base URL API adalah `http://127.0.0.1:8000/api`.
6. Di terminal terpisah, jalankan scheduler agar pengingat pinjaman diproses:

   ```powershell
   php artisan schedule:work
   ```

## Menjalankan aplikasi Flutter

Pastikan backend berjalan. Dari terminal:

```powershell
Set-Location lib_smart
flutter pub get
flutter run -d windows
```

Default URL otomatis memakai `http://127.0.0.1:8000/api` untuk Windows, desktop, dan web; Android Emulator memakai `http://10.0.2.2:8000/api`. Untuk menjalankan di Android Emulator gunakan `flutter run -d emulator-5554` (ganti dengan ID dari `flutter devices`). Untuk perangkat fisik, set `API_BASE_URL` ke alamat IP komputer yang dapat dijangkau perangkat, dan jalankan Laravel dengan `php artisan serve --host=0.0.0.0`. HTTP hanya digunakan untuk debug; build release memerlukan `API_BASE_URL` ber-HTTPS.

## Akun demo

Semua akun demo menggunakan password `password`:

| Peran | Email |
|---|---|
| Admin | `admin@libsmart.test` |
| Anggota | `user1@libsmart.test` |
| Anggota | `user2@libsmart.test` |

Akun ini hanya untuk pengembangan lokal. Ganti atau nonaktifkan sebelum deployment.
