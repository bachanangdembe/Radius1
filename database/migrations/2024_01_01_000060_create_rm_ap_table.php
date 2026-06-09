<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmApTable extends Migration
{
    public function up()
    {
        Schema::create('rm_ap', function (Blueprint $table) {
            $table->string('apname', 128)->primary();
            $table->string('apipaddress', 45)->nullable();
            $table->string('accessmode', 16)->default('SNMP');
            $table->string('snmp_community', 64)->nullable();
            $table->string('apiusername', 64)->nullable();
            $table->string('apipassword', 64)->nullable();
            $table->string('description', 255)->nullable();
            $table->boolean('enable')->default(true);
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_ap');
    }
}
