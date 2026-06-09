<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmCardSeriesTable extends Migration
{
    public function up()
    {
        Schema::create('rm_card_series', function (Blueprint $table) {
            $table->string('series', 64)->primary();
            $table->string('cardtype', 16)->default('refill');
            $table->integer('quantity')->default(0);
            $table->decimal('gross_value', 10, 2)->default(0);
            $table->date('valid_till')->nullable();
            $table->dateTime('generated_on')->nullable();
            $table->string('servicename', 32)->nullable();
            $table->bigInteger('dl_limit')->nullable();
            $table->bigInteger('ul_limit')->nullable();
            $table->bigInteger('total_limit')->nullable();
            $table->integer('online_time_limit')->nullable();
            $table->string('expiration_type', 32)->nullable();
            $table->integer('available_time')->nullable();
            $table->integer('pin_length')->default(6);
            $table->integer('password_length')->default(6);
            $table->integer('simuse')->default(1);
            $table->string('prefix', 8)->nullable();
            $table->string('groupname', 32)->nullable();
            $table->boolean('sms_verify')->default(false);
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_card_series');
    }
}
