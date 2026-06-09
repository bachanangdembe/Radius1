<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmCmtsTable extends Migration
{
    public function up()
    {
        Schema::create('rm_cmts', function (Blueprint $table) {
            $table->string('cmtsname', 128)->primary();
            $table->string('cmtsipaddress', 45)->nullable();
            $table->string('snmp_community', 64)->nullable();
            $table->string('description', 255)->nullable();
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_cmts');
    }
}
