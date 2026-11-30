<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('penerima', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pengajuan_id')->nullable()->unique()->constrained('pengajuan')->nullOnDelete();
            $table->foreignId('warga_id')->constrained('warga')->restrictOnDelete();
            $table->foreignId('program_id')->constrained('program_bantuan')->restrictOnDelete();
            $table->enum('status', ['aktif', 'selesai', 'dicabut'])->default('aktif');
            $table->text('catatan')->nullable();
            $table->timestamps();

            $table->unique(['warga_id', 'program_id'], 'penerima_warga_program_unique');
            $table->index('status');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('penerima');
    }
};
