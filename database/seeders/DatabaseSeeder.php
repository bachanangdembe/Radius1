<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Manager;
use App\Models\Setting;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run()
    {
        Manager::create([
            'managername' => 'admin',
            'password' => Hash::make('admin123'),
            'firstname' => 'Super',
            'lastname' => 'Admin',
            'email' => 'admin@radius.local',
            'enable' => true,
            'list_users' => true,
            'register_users' => true,
            'edit_users' => true,
            'delete_users' => true,
            'access_invoices' => true,
            'access_all_invoices' => true,
            'edit_invoices' => true,
            'allow_negative_balance' => true,
            'list_managers' => true,
            'register_managers' => true,
            'edit_managers' => true,
            'delete_managers' => true,
            'list_online_users' => true,
            'disconnect_users' => true,
            'billing_functions' => true,
            'overall_traffic_report' => true,
            'card_system_ias' => true,
            'list_services' => true,
            'register_services' => true,
            'edit_services' => true,
            'delete_services' => true,
            'access_all_users' => true,
            'allow_discount_prices' => true,
            'edit_privileged_user_data' => true,
            'enable_canceling_invoices' => true,
            'maintain_aps' => true,
            'connection_report' => true,
            'accounting_summary' => true,
        ]);

        Setting::create(['setting' => 'company_name', 'value' => 'RadiusManager']);
        Setting::create(['setting' => 'currency', 'value' => 'USD']);
        Setting::create(['setting' => 'vat_percent', 'value' => '13']);
        Setting::create(['setting' => 'grace_period', 'value' => '3']);
        Setting::create(['setting' => 'language', 'value' => 'English']);
        Setting::create(['setting' => 'theme_color', 'value' => '#4f8ef7']);
        Setting::create(['setting' => 'bg_color', 'value' => '#1a1d23']);
        Setting::create(['setting' => 'sidebar_color', 'value' => '#22252b']);
        Setting::create(['setting' => 'card_color', 'value' => '#22252b']);
        Setting::create(['setting' => 'text_color', 'value' => '#e0e0e0']);
    }
}
