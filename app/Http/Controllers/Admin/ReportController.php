<?php
namespace App\Http\Controllers\Admin;
use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Radacct;
use App\Models\Syslog;
use App\Models\CtsConnection;
use App\Models\Postauth;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ReportController extends Controller
{
    public function traffic(Request $request)
    {
        $query = Radacct::select(
            'username', 
            DB::raw('SUM(acctinputoctets) as total_download'),
            DB::raw('SUM(acctoutputoctets) as total_upload'),
            DB::raw('SUM(acctsessiontime) as total_time'),
            DB::raw('COUNT(*) as session_count'),
            DB::raw('MAX(acctstarttime) as last_login')
        )->groupBy('username');

        if ($request->username) {
            $query->where('username', 'like', "%{$request->username}%");
        }
        if ($request->from) {
            $query->where('acctstarttime', '>=', $request->from);
        }
        if ($request->to) {
            $query->where('acctstarttime', '<=', $request->to);
        }

        $usage = $query->orderBy('total_download', 'desc')->paginate(20);
        return view('admin.reports.traffic', compact('usage'));
    }

    public function online()
    {
        $sessions = Radacct::whereNull('acctstoptime')
            ->orderBy('acctstarttime', 'desc')
            ->paginate(20);
        return view('admin.reports.online', compact('sessions'));
    }

    public function syslog(Request $request)
    {
        $query = Syslog::orderBy('timestamp', 'desc');
        if ($request->name) {
            $query->where('name', 'like', "%{$request->name}%");
        }
        $logs = $query->paginate(50);
        return view('admin.reports.syslog', compact('logs'));
    }

    public function postauth(Request $request)
    {
        $query = Postauth::orderBy('authdate', 'desc');
        if ($request->username) {
            $query->where('username', 'like', "%{$request->username}%");
        }
        if ($request->reply) {
            $query->where('reply', $request->reply);
        }
        $logs = $query->paginate(50);
        return view('admin.reports.postauth', compact('logs'));
    }

    public function connectionTracking(Request $request)
    {
        $query = CtsConnection::orderBy('timestamp', 'desc');
        if ($request->username) {
            $query->where('username', 'like', "%{$request->username}%");
        }
        $connections = $query->paginate(50);
        return view('admin.reports.connections', compact('connections'));
    }
}
