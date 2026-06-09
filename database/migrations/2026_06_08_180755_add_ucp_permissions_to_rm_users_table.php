<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::table('rm_users', function (Blueprint $table) {
            $table->boolean('edit_ucp_profile')->default(false)->after('sms_alert');
            $table->boolean('edit_ucp_password')->default(false)->after('edit_ucp_profile');
        });
    }

    public function down()
    {
        Schema::table('rm_users', function (Blueprint $table) {
            $table->dropColumn(['edit_ucp_profile', 'edit_ucp_password']);
        });
    }
};
