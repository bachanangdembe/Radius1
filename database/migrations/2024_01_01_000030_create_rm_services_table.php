<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateRmServicesTable extends Migration
{
    public function up()
    {
        Schema::create('rm_services', function (Blueprint $table) {
            $table->string('srvname', 32)->primary();
            $table->boolean('enable')->default(true);
            $table->tinyInteger('srctype')->default(0);
            $table->decimal('price_net', 10, 2);
            $table->decimal('price_gross', 10, 2);
            $table->decimal('vat', 5, 2);
            $table->bigInteger('dl_limit')->nullable();
            $table->bigInteger('ul_limit')->nullable();
            $table->bigInteger('total_limit')->nullable();
            $table->integer('expiration_limit')->nullable();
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
            $table->string('ippool', 32)->nullable();
            $table->boolean('add_mode_date')->default(false);
            $table->boolean('add_mode_traffic')->default(false);
            $table->boolean('add_mode_time')->default(false);
            $table->string('date_unit', 32)->nullable();
            $table->bigInteger('traffic_unit_dl')->nullable();
            $table->bigInteger('traffic_unit_ul')->nullable();
            $table->bigInteger('traffic_unit_total')->nullable();
            $table->integer('time_unit')->nullable();
            $table->decimal('min_amount', 10, 2)->nullable();
            $table->decimal('min_additional_amount', 10, 2)->nullable();
            $table->decimal('additional_price_net', 10, 2)->nullable();
            $table->decimal('additional_price_gross', 10, 2)->nullable();
            $table->boolean('reset_ctr')->default(false);
            $table->bigInteger('daily_dl_quota')->nullable();
            $table->bigInteger('daily_ul_quota')->nullable();
            $table->integer('daily_time_quota')->nullable();
            $table->bigInteger('daily_total_quota')->nullable();
            $table->string('cisco_policymap_dl', 64)->nullable();
            $table->string('cisco_policymap_ul', 64)->nullable();
            $table->integer('carry_over_mb')->nullable();
            $table->boolean('ignore_static_ip')->default(false);
            $table->boolean('generate_tftp_boot')->default(false);
            $table->boolean('advanced_cm_config')->default(false);
            $table->boolean('available_ucp')->default(true);
            $table->boolean('auto_renew')->default(false);
            $table->string('next_expired_service', 32)->nullable();
            $table->string('next_daily_service', 32)->nullable();
            $table->string('next_disabled_service', 32)->nullable();
            $table->text('allowed_nasses')->nullable();
            $table->text('available_for_managers')->nullable();
            $table->text('custom_radius_attrs')->nullable();
            $table->text('description')->nullable();
            $table->text('access_list_entry')->nullable();
            $table->timestamps();
        });
    }

    public function down()
    {
        Schema::dropIfExists('rm_services');
    }
}
