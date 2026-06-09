<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

class CreateRadiusCleanupProcedure extends Migration
{
    public function up()
    {
        DB::unprepared('
            CREATE PROCEDURE radius_cleanup_stale_users()
            BEGIN
                DELETE rc FROM radcheck rc
                LEFT JOIN rm_users u ON rc.username = u.username
                WHERE u.username IS NULL;

                DELETE rr FROM radreply rr
                LEFT JOIN rm_users u ON rr.username = u.username
                WHERE u.username IS NULL;

                DELETE rug FROM radusergroup rug
                LEFT JOIN rm_users u ON rug.username = u.username
                WHERE u.username IS NULL;
            END
        ');
    }

    public function down()
    {
        DB::unprepared('DROP PROCEDURE IF EXISTS radius_cleanup_stale_users');
    }
}
