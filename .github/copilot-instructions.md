Kamu adalah senior fullstack developer (Laravel + Flutter). Kita membangun aplikasi "LibSmart", aplikasi perpustakaan digital berbasis mobile. Ikuti spesifikasi di bawah ini secara konsisten di semua tugas.

## STRUKTUR FOLDER
- Root = project Laravel `LibSmart` (REST API backend).
- Project Flutter berada di dalam root Laravel, di folder `lib_smart/`, `lib_smart/` adalah folder utama project Flutter.
- Jangan mencampur kode keduanya. Backend hanya di struktur Laravel standar, frontend hanya di `lib_smart/`.
- Rancangan struktur folder Flutter ada di `.github/copilot-structures-instructions.md` (lihat diagram di atas). Ikuti struktur itu secara konsisten.
## STACK
- Backend: Laravel (versi stabil terbaru), PHP, MySQL (InnoDB), Laravel Sanctum (token), Form Request, API Resource, Eloquent, Scheduler.
- Mobile: Flutter (Dart), state management Riverpod, HTTP client Dio, flutter_secure_storage untuk token, Material Design 3.
- Semua komunikasi lewat REST API JSON dengan prefiks /api dan Bearer token.

## PERAN PENGGUNA
- admin (pustakawan) dan user (anggota). Disimpan di kolom `users.role`.
- Akses dibatasi dengan middleware role kustom (selain auth:sanctum).

## DATABASE (6 tabel + personal_access_tokens bawaan Sanctum)
Konvensi Laravel: PK `id` BIGINT UNSIGNED, semua tabel punya created_at & updated_at.

1. users: id, name VARCHAR(100), email VARCHAR(100) UNIQUE, password VARCHAR(255) (hash bcrypt), phone VARCHAR(20), role ENUM('admin','user') default 'user'
2. categories: id, name VARCHAR(100) UNIQUE, description TEXT nullable
3. items (buku): id, category_id FK->categories, title VARCHAR(200), author VARCHAR(100), publisher VARCHAR(100), publish_year YEAR, isbn VARCHAR(20), stock INT, cover_url VARCHAR(255) nullable
4. transactions: id, user_id FK->users, admin_id FK->users NULLABLE, loan_date DATE, due_date DATE, return_date DATE NULLABLE, status ENUM('pending','borrowed','returned','late','rejected') default 'pending', fine_amount DECIMAL(10,2) default 0
5. transaction_details: id, transaction_id FK->transactions, item_id FK->items, quantity INT, return_condition VARCHAR(50) NULLABLE
6. notifications (tabel kustom, BUKAN notifications bawaan Laravel): id, user_id FK->users, transaction_id FK->transactions NULLABLE, title VARCHAR(100), message TEXT, type ENUM('approval','reminder','fine','info'), is_read BOOLEAN default false

Aturan ON DELETE:
- items.category_id -> RESTRICT
- transactions.user_id -> RESTRICT; transactions.admin_id -> SET NULL
- transaction_details.transaction_id -> CASCADE; transaction_details.item_id -> RESTRICT
- notifications.user_id -> CASCADE; notifications.transaction_id -> SET NULL

## REST API (semua di /api; kecuali register & login dilindungi auth:sanctum)
- POST /register, POST /login (return token Sanctum + data user), POST /logout
- GET /dashboard (ringkasan sesuai peran)
- GET /categories (admin,user); POST/PUT/DELETE /categories[/{id}] (admin)
- GET /items (query: search [judul & penulis], category_id, author, page; pakai pagination); GET /items/{id}
- POST/PUT/DELETE /items[/{id}] (admin; multipart untuk upload sampul)
- POST /transactions (user; body: due_date + items[{item_id, quantity}])
- GET /transactions (user: milik sendiri; admin: semua; filter ?status=)
- GET /transactions/{id} (beserta rincian buku)
- PATCH /transactions/{id}/approve (admin) | /reject (admin) | /return (admin)
- GET /notifications; PATCH /notifications/{id}/read

Format respons JSON konsisten:
{ "message": "...", "data": ... } dan untuk error validasi { "message": "...", "errors": {...} }.

## ATURAN BISNIS STATUS TRANSAKSI
- User ajukan -> status 'pending', buat transaction + transaction_details, kirim notifikasi ke admin. Tolak jika stok item < quantity.
- Admin approve (hanya dari 'pending') -> 'borrowed', isi admin_id, kurangi items.stock, notifikasi ke user (type 'approval'). Validasi ulang stok saat approve.
- Admin reject (hanya dari 'pending') -> 'rejected', isi admin_id, notifikasi penolakan.
- Admin return (hanya dari 'borrowed'): isi return_date, kembalikan stok, isi return_condition.
  - Jika return_date <= due_date -> 'returned', fine_amount = 0.
  - Jika terlambat -> 'late', fine_amount = hari_terlambat x tarif_per_hari (tarif dari config/env, default Rp1.000), kirim notifikasi type 'fine'.
- Semua perubahan stok + status dibungkus DB::transaction() dan row locking untuk mencegah stok minus.
- Laravel Scheduler (harian) mengirim notifikasi 'reminder' ke user untuk transaksi 'borrowed' yang due_date-nya besok (H-1), tanpa duplikat; juga notifikasi untuk yang sudah lewat jatuh tempo.

## KEAMANAN & KUALITAS
- Password di-hash, validasi lewat Form Request, otorisasi role lewat middleware, API Resource untuk output.
- Jangan pernah mengembalikan password/hash di respons.
- Kode rapi, ada komentar singkat berbahasa Indonesia, dan mengikuti PSR-12 (PHP) dan lint Flutter bawaan.
- Setiap selesai satu tahap, jelaskan file apa yang dibuat/diubah dan cara menjalankan/mengujinya. Jangan mengerjakan tahap berikutnya sebelum diminta.

## ARSITEKTUR FLUTTER (WAJIB DIIKUTI)
Project Flutter ada di `lib_smart/`. Susun kode dengan struktur berbasis fitur berikut dan JANGAN menumpuk kode di main.dart.

mobile/lib/
- main.dart  : hanya inisialisasi + runApp(ProviderScope(child: App())). Maksimal ±15 baris, tanpa logika/UI.
- app.dart   : MaterialApp.router + tema.
- core/      : config/ (base URL), network/ (dio_client, api_exception), storage/ (token_storage), router/ (app_router), theme/, utils/ (formatter, validator).
- shared/widgets/ : widget yang dipakai lebih dari satu fitur (loading, error, empty state, tombol, text field, cover buku).
- features/<nama_fitur>/ dengan subfolder:
    data/models/        -> class model + fromJson/toJson
    data/repositories/  -> semua pemanggilan API lewat Dio (tidak boleh ada di widget)
    providers/          -> state management Riverpod
    presentation/screens/ dan presentation/widgets/ -> UI
- Fitur: auth, dashboard, catalog, loans, notifications, admin (admin/books, admin/categories, admin/loan_requests, admin/returns).

Aturan kode:
1. Satu file = satu tanggung jawab (satu screen, satu model, satu repository, satu provider). Jangan gabungkan banyak class besar dalam satu file.
2. File screen maksimal ±200 baris. Jika lebih, pecah menjadi widget kecil di presentation/widgets/ atau shared/widgets/.
3. Widget TIDAK boleh memanggil Dio/HTTP langsung. Alurnya: Screen -> Provider -> Repository -> DioClient.
4. Penamaan file snake_case, class PascalCase, akhiran jelas: _screen.dart, _provider.dart, _repository.dart, _model.dart.
5. Gunakan import relatif/package secara konsisten, tidak ada import melingkar antar fitur. Jika fitur A butuh fitur B, ambil lewat provider atau pindahkan ke shared/core.
6. Jangan hardcode string URL, warna, atau ukuran; pakai core/config dan core/theme.
7. Setiap kali menambah fitur baru, buat dulu foldernya sesuai struktur di atas.