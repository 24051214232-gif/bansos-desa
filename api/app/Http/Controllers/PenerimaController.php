<?php

namespace App\Http\Controllers;

use App\Models\Penerima;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * Pengelolaan penerima bantuan. Penerima dibuat otomatis saat pengajuan disetujui.
 */
class PenerimaController extends Controller
{
    private const WITH_LIST = [
        'warga:id,nik,nama,rt,rw,alamat',
        'program:id,nama,jenis,nilai_bantuan',
    ];

    /** Daftar penerima (admin). */
    public function index(Request $request): JsonResponse
    {
        $status = $request->query('status');
        $programId = $request->query('program_id');
        $search = $request->query('q');

        $query = Penerima::with(self::WITH_LIST)
            ->when($status, fn ($q) => $q->where('status', $status))
            ->when($programId, fn ($q) => $q->where('program_id', $programId))
            ->when($search, function ($q) use ($search) {
                $q->whereHas('warga', fn ($w) => $w->where('nama', 'like', '%'.$search.'%')
                    ->orWhere('nik', 'like', '%'.$search.'%'));
            })
            ->latest();

        return response()->json($query->paginate(15));
    }

    public function show(Penerima $penerima): JsonResponse
    {
        return response()->json([
            'data' => $penerima->load('warga', 'program', 'pengajuan'),
        ]);
    }

    /** Ubah status penerima (aktif / selesai / dicabut) dan catatannya. */
    public function update(Request $request, Penerima $penerima): JsonResponse
    {
        $data = $request->validate([
            'status' => ['required', Rule::in(Penerima::STATUS)],
            'catatan' => ['nullable', 'string', 'max:500'],
        ]);

        // Mengaktifkan kembali penerima yang dicabut harus tetap memenuhi kuota.
        if (
            $penerima->status === 'dicabut'
            && $data['status'] !== 'dicabut'
            && Penerima::kuotaPenuh($penerima->program)
        ) {
            return response()->json([
                'message' => 'Kuota program sudah penuh, penerima tidak dapat diaktifkan kembali.',
            ], 422);
        }

        $penerima->update($data);

        return response()->json([
            'message' => 'Data penerima berhasil diperbarui.',
            'data' => $penerima->load(self::WITH_LIST),
        ]);
    }

    public function destroy(Penerima $penerima): JsonResponse
    {
        try {
            $penerima->delete();
        } catch (QueryException $e) {
            return response()->json([
                'message' => 'Penerima tidak dapat dihapus karena sudah memiliki catatan distribusi. Ubah statusnya menjadi "dicabut".',
            ], 409);
        }

        return response()->json(['message' => 'Penerima berhasil dihapus.']);
    }

    /** Daftar bantuan milik warga yang sedang login. */
    public function saya(Request $request): JsonResponse
    {
        $query = Penerima::with('program:id,nama,jenis,nilai_bantuan,periode_mulai,periode_selesai')
            ->where('warga_id', $request->user()->warga_id ?? 0)
            ->latest();

        return response()->json($query->paginate(15));
    }
}
