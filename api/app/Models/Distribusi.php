<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Distribusi extends Model
{
    protected $table = 'distribusi';

    public const STATUS = ['diterima', 'diwakilkan'];

    protected $fillable = [
        'jadwal_id',
        'penerima_id',
        'status',
        'nama_pengambil',
        'catatan',
        'petugas_id',
        'tanggal_diterima',
    ];

    protected function casts(): array
    {
        return [
            'tanggal_diterima' => 'datetime',
        ];
    }

    public function jadwal(): BelongsTo
    {
        return $this->belongsTo(JadwalDistribusi::class, 'jadwal_id');
    }

    public function penerima(): BelongsTo
    {
        return $this->belongsTo(Penerima::class);
    }

    public function petugas(): BelongsTo
    {
        return $this->belongsTo(User::class, 'petugas_id')->select('id', 'name');
    }
}
