<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('distribusi', function (Blueprint $table) {
            $table->id();
            $table->foreignId('jadwal_id')->constrained('jadwal_distribusi')->restrictOnDelete();
            $table->foreignId('penerima_id')->constrained('penerima')->restrictOnDelete();
            $table->enum('status', ['diterima', 'diwakilkan'])->default('diterima');
            $table->string('nama_pengambil', 100)->nullable();
            $table->text('catatan')->nullable();
            $table->foreignId('petugas_id')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('tanggal_diterima')->useCurrent();
            $table->timestamps();

            // Satu penerima hanya tercatat satu kali pada tiap jadwal.
            $table->unique(['jadwal_id', 'penerima_id'], 'distribusi_jadwal_penerima_unique');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('distribusi');
    }
};
