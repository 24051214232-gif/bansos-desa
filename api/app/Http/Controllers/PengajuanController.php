<?php

namespace App\Http\Controllers;

use App\Models\Penerima;
use App\Models\Pengajuan;
use App\Models\ProgramBantuan;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

/**
 * Pengajuan bantuan oleh warga dan verifikasi oleh admin.
 */
class PengajuanController extends Controller
{
    private const WITH_LIST = [
        'warga:id,nik,nama,rt,rw,status_ekonomi',
        'program:id,nama,jenis,nilai_bantuan',
    ];

    // ------------------------------------------------------------------
    // Admin
    // ------------------------------------------------------------------

    /** Daftar seluruh pengajuan (admin), bisa difilter status/program/nama warga. */
    public function index(Request $request): JsonResponse
    {
        $status = $request->query('status');
        $programId = $request->query('program_id');
        $search = $request->query('q');

        $query = Pengajuan::with(self::WITH_LIST)
            ->when($status, fn ($q) => $q->where('status', $status))
            ->when($programId, fn ($q) => $q->where('program_id', $programId))
            ->when($search, function ($q) use ($search) {
                $q->whereHas('warga', fn ($w) => $w->where('nama', 'like', '%'.$search.'%')
                    ->orWhere('nik', 'like', '%'.$search.'%'));
            })
            ->latest();

        return response()->json($query->paginate(15));
    }

    /** Verifikasi pengajuan: setujui atau tolak. */
    public function verifikasi(Request $request, Pengajuan $pengajuan): JsonResponse
    {
        $data = $request->validate([
            'status' => ['required', Rule::in([Pengajuan::STATUS_DISETUJUI, Pengajuan::STATUS_DITOLAK])],
            'catatan' => [
                Rule::requiredIf($request->input('status') === Pengajuan::STATUS_DITOLAK),
                'nullable',
                'string',
                'max:500',
            ],
        ], [
            'catatan.required' => 'Alasan penolakan wajib diisi.',
        ]);

        if ($pengajuan->status !== Pengajuan::STATUS_DIAJUKAN) {
            return response()->json(['message' => 'Pengajuan ini sudah diverifikasi.'], 422);
        }

        $disetujui = $data['status'] === Pengajuan::STATUS_DISETUJUI;

        if ($disetujui && Penerima::kuotaPenuh($pengajuan->program)) {
            return response()->json([
                'message' => 'Kuota program sudah penuh, pengajuan tidak dapat disetujui.',
            ], 422);
        }

        DB::transaction(function () use ($pengajuan, $data, $request, $disetujui) {
            $pengajuan->update([
                'status' => $data['status'],
                'catatan_verifikasi' => $data['catatan'] ?? null,
                'verifikator_id' => $request->user()->id,
                'tanggal_verifikasi' => now(),
            ]);

            // Pengajuan yang disetujui otomatis menjadi penerima bantuan.
            if ($disetujui) {
                Penerima::firstOrCreate(
                    ['warga_id' => $pengajuan->warga_id, 'program_id' => $pengajuan->program_id],
                    ['pengajuan_id' => $pengajuan->id, 'status' => 'aktif']
                );
            }
        });

        return response()->json([
            'message' => $data['status'] === Pengajuan::STATUS_DISETUJUI
                ? 'Pengajuan disetujui.'
                : 'Pengajuan ditolak.',
            'data' => $pengajuan->load('warga', 'program', 'verifikator'),
        ]);
    }

    // ------------------------------------------------------------------
    // Warga
    // ------------------------------------------------------------------

    /** Riwayat pengajuan milik warga yang login. */
    public function saya(Request $request): JsonResponse
    {
        $status = $request->query('status');

        $query = Pengajuan::with(self::WITH_LIST)
            ->where('warga_id', $request->user()->warga_id ?? 0)
            ->when($status, fn ($q) => $q->where('status', $status))
            ->latest();

        return response()->json($query->paginate(15));
    }

    /** Warga mengajukan bantuan pada program yang sedang dibuka. */
    public function store(Request $request): JsonResponse
    {
        $user = $request->user();

        if (! $user->warga_id) {
            return response()->json([
                'message' => 'Lengkapi data diri Anda terlebih dahulu sebelum mengajukan bantuan.',
            ], 422);
        }

        $data = $request->validate([
            'program_id' => ['required', 'integer', 'exists:program_bantuan,id'],
            'alasan' => ['required', 'string', 'min:10', 'max:1000'],
        ], [
            'alasan.min' => 'Alasan pengajuan minimal 10 karakter.',
        ]);

        $program = ProgramBantuan::findOrFail($data['program_id']);

        $today = today();
        if (
            $program->status !== 'dibuka'
            || $today->lt($program->periode_mulai)
            || $today->gt($program->periode_selesai)
        ) {
            return response()->json([
                'message' => 'Program ini sedang tidak menerima pengajuan.',
            ], 422);
        }

        $sudahAda = Pengajuan::where('warga_id', $user->warga_id)
            ->where('program_id', $program->id)
            ->exists();

        if ($sudahAda) {
            return response()->json([
                'message' => 'Anda sudah pernah mengajukan program ini.',
            ], 422);
        }

        $pengajuan = Pengajuan::create([
            'warga_id' => $user->warga_id,
            'program_id' => $program->id,
            'alasan' => $data['alasan'],
            'status' => Pengajuan::STATUS_DIAJUKAN,
        ]);

        return response()->json([
            'message' => 'Pengajuan berhasil dikirim dan menunggu verifikasi.',
            'data' => $pengajuan->load(self::WITH_LIST),
        ], 201);
    }

    /** Warga membatalkan pengajuan yang belum diverifikasi. */
    public function destroy(Request $request, Pengajuan $pengajuan): JsonResponse
    {
        if ($pengajuan->warga_id !== $request->user()->warga_id) {
            return response()->json(['message' => 'Pengajuan tidak ditemukan.'], 404);
        }

        if ($pengajuan->status !== Pengajuan::STATUS_DIAJUKAN) {
            return response()->json([
                'message' => 'Pengajuan yang sudah diverifikasi tidak dapat dibatalkan.',
            ], 422);
        }

        $pengajuan->delete();

        return response()->json(['message' => 'Pengajuan dibatalkan.']);
    }

    // ------------------------------------------------------------------
    // Admin & warga
    // ------------------------------------------------------------------

    /** Detail pengajuan. Warga hanya boleh melihat miliknya sendiri. */
    public function show(Request $request, Pengajuan $pengajuan): JsonResponse
    {
        $user = $request->user();

        if (! $user->isAdmin() && $pengajuan->warga_id !== $user->warga_id) {
            return response()->json(['message' => 'Pengajuan tidak ditemukan.'], 404);
        }

        return response()->json([
            'data' => $pengajuan->load('warga', 'program', 'verifikator'),
        ]);
    }
}
