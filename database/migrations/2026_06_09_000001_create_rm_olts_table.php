<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmOltsTable extends Migration
{
    public function up()
    {
        Schema::create('rm_olts', function (Blueprint $table) {
            $table->id();
            $table->string('name', 64);
            $table->string('ip', 45);
            $table->integer('port')->default(161);
            $table->enum('vendor', ['vsol', 'bdcom', 'hsgq', 'huawei']);
            $table->string('model', 64)->nullable();
            $table->string('snmp_community', 64)->nullable();
            $table->string('snmp_version', 8)->default('v2c');
            $table->string('username', 64)->nullable();
            $table->string('password', 255)->nullable();
            $table->integer('ssh_port')->default(22);
            $table->string('location', 128)->nullable();
            $table->text('description')->nullable();
            $table->boolean('enable')->default(true);
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_olts');
    }
}
