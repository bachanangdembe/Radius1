<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmServicesHistoryTable extends Migration
{
    public function up()
    {
        Schema::create('rm_services_history', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->string('username', 32)->nullable()->index();
            $table->string('srvname', 32)->nullable();
            $table->dateTime('from_date')->nullable();
            $table->dateTime('to_date')->nullable();
            $table->bigInteger('total_dl')->default(0);
            $table->bigInteger('total_ul')->default(0);
            $table->integer('online_time')->default(0);
            $table->decimal('net_price', 10, 2)->default(0);
            $table->decimal('vat', 10, 2)->default(0);
            $table->decimal('price', 10, 2)->default(0);
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_services_history');
    }
}
