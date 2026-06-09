<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmSyslogTable extends Migration
{
    public function up()
    {
        Schema::create('rm_syslog', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->dateTime('timestamp')->nullable();
            $table->string('name', 64)->nullable();
            $table->string('ip', 45)->nullable();
            $table->text('event_description')->nullable();
            $table->text('additional_data')->nullable();
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_syslog');
    }
}
