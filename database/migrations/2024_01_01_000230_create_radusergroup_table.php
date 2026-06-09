<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRadusergroupTable extends Migration
{
    public function up()
    {
        Schema::create('radusergroup', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->string('username', 64)->nullable()->index();
            $table->string('groupname', 64)->nullable();
            $table->integer('priority')->default(0);
        });
    }

    public function down()
    {
        Schema::dropIfExists('radusergroup');
    }
}
