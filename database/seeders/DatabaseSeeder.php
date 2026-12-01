<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Item;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@libsmart.test'],
            [
                'name' => 'Admin LibSmart',
                'password' => Hash::make('password'),
                'phone' => '081200000001',
                'role' => 'admin',
            ],
        );

        foreach ([
            [
                'name' => 'Anggota Satu',
                'email' => 'user1@libsmart.test',
                'phone' => '081200000002',
            ],
            [
                'name' => 'Anggota Dua',
                'email' => 'user2@libsmart.test',
                'phone' => '081200000003',
            ],
        ] as $user) {
            User::updateOrCreate(
                ['email' => $user['email']],
                [
                    ...$user,
                    'password' => Hash::make('password'),
                    'role' => 'user',
                ],
            );
        }

        $categoryDescriptions = [
            'Fiksi' => 'Novel dan cerita rekaan.',
            'Ilmu Pengetahuan' => 'Buku sains dan pengetahuan umum.',
            'Teknologi' => 'Buku komputer dan teknologi.',
            'Sejarah' => 'Buku sejarah dan kebudayaan.',
            'Pendidikan' => 'Buku pembelajaran dan pengembangan diri.',
        ];

        foreach ($categoryDescriptions as $name => $description) {
            Category::updateOrCreate(
                ['name' => $name],
                ['description' => $description],
            );
        }

        $items = [
            ['Fiksi', 'Peta Kota yang Hilang', 'Nadia Pratama', 'Pustaka Nusa', 2022, '9780000000001', 4],
            ['Fiksi', 'Musim di Ujung Senja', 'Raka Wibowo', 'Pustaka Nusa', 2021, '9780000000002', 2],
            ['Fiksi', 'Surat untuk Esok Hari', 'Mira Anindya', 'Aksara Kita', 2023, '9780000000003', 7],
            ['Ilmu Pengetahuan', 'Mengenal Langit Malam', 'Dimas Santoso', 'Cakrawala Ilmu', 2020, '9780000000004', 3],
            ['Ilmu Pengetahuan', 'Eksperimen Sains Sederhana', 'Rina Lestari', 'Cakrawala Ilmu', 2024, '9780000000005', 5],
            ['Ilmu Pengetahuan', 'Ekologi untuk Semua', 'Bayu Mahendra', 'Bumi Aksara', 2022, '9780000000006', 1],
            ['Teknologi', 'Dasar Pemrograman Modern', 'Arif Nugraha', 'Tekno Media', 2023, '9780000000007', 6],
            ['Teknologi', 'Jaringan Komputer Praktis', 'Sari Puspita', 'Tekno Media', 2021, '9780000000008', 2],
            ['Teknologi', 'Data dan Kehidupan Digital', 'Fajar Ramadhan', 'Inovasi Press', 2025, '9780000000009', 8],
            ['Sejarah', 'Jejak Nusantara', 'Intan Permata', 'Bumi Aksara', 2019, '9780000000010', 3],
            ['Sejarah', 'Kisah Kota-Kota Lama', 'Teguh Prakoso', 'Aksara Kita', 2022, '9780000000011', 0],
            ['Sejarah', 'Warisan Budaya Kepulauan', 'Laras Wulandari', 'Pustaka Nusa', 2024, '9780000000012', 4],
            ['Pendidikan', 'Belajar Efektif Setiap Hari', 'Dewi Anggraini', 'Cerdas Media', 2021, '9780000000013', 9],
            ['Pendidikan', 'Panduan Menulis Ilmiah', 'Bima Kurniawan', 'Cerdas Media', 2023, '9780000000014', 2],
            ['Pendidikan', 'Berpikir Kritis untuk Pemula', 'Tari Kusuma', 'Inovasi Press', 2025, '9780000000015', 5],
        ];

        foreach ($items as [$category, $title, $author, $publisher, $year, $isbn, $stock]) {
            Item::updateOrCreate(
                ['isbn' => $isbn],
                [
                    'category_id' => Category::where('name', $category)->value('id'),
                    'title' => $title,
                    'author' => $author,
                    'publisher' => $publisher,
                    'publish_year' => $year,
                    'stock' => $stock,
                ],
            );
        }
    }
}
