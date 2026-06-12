<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmInvoicesTable extends Migration
{
    public function up()
    {
        Schema::create('rm_invoices', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->string('inv_number', 64)->nullable();
            $table->dateTime('inv_date')->nullable();
            $table->string('username', 32)->nullable()->index();
            $table->string('managername', 32)->nullable()->index();
            $table->text('description')->nullable();
            $table->decimal('price_net', 10, 2)->default(0);
            $table->decimal('price_gross', 10, 2)->default(0);
            $table->decimal('vat', 10, 2)->default(0);
            $table->decimal('vat_percent', 5, 2)->default(0);
            $table->string('paymode', 32)->nullable();
            $table->dateTime('payment_completed_on')->nullable();
            $table->text('comment')->nullable();
            $table->bigInteger('dl_added')->nullable();
            $table->bigInteger('ul_added')->nullable();
            $table->bigInteger('total_added')->nullable();
            $table->integer('time_added')->nullable();
            $table->integer('days_added')->nullable();
            $table->bigInteger('new_dl_limit')->nullable();
            $table->bigInteger('new_ul_limit')->nullable();
            $table->bigInteger('new_total_limit')->nullable();
            $table->dateTime('new_expiration')->nullable();
            $table->integer('new_online_time')->nullable();
            $table->decimal('balance', 10, 2)->nullable();
            $table->string('gw_transaction_id', 128)->nullable();
            $table->string('fullname', 128)->nullable();
            $table->text('address')->nullable();
            $table->string('city', 64)->nullable();
            $table->string('zip', 16)->nullable();
            $table->string('country', 64)->nullable();
            $table->string('state', 64)->nullable();
            $table->string('inv_type', 32)->nullable();
            $table->boolean('paid')->default(false);
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_invoices');
    }
}
