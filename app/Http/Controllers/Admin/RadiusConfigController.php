<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Radcheck;
use App\Models\Radreply;
use App\Models\Radusergroup;
use App\Models\Radacct;
use Illuminate\Http\Request;

class RadiusConfigController extends Controller
{
    public function index()
    {
        $stats = [
            'radcheck_count' => Radcheck::count(),
            'radreply_count' => Radreply::count(),
            'radusergroup_count' => Radusergroup::count(),
            'active_sessions' => Radacct::whereNull('acctstoptime')->count(),
            'total_acct' => Radacct::count(),
        ];

        $configDir = resource_path('radius-config');
        $sqlConfig = file_get_contents($configDir . '/sql.conf');
        $dialupConfig = file_get_contents($configDir . '/sql/radiusmanager-dialup.conf');

        return view('admin.radius.index', compact('stats', 'sqlConfig', 'dialupConfig'));
    }
}
