<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('warga', function (Blueprint $table) {
            $table->id();
            $table->string('nik', 16)->unique();
            $table->string('no_kk', 16)->nullable();
            $table->string('nama', 100);
            $table->enum('jenis_kelamin', ['L', 'P']);
            $table->date('tanggal_lahir')->nullable();
            $table->string('alamat');
            $table->string('rt', 5);
            $table->string('rw', 5);
            $table->string('pekerjaan', 100)->nullable();
            $table->unsignedBigInteger('penghasilan')->default(0);
            $table->unsignedTinyInteger('jumlah_tanggungan')->default(0);
            $table->string('no_hp', 20)->nullable();
            $table->enum('status_ekonomi', ['sangat_miskin', 'miskin', 'rentan', 'mampu'])->default('rentan');
            $table->timestamps();
        });

        // Hubungkan akun pengguna dengan data warga.
        Schema::table('users', function (Blueprint $table) {
            $table->foreign('warga_id')->references('id')->on('warga')->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropForeign(['warga_id']);
        });

        Schema::dropIfExists('warga');
    }
};
