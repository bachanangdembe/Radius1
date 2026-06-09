<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmRefillCardsTable extends Migration
{
    public function up()
    {
        Schema::create('rm_refill_cards', function (Blueprint $table) {
            $table->string('pin', 64)->primary();
            $table->string('series', 64)->nullable()->index();
            $table->string('password', 64)->nullable();
            $table->string('status', 16)->default('active');
            $table->decimal('gross_value', 10, 2)->default(0);
            $table->dateTime('generated_on')->nullable();
            $table->string('activated_by', 32)->nullable();
            $table->dateTime('activated_on')->nullable();
            $table->date('valid_till')->nullable();
            $table->string('servicename', 32)->nullable();
            $table->bigInteger('dl_limit')->nullable();
            $table->bigInteger('ul_limit')->nullable();
            $table->bigInteger('total_limit')->nullable();
            $table->integer('online_time_limit')->nullable();
            $table->date('expiration')->nullable();
            $table->integer('available_time')->nullable();
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_refill_cards');
    }
}
