<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Akun admin (perangkat desa)
        User::updateOrCreate(
            ['email' => 'admin@desa.id'],
            [
                'name' => 'Admin Desa',
                'password' => 'admin123',
                'no_hp' => '081200000001',
                'role' => User::ROLE_ADMIN,
            ]
        );
    }
}
