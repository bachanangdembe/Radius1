<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class AddManageOltsPermission extends Migration
{
    public function up()
    {
        Schema::table('rm_managers', function (Blueprint $table) {
            $table->boolean('manage_olts')->default(false);
        });
    }

    public function down()
    {
        Schema::table('rm_managers', function (Blueprint $table) {
            $table->dropColumn('manage_olts');
        });
    }
}
