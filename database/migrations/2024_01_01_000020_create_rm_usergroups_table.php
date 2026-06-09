<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmUsergroupsTable extends Migration
{
    public function up()
    {
        Schema::create('rm_usergroups', function (Blueprint $table) {
            $table->string('groupname', 32)->primary();
            $table->string('description', 255)->nullable();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_usergroups');
    }
}
