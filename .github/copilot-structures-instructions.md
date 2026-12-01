lib_smart/lib/
├── main.dart                  # hanya runApp + ProviderScope (maks ±15 baris)
├── app.dart                   # MaterialApp.router + tema
│
├── core/                      # hal teknis yang dipakai semua fitur
│   ├── config/                # api_config.dart (base URL), app_constants.dart
│   ├── network/               # dio_client.dart, api_exception.dart
│   ├── storage/               # token_storage.dart (flutter_secure_storage)
│   ├── router/                # app_router.dart (go_router + redirect per role)
│   ├── theme/                 # app_theme.dart, app_colors.dart
│   └── utils/                 # date_formatter.dart, currency_formatter.dart, validators.dart
│
├── shared/
│   └── widgets/               # widget umum: loading_view, error_view, empty_view,
│                              # app_button, app_text_field, book_cover_image
│
└── features/
    ├── auth/
    │   ├── data/              # models/ (user_model.dart), repositories/ (auth_repository.dart)
    │   ├── providers/         # auth_provider.dart
    │   └── presentation/      # screens/ (login_screen, register_screen), widgets/
    ├── dashboard/             # struktur sama: data/ providers/ presentation/
    ├── catalog/               # buku & kategori (list, search, filter, detail)
    ├── loans/                 # ajukan peminjaman, riwayat, detail transaksi
    ├── notifications/
    └── admin/
        ├── books/             # kelola buku
        ├── categories/        # kelola kategori
        ├── loan_requests/     # setujui/tolak pengajuan
        └── returns/           # catat pengembalian