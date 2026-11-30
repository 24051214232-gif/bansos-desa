<?php

namespace App\Http\Controllers;

use App\Models\ProgramBantuan;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ProgramBantuanController extends Controller
{
    /**
     * Admin melihat semua program; warga hanya program yang sedang dibuka.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $search = $request->query('q');
        $status = $request->query('status');

        $query = ProgramBantuan::withTerisi()
            ->when(! $user->isAdmin(), fn ($q) => $q->where('status', 'dibuka'))
            ->when($user->isAdmin() && $status, fn ($q) => $q->where('status', $status))
            ->when($search, fn ($q) => $q->where('nama', 'like', '%'.$search.'%'))
            ->orderByDesc('periode_mulai')
            ->orderByDesc('id');

        return response()->json($query->paginate(15));
    }

    /** Daftar ringkas (id, nama) untuk pilihan dropdown di aplikasi admin. */
    public function opsi(): JsonResponse
    {
        return response()->json([
            'data' => ProgramBantuan::orderBy('nama')->get(['id', 'nama', 'status']),
        ]);
    }

    public function show(Request $request, ProgramBantuan $programBantuan): JsonResponse
    {
        if (! $request->user()->isAdmin() && $programBantuan->status !== 'dibuka') {
            return response()->json(['message' => 'Program tidak ditemukan.'], 404);
        }

        return response()->json(['data' => $programBantuan->loadTerisi()]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate(ProgramBantuan::rules());

        $program = ProgramBantuan::create($data);

        return response()->json([
            'message' => 'Program bantuan berhasil ditambahkan.',
            'data' => $program,
        ], 201);
    }

    public function update(Request $request, ProgramBantuan $programBantuan): JsonResponse
    {
        $data = $request->validate(ProgramBantuan::rules());

        $programBantuan->update($data);

        return response()->json([
            'message' => 'Program bantuan berhasil diperbarui.',
            'data' => $programBantuan,
        ]);
    }

    public function destroy(ProgramBantuan $programBantuan): JsonResponse
    {
        try {
            $programBantuan->delete();
        } catch (QueryException $e) {
            return response()->json([
                'message' => 'Program tidak dapat dihapus karena sudah memiliki pengajuan atau jadwal.',
            ], 409);
        }

        return response()->json(['message' => 'Program bantuan berhasil dihapus.']);
    }
}
