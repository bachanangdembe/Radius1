<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmIasTemplatesTable extends Migration
{
    public function up()
    {
        Schema::create('rm_ias_templates', function (Blueprint $table) {
            $table->string('iasname', 64)->primary();
            $table->boolean('enable')->default(true);
            $table->decimal('price', 10, 2)->default(0);
            $table->string('servicename', 32)->nullable();
            $table->date('expiration_date')->nullable();
            $table->bigInteger('dl_limit')->nullable();
            $table->bigInteger('ul_limit')->nullable();
            $table->bigInteger('total_limit')->nullable();
            $table->integer('online_time_limit')->nullable();
            $table->string('expiration_type', 32)->nullable();
            $table->integer('available_time')->nullable();
            $table->integer('simuse')->default(1);
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_ias_templates');
    }
}
