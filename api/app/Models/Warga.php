<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Validation\Rule;

class Warga extends Model
{
    protected $table = 'warga';

    public const STATUS_EKONOMI = ['sangat_miskin', 'miskin', 'rentan', 'mampu'];

    protected $fillable = [
        'nik',
        'no_kk',
        'nama',
        'jenis_kelamin',
        'tanggal_lahir',
        'alamat',
        'rt',
        'rw',
        'pekerjaan',
        'penghasilan',
        'jumlah_tanggungan',
        'no_hp',
        'status_ekonomi',
    ];

    public function user(): HasOne
    {
        return $this->hasOne(User::class, 'warga_id');
    }

    /**
     * Aturan validasi data warga (dipakai admin dan warga yang mengisi data diri).
     */
    public static function rules(?int $ignoreId = null): array
    {
        return [
            'nik' => ['required', 'digits:16', Rule::unique('warga', 'nik')->ignore($ignoreId)],
            'no_kk' => ['nullable', 'digits:16'],
            'nama' => ['required', 'string', 'max:100'],
            'jenis_kelamin' => ['required', Rule::in(['L', 'P'])],
            'tanggal_lahir' => ['nullable', 'date', 'before_or_equal:today'],
            'alamat' => ['required', 'string', 'max:255'],
            'rt' => ['required', 'string', 'max:5'],
            'rw' => ['required', 'string', 'max:5'],
            'pekerjaan' => ['nullable', 'string', 'max:100'],
            'penghasilan' => ['required', 'integer', 'min:0'],
            'jumlah_tanggungan' => ['required', 'integer', 'min:0', 'max:30'],
            'no_hp' => ['nullable', 'string', 'max:20'],
            'status_ekonomi' => ['nullable', Rule::in(self::STATUS_EKONOMI)],
        ];
    }
}
