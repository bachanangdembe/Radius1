<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmNasTable extends Migration
{
    public function up()
    {
        Schema::create('rm_nas', function (Blueprint $table) {
            $table->string('nasname', 128)->primary();
            $table->string('nasipaddress', 45)->nullable();
            $table->string('type', 32)->default('Mikrotik');
            $table->string('secret', 64)->nullable();
            $table->string('password', 64)->nullable();
            $table->string('description', 255)->nullable();
            $table->string('community', 64)->nullable();
            $table->string('apiusername', 64)->nullable();
            $table->string('apipassword', 64)->nullable();
            $table->boolean('enable_mtik_api')->default(false);
            $table->string('cisco_bandwidth', 32)->default('none');
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_nas');
    }
}
