<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Nas;
use App\Models\User;
use Illuminate\Http\Request;

class MikrotikController extends Controller
{
    public function disconnect(Request $request, $userId)
    {
        $request->validate(['nas_id' => 'required|string']);

        $nas = Nas::findOrFail($request->nas_id);
        if (!$nas->enable_mtik_api) {
            return back()->with('error', __('messages.api_disabled') . ': ' . $nas->nasname);
        }

        try {
            $api = \App\Services\MikrotikApiService::fromNas($nas);
            $api->connect();
            $api->login();
            $api->disconnectUser($userId);
            $api->disconnect();

            return back()->with('success', __('messages.operation_successful'));
        } catch (\Exception $e) {
            return back()->with('error', __('messages.error') . ': ' . $e->getMessage());
        }
    }

    public function disconnectOnline(Request $request)
    {
        $request->validate([
            'user' => 'required|string',
            'nas_id' => 'required|string',
        ]);

        $nas = Nas::findOrFail($request->nas_id);
        if (!$nas->enable_mtik_api) {
            return back()->with('error', __('messages.api_disabled') . ': ' . $nas->nasname);
        }

        try {
            $api = \App\Services\MikrotikApiService::fromNas($nas);
            $api->connect();
            $api->login();
            $api->disconnectUser($request->user);
            $api->disconnect();

            return back()->with('success', __('messages.operation_successful'));
        } catch (\Exception $e) {
            return back()->with('error', __('messages.error') . ': ' . $e->getMessage());
        }
    }
}
