<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('program_bantuan', function (Blueprint $table) {
            $table->id();
            $table->string('nama', 150);
            $table->enum('jenis', ['tunai', 'sembako', 'pendidikan', 'kesehatan', 'lainnya'])->default('tunai');
            $table->text('deskripsi')->nullable();
            $table->text('persyaratan')->nullable();
            $table->unsignedInteger('kuota');
            $table->unsignedBigInteger('nilai_bantuan')->default(0);
            $table->date('periode_mulai');
            $table->date('periode_selesai');
            $table->enum('status', ['draft', 'dibuka', 'ditutup'])->default('dibuka');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('program_bantuan');
    }
};
