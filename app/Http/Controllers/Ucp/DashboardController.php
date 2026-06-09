<?php
namespace App\Http\Controllers\Ucp;
use App\Http\Controllers\Controller;
use App\Models\Invoice;
use App\Models\Radacct;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function index()
    {
        $user = Auth::guard('radius-user')->user();

        $usage = Radacct::where('username', $user->username)
            ->select(
                DB::raw('SUM(acctinputoctets) as total_download'),
                DB::raw('SUM(acctoutputoctets) as total_upload'),
                DB::raw('SUM(acctsessiontime) as total_time'),
                DB::raw('COUNT(*) as total_sessions')
            )->first();

        $recentInvoices = Invoice::where('username', $user->username)
            ->orderBy('created_at', 'desc')->limit(5)->get();

        $lastSession = Radacct::where('username', $user->username)
            ->whereNotNull('acctstoptime')
            ->orderBy('acctstoptime', 'desc')->first();

        return view('ucp.dashboard', compact('user', 'usage', 'recentInvoices', 'lastSession'));
    }
}
