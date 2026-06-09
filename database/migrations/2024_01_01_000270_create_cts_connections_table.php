<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateCtsConnectionsTable extends Migration
{
    public function up()
    {
        Schema::create('cts_connections', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->string('username', 64)->nullable()->index();
            $table->string('source_ip', 45)->nullable();
            $table->integer('source_port')->nullable();
            $table->string('dest_ip', 45)->nullable();
            $table->integer('dest_port')->nullable();
            $table->string('protocol', 8)->nullable();
            $table->dateTime('timestamp')->nullable();
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('cts_connections');
    }
}
