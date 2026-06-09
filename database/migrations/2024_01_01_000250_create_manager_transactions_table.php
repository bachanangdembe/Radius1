<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateManagerTransactionsTable extends Migration
{
    public function up()
    {
        Schema::create('manager_transactions', function (Blueprint $table) {
            $table->bigIncrements('id');
            $table->string('managername', 32)->nullable()->index();
            $table->decimal('amount', 10, 2)->default(0);
            $table->string('payment_method', 32)->nullable();
            $table->string('status', 16)->default('pending');
            $table->string('receipt_path', 255)->nullable();
            $table->dateTime('transaction_date')->nullable();
            $table->dateTime('processed_date')->nullable();
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('manager_transactions');
    }
}
