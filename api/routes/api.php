<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\DistribusiController;
use App\Http\Controllers\FotoProfilController;
use App\Http\Controllers\JadwalDistribusiController;
use App\Http\Controllers\PenerimaController;
use App\Http\Controllers\PengajuanController;
use App\Http\Controllers\ProfilController;
use App\Http\Controllers\ProgramBantuanController;
use App\Http\Controllers\WargaController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Rute API SiBansos Desa (prefix otomatis: /api)
|--------------------------------------------------------------------------
*/

// Publik
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::get('/foto/{filename}', [FotoProfilController::class, 'tampil'])
    ->where('filename', '[A-Za-z0-9]+\.(jpg|jpeg|png|webp)');

// Wajib login
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // ---- Foto profil (admin dan warga) ----
    Route::post('/foto-profil', [FotoProfilController::class, 'simpan']);
    Route::delete('/foto-profil', [FotoProfilController::class, 'hapus']);

    // ---- Program bantuan (dibaca admin dan warga) ----
    Route::get('/program-bantuan', [ProgramBantuanController::class, 'index']);
    Route::get('/program-bantuan/{programBantuan}', [ProgramBantuanController::class, 'show']);

    // ---- Detail pengajuan (admin: semua, warga: miliknya) ----
    Route::get('/pengajuan/{pengajuan}', [PengajuanController::class, 'show'])
        ->whereNumber('pengajuan');

    // ---- Detail jadwal (admin: semua, warga: program yang diikuti) ----
    Route::get('/jadwal/{jadwal}', [JadwalDistribusiController::class, 'show'])
        ->whereNumber('jadwal');

    // ---- Khusus warga ----
    Route::middleware('role:warga')->group(function () {
        Route::get('/profil', [ProfilController::class, 'show']);
        Route::put('/profil', [ProfilController::class, 'update']);

        Route::get('/pengajuan-saya', [PengajuanController::class, 'saya']);
        Route::post('/pengajuan', [PengajuanController::class, 'store']);
        Route::delete('/pengajuan/{pengajuan}', [PengajuanController::class, 'destroy']);

        Route::get('/dashboard-warga', [DashboardController::class, 'warga']);
        Route::get('/bantuan-saya', [PenerimaController::class, 'saya']);
        Route::get('/jadwal-saya', [JadwalDistribusiController::class, 'saya']);
        Route::get('/riwayat-saya', [DistribusiController::class, 'saya']);
    });

    // ---- Khusus admin ----
    Route::middleware('role:admin')->group(function () {
        Route::apiResource('warga', WargaController::class);

        Route::post('/program-bantuan', [ProgramBantuanController::class, 'store']);
        Route::put('/program-bantuan/{programBantuan}', [ProgramBantuanController::class, 'update']);
        Route::delete('/program-bantuan/{programBantuan}', [ProgramBantuanController::class, 'destroy']);

        Route::get('/pengajuan', [PengajuanController::class, 'index']);
        Route::put('/pengajuan/{pengajuan}/verifikasi', [PengajuanController::class, 'verifikasi']);

        Route::get('/dashboard-admin', [DashboardController::class, 'admin']);
        Route::get('/program-bantuan-opsi', [ProgramBantuanController::class, 'opsi']);

        Route::get('/jadwal', [JadwalDistribusiController::class, 'index']);
        Route::post('/jadwal', [JadwalDistribusiController::class, 'store']);
        Route::put('/jadwal/{jadwal}', [JadwalDistribusiController::class, 'update']);
        Route::delete('/jadwal/{jadwal}', [JadwalDistribusiController::class, 'destroy']);

        Route::get('/jadwal/{jadwal}/penerima', [DistribusiController::class, 'penerimaJadwal']);
        Route::post('/distribusi', [DistribusiController::class, 'store']);
        Route::delete('/distribusi/{distribusi}', [DistribusiController::class, 'destroy']);

        Route::get('/penerima', [PenerimaController::class, 'index']);
        Route::get('/penerima/{penerima}', [PenerimaController::class, 'show']);
        Route::put('/penerima/{penerima}', [PenerimaController::class, 'update']);
        Route::delete('/penerima/{penerima}', [PenerimaController::class, 'destroy']);
    });
});
