<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class AddEditMacAddressToRmManagers extends Migration
{
    public function up()
    {
        Schema::table('rm_managers', function (Blueprint $table) {
            $table->boolean('edit_mac_address')->default(false);
        });
    }

    public function down()
    {
        Schema::table('rm_managers', function (Blueprint $table) {
            $table->dropColumn('edit_mac_address');
        });
    }
}
