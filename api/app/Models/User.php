<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, Notifiable;

    public const ROLE_ADMIN = 'admin';
    public const ROLE_WARGA = 'warga';

    protected $fillable = [
        'name',
        'email',
        'password',
        'no_hp',
        'role',
        'warga_id',
        'foto',
    ];

    protected $appends = ['foto_url'];

    protected $hidden = [
        'password',
    ];

    protected function casts(): array
    {
        return [
            'password' => 'hashed',
        ];
    }

    /**
     * Alamat publik foto profil (null jika belum ada foto).
     */
    public function getFotoUrlAttribute(): ?string
    {
        return $this->foto ? url('/api/foto/'.$this->foto) : null;
    }

    public function isAdmin(): bool
    {
        return $this->role === self::ROLE_ADMIN;
    }
}
