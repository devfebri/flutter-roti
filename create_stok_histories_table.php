<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('stok_histories', function (Blueprint $table) {
            $table->id();
            $table->string('nama_roti');
            $table->integer('jumlah_roti');
            $table->date('tanggal_masuk');
            $table->unsignedBigInteger('kepalatokokios_id');
            $table->timestamps();

            $table->foreign('kepalatokokios_id')->references('id')->on('users')->onDelete('cascade');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('stok_histories');
    }
};
