<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Setting;
use Illuminate\Http\Request;

class NotificationSettingController extends Controller
{
    public function index()
    {
        $settings = Setting::all()->pluck('value', 'setting');

        return view('admin.notification-settings.index', compact('settings'));
    }

    public function update(Request $request)
    {
        $validated = $request->validate([
            'mail_mailer'       => 'nullable|string|max:32',
            'mail_host'         => 'nullable|string|max:255',
            'mail_port'         => 'nullable|string|max:16',
            'mail_username'     => 'nullable|string|max:255',
            'mail_password'     => 'nullable|string|max:255',
            'mail_encryption'   => 'nullable|string|max:16',
            'mail_from_address' => 'nullable|string|max:255',
            'mail_from_name'    => 'nullable|string|max:255',
            'sms_api_url'       => 'nullable|string|max:255',
            'sms_api_key'       => 'nullable|string|max:255',
            'sms_sender_id'     => 'nullable|string|max:255',
            'sms_enabled'       => 'nullable|string|max:16',
        ]);

        foreach ($validated as $key => $value) {
            Setting::updateOrCreate(['setting' => $key], ['value' => $value ?? '']);
        }

        return redirect()->route('admin.notification-settings')
            ->with('success', 'Notification settings saved.');
    }
}
