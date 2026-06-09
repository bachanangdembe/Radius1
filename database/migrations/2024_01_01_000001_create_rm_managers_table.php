<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmManagersTable extends Migration
{
    public function up()
    {
        Schema::create('rm_managers', function (Blueprint $table) {
            $table->string('managername', 32)->primary();
            $table->string('password', 255);
            $table->string('firstname', 64)->nullable();
            $table->string('lastname', 64)->nullable();
            $table->string('company', 128)->nullable();
            $table->string('email', 64)->nullable();
            $table->string('phone', 32)->nullable();
            $table->string('mobile', 32)->nullable();
            $table->text('address')->nullable();
            $table->string('city', 64)->nullable();
            $table->string('zip', 16)->nullable();
            $table->string('country', 64)->nullable();
            $table->string('state', 64)->nullable();
            $table->string('vatid', 32)->nullable();
            $table->decimal('balance', 10, 2)->default(0);
            $table->string('photo', 255)->nullable();
            $table->text('comment')->nullable();
            $table->boolean('enable')->default(true);
            $table->string('language', 16)->default('English');
            $table->boolean('list_users')->default(true);
            $table->boolean('register_users')->default(false);
            $table->boolean('edit_users')->default(false);
            $table->boolean('delete_users')->default(false);
            $table->boolean('access_invoices')->default(false);
            $table->boolean('access_all_invoices')->default(false);
            $table->boolean('edit_invoices')->default(false);
            $table->boolean('allow_negative_balance')->default(false);
            $table->boolean('list_managers')->default(false);
            $table->boolean('register_managers')->default(false);
            $table->boolean('edit_managers')->default(false);
            $table->boolean('delete_managers')->default(false);
            $table->boolean('list_online_users')->default(false);
            $table->boolean('disconnect_users')->default(false);
            $table->boolean('billing_functions')->default(false);
            $table->boolean('overall_traffic_report')->default(false);
            $table->boolean('card_system_ias')->default(false);
            $table->boolean('list_services')->default(false);
            $table->boolean('register_services')->default(false);
            $table->boolean('edit_services')->default(false);
            $table->boolean('delete_services')->default(false);
            $table->boolean('access_all_users')->default(false);
            $table->boolean('allow_discount_prices')->default(false);
            $table->boolean('edit_privileged_user_data')->default(false);
            $table->boolean('enable_canceling_invoices')->default(false);
            $table->boolean('maintain_aps')->default(false);
            $table->boolean('connection_report')->default(false);
            $table->boolean('accounting_summary')->default(false);
            $table->string('payment_type', 32)->default('cash');
            $table->rememberToken();
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_managers');
    }
}
