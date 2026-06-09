<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::table('rm_nas', function (Blueprint $table) {
            $table->string('wifi_interface', 64)->default('wlan1')->after('enable_mtik_api');
        });
    }

    public function down()
    {
        Schema::table('rm_nas', function (Blueprint $table) {
            $table->dropColumn('wifi_interface');
        });
    }
};
