<?php
namespace App\Http\Controllers\Admin;
use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Manager;
use App\Models\Invoice;
use App\Models\Radacct;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function index()
    {
        $user = auth('manager')->user();
        $userQuery = User::query();
        $invoiceQuery = Invoice::query();
        if (!$user->access_all_users) {
            $userQuery->where('owner', $user->managername);
            $invoiceQuery->whereHas('user', function ($q) use ($user) {
                $q->where('owner', $user->managername);
            });
        }
        $stats = [
            'total_users' => (clone $userQuery)->count(),
            'enabled_users' => (clone $userQuery)->where('enableuser', true)->count(),
            'disabled_users' => (clone $userQuery)->where('enableuser', false)->count(),
            'expired_users' => (clone $userQuery)->where('expiration', '<', now())->count(),
            'online_users' => Radacct::whereNull('acctstoptime')->count(),
            'new_today' => (clone $userQuery)->whereDate('createdon', today())->count(),
            'total_invoices' => (clone $invoiceQuery)->count(),
            'unpaid_invoices' => (clone $invoiceQuery)->where('paid', false)->count(),
            'total_managers' => Manager::count(),
        ];

        $monthlyUsage = Radacct::select(
            DB::raw('DAY(acctstarttime) as day'),
            DB::raw('SUM(acctinputoctets) as download'),
            DB::raw('SUM(acctoutputoctets) as upload')
        )
            ->whereMonth('acctstarttime', now()->month)
            ->whereYear('acctstarttime', now()->year)
            ->groupBy('day')
            ->orderBy('day')
            ->get();

        return view('admin.dashboard', compact('stats', 'monthlyUsage'));
    }
}
