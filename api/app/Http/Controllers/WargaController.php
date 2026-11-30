<?php

namespace App\Http\Controllers;

use App\Models\Warga;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Pendataan masyarakat (khusus admin).
 */
class WargaController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $search = $request->query('q');
        $status = $request->query('status_ekonomi');

        $query = Warga::query()
            ->when($search, function ($q) use ($search) {
                $like = '%'.$search.'%';
                $q->where(function ($w) use ($like) {
                    $w->where('nama', 'like', $like)
                        ->orWhere('nik', 'like', $like)
                        ->orWhere('alamat', 'like', $like);
                });
            })
            ->when($status, fn ($q) => $q->where('status_ekonomi', $status))
            ->orderBy('nama');

        return response()->json($query->paginate(15));
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate(Warga::rules());

        $warga = Warga::create($data);

        return response()->json([
            'message' => 'Data warga berhasil ditambahkan.',
            'data' => $warga,
        ], 201);
    }

    public function show(Warga $warga): JsonResponse
    {
        return response()->json(['data' => $warga]);
    }

    public function update(Request $request, Warga $warga): JsonResponse
    {
        $data = $request->validate(Warga::rules($warga->id));

        $warga->update($data);

        return response()->json([
            'message' => 'Data warga berhasil diperbarui.',
            'data' => $warga,
        ]);
    }

    public function destroy(Warga $warga): JsonResponse
    {
        try {
            $warga->delete();
        } catch (QueryException $e) {
            return response()->json([
                'message' => 'Data warga tidak dapat dihapus karena sudah dipakai pada data lain.',
            ], 409);
        }

        return response()->json(['message' => 'Data warga berhasil dihapus.']);
    }
}
