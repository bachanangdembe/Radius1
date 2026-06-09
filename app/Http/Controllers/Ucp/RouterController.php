<?php

namespace App\Http\Controllers\Ucp;

use App\Http\Controllers\Controller;
use App\Models\Nas;
use App\Models\Radacct;
use App\Services\MikrotikApiService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class RouterController extends Controller
{
    protected function getUserNas()
    {
        $username = Auth::guard('radius-user')->user()->username;

        $active = Radacct::where('username', $username)
            ->whereNull('acctstoptime')
            ->orderBy('acctstarttime', 'desc')
            ->first();

        $nasIp = $active ? $active->nasipaddress : null;

        if (!$nasIp) {
            $last = Radacct::where('username', $username)
                ->orderBy('acctstarttime', 'desc')
                ->first();
            $nasIp = $last ? $last->nasipaddress : null;
        }

        if (!$nasIp) {
            return null;
        }

        $nas = Nas::where(function ($q) use ($nasIp) {
            $q->where('nasipaddress', $nasIp)->orWhere('nasname', $nasIp);
        })->where('enable_mtik_api', true)->first();

        return $nas;
    }

    public function index()
    {
        $nas = $this->getUserNas();
        return view('ucp.router', compact('nas'));
    }

    public function changeSsid(Request $request)
    {
        $request->validate(['ssid' => 'required|string|max:32']);
        $nas = $this->getUserNas();
        if (!$nas) {
            return back()->withErrors(['error' => __('messages.no_router_found')]);
        }
        try {
            $api = MikrotikApiService::fromNas($nas);
            $api->connect();
            $api->login();
            $api->setWifiSsid($nas->wifi_interface ?? 'wlan1', $request->ssid);
            $api->disconnect();
            return back()->with('success', __('messages.ssid_changed'));
        } catch (\Exception $e) {
            return back()->withErrors(['error' => $e->getMessage()]);
        }
    }

    public function changePassword(Request $request)
    {
        $request->validate(['wifi_password' => 'required|string|min:8|max:64']);
        $nas = $this->getUserNas();
        if (!$nas) {
            return back()->withErrors(['error' => __('messages.no_router_found')]);
        }
        try {
            $api = MikrotikApiService::fromNas($nas);
            $api->connect();
            $api->login();
            $api->setWifiPassword($nas->wifi_interface ?? 'wlan1', $request->wifi_password);
            $api->disconnect();
            return back()->with('success', __('messages.wifi_password_changed'));
        } catch (\Exception $e) {
            return back()->withErrors(['error' => $e->getMessage()]);
        }
    }

    public function reboot(Request $request)
    {
        $nas = $this->getUserNas();
        if (!$nas) {
            return back()->withErrors(['error' => __('messages.no_router_found')]);
        }
        try {
            $api = MikrotikApiService::fromNas($nas);
            $api->connect();
            $api->login();
            $api->reboot();
            $api->disconnect();
            return back()->with('success', __('messages.router_rebooting'));
        } catch (\Exception $e) {
            return back()->withErrors(['error' => $e->getMessage()]);
        }
    }
}
