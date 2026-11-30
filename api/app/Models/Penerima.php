<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Penerima extends Model
{
    protected $table = 'penerima';

    public const STATUS = ['aktif', 'selesai', 'dicabut'];

    protected $fillable = [
        'pengajuan_id',
        'warga_id',
        'program_id',
        'status',
        'catatan',
    ];

    public function warga(): BelongsTo
    {
        return $this->belongsTo(Warga::class);
    }

    public function program(): BelongsTo
    {
        return $this->belongsTo(ProgramBantuan::class, 'program_id');
    }

    public function pengajuan(): BelongsTo
    {
        return $this->belongsTo(Pengajuan::class);
    }

    public function distribusi(): HasMany
    {
        return $this->hasMany(Distribusi::class, 'penerima_id');
    }

    /**
     * Kuota dianggap terpakai oleh penerima yang statusnya bukan "dicabut".
     */
    public static function kuotaPenuh(ProgramBantuan $program): bool
    {
        $terpakai = static::where('program_id', $program->id)
            ->where('status', '!=', 'dicabut')
            ->count();

        return $terpakai >= $program->kuota;
    }
}
