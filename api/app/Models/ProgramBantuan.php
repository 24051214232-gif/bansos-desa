<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Validation\Rule;

class ProgramBantuan extends Model
{
    protected $table = 'program_bantuan';

    public const JENIS = ['tunai', 'sembako', 'pendidikan', 'kesehatan', 'lainnya'];
    public const STATUS = ['draft', 'dibuka', 'ditutup'];

    protected $fillable = [
        'nama',
        'jenis',
        'deskripsi',
        'persyaratan',
        'kuota',
        'nilai_bantuan',
        'periode_mulai',
        'periode_selesai',
        'status',
    ];

    public function penerima(): HasMany
    {
        return $this->hasMany(Penerima::class, 'program_id');
    }

    /** Tambahkan atribut terisi_count (jumlah penerima yang belum dicabut). */
    public function scopeWithTerisi(Builder $query): Builder
    {
        return $query->withCount([
            'penerima as terisi_count' => fn ($q) => $q->where('status', '!=', 'dicabut'),
        ]);
    }

    public function loadTerisi(): static
    {
        return $this->loadCount([
            'penerima as terisi_count' => fn ($q) => $q->where('status', '!=', 'dicabut'),
        ]);
    }

    protected function casts(): array
    {
        return [
            'periode_mulai' => 'date:Y-m-d',
            'periode_selesai' => 'date:Y-m-d',
        ];
    }

    public static function rules(): array
    {
        return [
            'nama' => ['required', 'string', 'max:150'],
            'jenis' => ['required', Rule::in(self::JENIS)],
            'deskripsi' => ['nullable', 'string'],
            'persyaratan' => ['nullable', 'string'],
            'kuota' => ['required', 'integer', 'min:1'],
            'nilai_bantuan' => ['required', 'integer', 'min:0'],
            'periode_mulai' => ['required', 'date'],
            'periode_selesai' => ['required', 'date', 'after_or_equal:periode_mulai'],
            'status' => ['required', Rule::in(self::STATUS)],
        ];
    }
}
