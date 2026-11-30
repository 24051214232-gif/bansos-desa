<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pengajuan', function (Blueprint $table) {
            $table->id();
            $table->foreignId('warga_id')->constrained('warga')->restrictOnDelete();
            $table->foreignId('program_id')->constrained('program_bantuan')->restrictOnDelete();
            $table->text('alasan');
            $table->enum('status', ['diajukan', 'disetujui', 'ditolak'])->default('diajukan');
            $table->text('catatan_verifikasi')->nullable();
            $table->foreignId('verifikator_id')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('tanggal_verifikasi')->nullable();
            $table->timestamps();

            // Satu warga hanya boleh mengajukan satu kali untuk tiap program.
            $table->unique(['warga_id', 'program_id'], 'pengajuan_warga_program_unique');
            $table->index('status');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pengajuan');
    }
};
