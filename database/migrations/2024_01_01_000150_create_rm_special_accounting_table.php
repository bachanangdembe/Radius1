<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmSpecialAccountingTable extends Migration
{
    public function up()
    {
        Schema::create('rm_special_accounting', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->tinyInteger('day_of_week')->nullable();
            $table->time('start_time')->nullable();
            $table->time('end_time')->nullable();
            $table->decimal('time_ratio', 5, 2)->default(1.00);
            $table->decimal('dl_ratio', 5, 2)->default(1.00);
            $table->decimal('ul_ratio', 5, 2)->default(1.00);
            $table->string('connection_allowed', 8)->default('yes');
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_special_accounting');
    }
}
