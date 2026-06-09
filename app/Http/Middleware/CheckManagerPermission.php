<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class CheckManagerPermission
{
    protected array $permissionMap = [
        'manage_users'       => 'list_users',
        'manage_services'    => 'list_services',
        'manage_nas'         => 'list_users',
        'manage_ap'          => 'maintain_aps',
        'manage_cmts'        => 'list_users',
        'manage_ippools'     => 'list_users',
        'manage_usergroups'  => 'list_users',
        'manage_invoices'    => 'access_invoices',
        'manage_cards'       => 'card_system_ias',
        'manage_managers'    => 'list_managers',
        'manage_reports'     => 'overall_traffic_report',
    ];

    protected array $superAdminColumns = [
        'list_users', 'register_users', 'edit_users', 'delete_users',
        'access_invoices', 'edit_invoices', 'list_managers',
        'register_managers', 'edit_managers', 'delete_managers',
        'list_online_users', 'disconnect_users', 'billing_functions',
        'overall_traffic_report', 'card_system_ias', 'list_services',
        'register_services', 'edit_services', 'delete_services',
        'maintain_aps', 'connection_report', 'accounting_summary',
        'edit_mac_address',
    ];

    public function handle(Request $request, Closure $next, string $permission): Response
    {
        $manager = auth('manager')->user();

        if (! $manager) {
            return redirect()->route('admin.login');
        }

        // Superadmin bypass: user named 'admin' or has all superadmin permissions
        if ($manager->managername === 'admin' || $this->isSuperAdmin($manager)) {
            return $next($request);
        }

        $dbColumn = $this->permissionMap[$permission] ?? null;

        if ($dbColumn && ! $manager->{$dbColumn}) {
            return redirect()->back()->with('error', 'You do not have permission to perform this action.');
        }

        return $next($request);
    }

    protected function isSuperAdmin($manager): bool
    {
        foreach ($this->superAdminColumns as $col) {
            if (! $manager->{$col}) {
                return false;
            }
        }
        return true;
    }
}
