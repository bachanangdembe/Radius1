<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRadreplyTable extends Migration
{
    public function up()
    {
        Schema::create('radreply', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->string('username', 64)->nullable()->index();
            $table->string('attribute', 64)->nullable();
            $table->string('op', 2)->default(':=');
            $table->string('value', 253)->nullable();
        });
    }

    public function down()
    {
        Schema::dropIfExists('radreply');
    }
}
