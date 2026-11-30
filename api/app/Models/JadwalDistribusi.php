<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Validation\Rule;

class JadwalDistribusi extends Model
{
    protected $table = 'jadwal_distribusi';

    public const STATUS = ['terjadwal', 'berlangsung', 'selesai', 'dibatalkan'];

    protected $fillable = [
        'program_id',
        'tanggal',
        'jam_mulai',
        'jam_selesai',
        'lokasi',
        'keterangan',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'tanggal' => 'date:Y-m-d',
        ];
    }

    public function program(): BelongsTo
    {
        return $this->belongsTo(ProgramBantuan::class, 'program_id');
    }

    public static function rules(): array
    {
        return [
            'program_id' => ['required', 'integer', 'exists:program_bantuan,id'],
            'tanggal' => ['required', 'date'],
            'jam_mulai' => ['required', 'date_format:H:i'],
            'jam_selesai' => ['nullable', 'date_format:H:i', 'after:jam_mulai'],
            'lokasi' => ['required', 'string', 'max:200'],
            'keterangan' => ['nullable', 'string', 'max:1000'],
            'status' => ['required', Rule::in(self::STATUS)],
        ];
    }
}
