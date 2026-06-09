<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmIppoolsTable extends Migration
{
    public function up()
    {
        Schema::create('rm_ippools', function (Blueprint $table) {
            $table->string('poolname', 32)->primary();
            $table->string('first_ip', 45)->nullable();
            $table->string('last_ip', 45)->nullable();
            $table->string('next_pool', 32)->nullable();
            $table->string('description', 255)->nullable();
            $table->string('type', 16)->default('RADIUS');
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_ippools');
    }
}
