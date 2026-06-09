<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmDynamicRatesTable extends Migration
{
    public function up()
    {
        Schema::create('rm_dynamic_rates', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->tinyInteger('day_of_week')->nullable();
            $table->time('start_time')->nullable();
            $table->time('end_time')->nullable();
            $table->integer('dl_rate')->nullable();
            $table->integer('ul_rate')->nullable();
            $table->integer('burst_dl')->nullable();
            $table->integer('burst_ul')->nullable();
            $table->integer('burst_threshold_dl')->nullable();
            $table->integer('burst_threshold_ul')->nullable();
            $table->integer('burst_time_dl')->nullable();
            $table->integer('burst_time_ul')->nullable();
            $table->integer('priority')->default(0);
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_dynamic_rates');
    }
}
