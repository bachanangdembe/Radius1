<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmScheduledServicesTable extends Migration
{
    public function up()
    {
        Schema::create('rm_scheduled_services', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->string('username', 32)->nullable()->index();
            $table->string('old_service', 32)->nullable();
            $table->string('new_service', 32)->nullable();
            $table->dateTime('requested_on')->nullable();
            $table->string('requested_by', 32)->nullable();
            $table->dateTime('scheduled_to')->nullable();
            $table->string('status', 16)->default('pending');
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_scheduled_services');
    }
}
