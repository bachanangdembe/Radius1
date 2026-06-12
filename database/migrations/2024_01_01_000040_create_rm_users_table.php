<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmUsersTable extends Migration
{
    public function up()
    {
        Schema::create('rm_users', function (Blueprint $table) {
            $table->string('username', 32)->primary();
            $table->string('password', 64)->nullable();
            $table->boolean('enableuser')->default(true);
            $table->tinyInteger('acctype')->default(0);
            $table->dateTime('expiration')->nullable();
            $table->dateTime('createdon')->nullable();
            $table->string('owner', 32)->nullable()->index();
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
            $table->text('comment')->nullable();
            $table->string('static_ip', 45)->nullable();
            $table->string('mac', 17)->nullable();
            $table->string('maccm', 17)->nullable();
            $table->integer('simuse')->default(0);
            $table->decimal('deposit', 10, 2)->default(0);
            $table->string('service', 32)->nullable()->index();
            $table->string('contractid', 64)->nullable();
            $table->date('contract_valid_till')->nullable();
            $table->string('geolocation', 64)->nullable();
            $table->string('language', 16)->default('English');
            $table->boolean('invoice_alert')->default(false);
            $table->boolean('email_alert')->default(false);
            $table->boolean('sms_alert')->default(false);
            $table->text('flags')->nullable();
            $table->string('groupname', 32)->nullable()->index();
            $table->string('ippool', 32)->nullable();
            $table->string('ip_mode', 16)->nullable();
            $table->string('cm_ip_mode', 16)->nullable();
            $table->string('verification_code', 64)->nullable();
            $table->boolean('verified')->default(false);
            $table->string('callerid', 32)->nullable();
            $table->string('cpe_ip', 45)->nullable();
            $table->string('cm_ip', 45)->nullable();
            $table->string('cpe_mac', 17)->nullable();
            $table->bigInteger('total_limit')->nullable();
            $table->bigInteger('dl_limit')->nullable();
            $table->bigInteger('ul_limit')->nullable();
            $table->integer('online_time_limit')->nullable();
            $table->integer('dl_rate')->nullable();
            $table->integer('ul_rate')->nullable();
            $table->integer('burst_dl')->nullable();
            $table->integer('burst_ul')->nullable();
            $table->integer('burst_threshold_dl')->nullable();
            $table->integer('burst_threshold_ul')->nullable();
            $table->integer('burst_time_dl')->nullable();
            $table->integer('burst_time_ul')->nullable();
            $table->integer('priority')->default(0);
            $table->text('custom_radius_attrs')->nullable();
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_users');
    }
}
