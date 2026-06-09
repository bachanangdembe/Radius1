<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmPostauthTable extends Migration
{
    public function up()
    {
        Schema::create('rm_postauth', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->string('username', 64)->nullable()->index();
            $table->string('pass', 64)->nullable();
            $table->string('reply', 32)->nullable();
            $table->string('nasipaddress', 45)->nullable();
            $table->dateTime('authdate')->nullable();
            $table->string('calledstationid', 64)->nullable();
            $table->string('callingstationid', 64)->nullable();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_postauth');
    }
}
