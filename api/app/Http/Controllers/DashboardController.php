<?php

namespace App\Http\Controllers;

use App\Models\Distribusi;
use App\Models\JadwalDistribusi;
use App\Models\Penerima;
use App\Models\Pengajuan;
use App\Models\ProgramBantuan;
use App\Models\Warga;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    /** Ringkasan angka untuk beranda admin. */
    public function admin(): JsonResponse
    {
        $jadwalMendatang = JadwalDistribusi::with('program:id,nama')
            ->whereDate('tanggal', '>=', today())
            ->whereIn('status', ['terjadwal', 'berlangsung'])
            ->orderBy('tanggal')
            ->orderBy('jam_mulai')
            ->limit(3)
            ->get();

        return response()->json(['data' => [
            'total_warga' => Warga::count(),
            'program_dibuka' => ProgramBantuan::where('status', 'dibuka')->count(),
            'pengajuan_menunggu' => Pengajuan::where('status', 'diajukan')->count(),
            'pengajuan_disetujui' => Pengajuan::where('status', 'disetujui')->count(),
            'pengajuan_ditolak' => Pengajuan::where('status', 'ditolak')->count(),
            'penerima_aktif' => Penerima::where('status', 'aktif')->count(),
            'penyaluran_bulan_ini' => Distribusi::whereYear('tanggal_diterima', now()->year)
                ->whereMonth('tanggal_diterima', now()->month)
                ->count(),
            'jadwal_mendatang' => $jadwalMendatang,
        ]]);
    }

    /** Ringkasan untuk beranda warga. */
    public function warga(Request $request): JsonResponse
    {
        $wargaId = $request->user()->warga_id;

        $programIds = Penerima::where('warga_id', $wargaId ?? 0)
            ->where('status', 'aktif')
            ->pluck('program_id');

        $jadwalBerikutnya = JadwalDistribusi::with('program:id,nama')
            ->whereIn('program_id', $programIds)
            ->whereDate('tanggal', '>=', today())
            ->whereIn('status', ['terjadwal', 'berlangsung'])
            ->orderBy('tanggal')
            ->orderBy('jam_mulai')
            ->first();

        return response()->json(['data' => [
            'data_diri_lengkap' => $wargaId !== null,
            'pengajuan_menunggu' => Pengajuan::where('warga_id', $wargaId ?? 0)
                ->where('status', 'diajukan')->count(),
            'pengajuan_disetujui' => Pengajuan::where('warga_id', $wargaId ?? 0)
                ->where('status', 'disetujui')->count(),
            'pengajuan_ditolak' => Pengajuan::where('warga_id', $wargaId ?? 0)
                ->where('status', 'ditolak')->count(),
            'bantuan_aktif' => $programIds->count(),
            'jadwal_berikutnya' => $jadwalBerikutnya,
        ]]);
    }
}
