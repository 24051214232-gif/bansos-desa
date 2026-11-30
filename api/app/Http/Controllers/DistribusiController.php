<?php

namespace App\Http\Controllers;

use App\Models\Distribusi;
use App\Models\JadwalDistribusi;
use App\Models\Penerima;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

/**
 * Pencatatan penyaluran bantuan pada tiap jadwal distribusi.
 */
class DistribusiController extends Controller
{
    /**
     * Daftar penerima pada sebuah jadwal beserta status penyalurannya (admin).
     * Query: q (nama/NIK), filter (sudah|belum).
     */
    public function penerimaJadwal(Request $request, JadwalDistribusi $jadwal): JsonResponse
    {
        $search = $request->query('q');
        $filter = $request->query('filter');

        // Penerima program ini yang masih aktif, atau yang sudah tercatat pada jadwal ini.
        $eligible = function ($q) use ($jadwal) {
            $q->where('program_id', $jadwal->program_id)
                ->where(function ($w) use ($jadwal) {
                    $w->where('status', 'aktif')
                        ->orWhereHas('distribusi', fn ($d) => $d->where('jadwal_id', $jadwal->id));
                });
        };
        $padaJadwal = fn ($d) => $d->where('jadwal_id', $jadwal->id);

        $query = Penerima::query();
        $eligible($query);
        $query->with([
            'warga:id,nik,nama,rt,rw,alamat',
            'distribusi' => $padaJadwal,
        ])
            ->when($search, function ($q) use ($search) {
                $q->whereHas('warga', fn ($w) => $w->where('nama', 'like', '%'.$search.'%')
                    ->orWhere('nik', 'like', '%'.$search.'%'));
            })
            ->when($filter === 'sudah', fn ($q) => $q->whereHas('distribusi', $padaJadwal))
            ->when($filter === 'belum', fn ($q) => $q->whereDoesntHave('distribusi', $padaJadwal))
            ->orderBy('id');

        $base = Penerima::query();
        $eligible($base);
        $total = (clone $base)->count();
        $sudah = (clone $base)->whereHas('distribusi', $padaJadwal)->count();

        $page = $query->paginate(20);

        return response()->json(array_merge($page->toArray(), [
            'ringkasan' => [
                'total' => $total,
                'sudah' => $sudah,
                'belum' => $total - $sudah,
            ],
        ]));
    }

    /** Catat bahwa seorang penerima sudah menerima bantuan pada jadwal tertentu. */
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'jadwal_id' => ['required', 'integer', 'exists:jadwal_distribusi,id'],
            'penerima_id' => ['required', 'integer', 'exists:penerima,id'],
            'status' => ['required', Rule::in(Distribusi::STATUS)],
            'nama_pengambil' => [
                Rule::requiredIf($request->input('status') === 'diwakilkan'),
                'nullable',
                'string',
                'max:100',
            ],
            'catatan' => ['nullable', 'string', 'max:500'],
        ], [
            'nama_pengambil.required' => 'Nama pengambil wajib diisi jika bantuan diwakilkan.',
        ]);

        $jadwal = JadwalDistribusi::findOrFail($data['jadwal_id']);
        $penerima = Penerima::findOrFail($data['penerima_id']);

        if ($jadwal->status === 'dibatalkan') {
            return response()->json(['message' => 'Jadwal ini sudah dibatalkan.'], 422);
        }

        if ($penerima->program_id !== $jadwal->program_id) {
            return response()->json([
                'message' => 'Penerima bukan peserta program pada jadwal ini.',
            ], 422);
        }

        if ($penerima->status !== 'aktif') {
            return response()->json([
                'message' => 'Hanya penerima berstatus aktif yang dapat dicatat penyalurannya.',
            ], 422);
        }

        $sudahAda = Distribusi::where('jadwal_id', $jadwal->id)
            ->where('penerima_id', $penerima->id)
            ->exists();

        if ($sudahAda) {
            return response()->json([
                'message' => 'Penyaluran untuk penerima ini sudah dicatat pada jadwal tersebut.',
            ], 422);
        }

        $distribusi = DB::transaction(function () use ($data, $jadwal, $request) {
            $row = Distribusi::create([
                'jadwal_id' => $data['jadwal_id'],
                'penerima_id' => $data['penerima_id'],
                'status' => $data['status'],
                'nama_pengambil' => $data['status'] === 'diwakilkan' ? $data['nama_pengambil'] : null,
                'catatan' => $data['catatan'] ?? null,
                'petugas_id' => $request->user()->id,
                'tanggal_diterima' => now(),
            ]);

            // Pencatatan pertama menandai distribusi sedang berlangsung.
            if ($jadwal->status === 'terjadwal') {
                $jadwal->update(['status' => 'berlangsung']);
            }

            return $row;
        });

        return response()->json([
            'message' => 'Penyaluran bantuan berhasil dicatat.',
            'data' => $distribusi->load('petugas'),
        ], 201);
    }

    /** Batalkan pencatatan penyaluran (jika salah input). */
    public function destroy(Distribusi $distribusi): JsonResponse
    {
        $distribusi->delete();

        return response()->json(['message' => 'Pencatatan penyaluran dibatalkan.']);
    }

    /** Riwayat penerimaan bantuan milik warga yang login. */
    public function saya(Request $request): JsonResponse
    {
        $wargaId = $request->user()->warga_id ?? 0;

        $query = Distribusi::with([
            'jadwal:id,program_id,tanggal,lokasi',
            'jadwal.program:id,nama,jenis,nilai_bantuan',
        ])
            ->whereHas('penerima', fn ($q) => $q->where('warga_id', $wargaId))
            ->orderByDesc('tanggal_diterima');

        return response()->json($query->paginate(15));
    }
}
