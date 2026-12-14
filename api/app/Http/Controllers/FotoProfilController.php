<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Symfony\Component\HttpFoundation\BinaryFileResponse;

/**
 * Foto profil pengguna (admin maupun warga).
 */
class FotoProfilController extends Controller
{
    private const FOLDER = 'foto';

    /**
     * Unggah atau ganti foto profil. Berkas lama otomatis dihapus.
     */
    public function simpan(Request $request): JsonResponse
    {
        $request->validate([
            'foto' => ['required', 'file', 'image', 'mimes:jpg,jpeg,png,webp', 'max:2048'],
        ], [
            'foto.required' => 'Pilih foto terlebih dahulu.',
            'foto.image' => 'Berkas harus berupa gambar.',
            'foto.mimes' => 'Format foto harus JPG, PNG, atau WEBP.',
            'foto.max' => 'Ukuran foto maksimal 2 MB.',
        ]);

        $user = $request->user();
        $this->hapusBerkas($user->foto);

        $file = $request->file('foto');
        $nama = Str::random(40).'.'.$file->extension();
        Storage::disk('local')->putFileAs(self::FOLDER, $file, $nama);

        $user->update(['foto' => $nama]);

        return response()->json([
            'message' => 'Foto profil berhasil diperbarui.',
            'data' => $user->fresh(),
        ]);
    }

    /**
     * Hapus foto profil.
     */
    public function hapus(Request $request): JsonResponse
    {
        $user = $request->user();
        $this->hapusBerkas($user->foto);
        $user->update(['foto' => null]);

        return response()->json([
            'message' => 'Foto profil dihapus.',
            'data' => $user->fresh(),
        ]);
    }

    /**
     * Tampilkan berkas foto (publik agar bisa dimuat langsung oleh aplikasi).
     */
    public function tampil(string $filename): BinaryFileResponse
    {
        $path = self::FOLDER.'/'.$filename;
        abort_unless(Storage::disk('local')->exists($path), 404);

        return response()->file(Storage::disk('local')->path($path), [
            'Cache-Control' => 'public, max-age=86400',
        ]);
    }

    private function hapusBerkas(?string $nama): void
    {
        if ($nama) {
            Storage::disk('local')->delete(self::FOLDER.'/'.$nama);
        }
    }
}
