<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateBankSettingsTable extends Migration
{
    public function up()
    {
        Schema::create('bank_settings', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->string('bank_name', 128)->nullable();
            $table->string('account_name', 128)->nullable();
            $table->string('account_number', 64)->nullable();
            $table->string('branch', 128)->nullable();
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('bank_settings');
    }
}
