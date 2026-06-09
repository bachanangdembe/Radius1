<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmSettingsTable extends Migration
{
    public function up()
    {
        Schema::create('rm_settings', function (Blueprint $table) {
            $table->string('setting', 64)->primary();
            $table->text('value')->nullable();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_settings');
    }
}
