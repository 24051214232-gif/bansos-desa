<?php

namespace App\Http\Controllers;

use App\Models\JadwalDistribusi;
use App\Models\Penerima;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Penjadwalan distribusi bantuan.
 */
class JadwalDistribusiController extends Controller
{
    /** Daftar semua jadwal (admin). */
    public function index(Request $request): JsonResponse
    {
        $status = $request->query('status');
        $programId = $request->query('program_id');

        $query = JadwalDistribusi::with('program:id,nama,jenis')
            ->when($status, fn ($q) => $q->where('status', $status))
            ->when($programId, fn ($q) => $q->where('program_id', $programId))
            ->orderByDesc('tanggal')
            ->orderBy('jam_mulai');

        return response()->json($query->paginate(15));
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate(JadwalDistribusi::rules());

        $jadwal = JadwalDistribusi::create($data);

        return response()->json([
            'message' => 'Jadwal distribusi berhasil ditambahkan.',
            'data' => $jadwal->load('program:id,nama,jenis'),
        ], 201);
    }

    /** Detail jadwal. Warga hanya boleh melihat jadwal program yang diikutinya. */
    public function show(Request $request, JadwalDistribusi $jadwal): JsonResponse
    {
        $user = $request->user();

        if (! $user->isAdmin()) {
            $ikut = Penerima::where('warga_id', $user->warga_id ?? 0)
                ->where('program_id', $jadwal->program_id)
                ->where('status', 'aktif')
                ->exists();

            if (! $ikut) {
                return response()->json(['message' => 'Jadwal tidak ditemukan.'], 404);
            }
        }

        return response()->json([
            'data' => $jadwal->load('program:id,nama,jenis,nilai_bantuan'),
        ]);
    }

    public function update(Request $request, JadwalDistribusi $jadwal): JsonResponse
    {
        $data = $request->validate(JadwalDistribusi::rules());

        $jadwal->update($data);

        return response()->json([
            'message' => 'Jadwal distribusi berhasil diperbarui.',
            'data' => $jadwal->load('program:id,nama,jenis'),
        ]);
    }

    public function destroy(JadwalDistribusi $jadwal): JsonResponse
    {
        try {
            $jadwal->delete();
        } catch (QueryException $e) {
            return response()->json([
                'message' => 'Jadwal tidak dapat dihapus karena sudah memiliki catatan distribusi. Ubah statusnya menjadi "dibatalkan".',
            ], 409);
        }

        return response()->json(['message' => 'Jadwal distribusi berhasil dihapus.']);
    }

    /** Jadwal mendatang untuk program yang diikuti warga yang login. */
    public function saya(Request $request): JsonResponse
    {
        $programIds = Penerima::where('warga_id', $request->user()->warga_id ?? 0)
            ->where('status', 'aktif')
            ->pluck('program_id');

        $query = JadwalDistribusi::with('program:id,nama,jenis')
            ->whereIn('program_id', $programIds)
            ->whereDate('tanggal', '>=', today())
            ->whereIn('status', ['terjadwal', 'berlangsung'])
            ->orderBy('tanggal')
            ->orderBy('jam_mulai');

        return response()->json($query->paginate(15));
    }
}
