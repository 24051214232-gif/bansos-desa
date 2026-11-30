<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Warga;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;

/**
 * Data diri milik warga yang sedang login.
 */
class ProfilController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        $user = $request->user();

        return response()->json([
            'data' => $user->warga_id ? Warga::find($user->warga_id) : null,
        ]);
    }

    public function update(Request $request): JsonResponse
    {
        $user = $request->user();

        // Jika NIK sudah didata admin dan belum dipakai akun lain, akun ini mengambil alih data tersebut.
        $existing = Warga::where('nik', $request->input('nik'))->first();
        $claimable = $existing
            && ! $user->warga_id
            && ! User::where('warga_id', $existing->id)->where('id', '!=', $user->id)->exists();

        $ignoreId = $user->warga_id ?: ($claimable ? $existing->id : null);

        $validated = $request->validate(Warga::rules($ignoreId));

        // Status ekonomi hanya boleh ditentukan admin.
        $data = Arr::except($validated, ['status_ekonomi']);

        if ($user->warga_id) {
            $warga = Warga::findOrFail($user->warga_id);
            $warga->update($data);
        } elseif ($claimable) {
            $warga = $existing;
            $warga->update($data);
            $user->update(['warga_id' => $warga->id]);
        } else {
            $warga = Warga::create($data);
            $user->update(['warga_id' => $warga->id]);
        }

        return response()->json([
            'message' => 'Data diri berhasil disimpan.',
            'data' => $warga->fresh(),
        ]);
    }
}
