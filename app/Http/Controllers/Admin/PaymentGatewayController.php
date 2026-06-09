<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Setting;
use Illuminate\Http\Request;

class PaymentGatewayController extends Controller
{
    protected $gateways = [
        'khalti' => [
            'label' => 'Khalti',
            'icon' => 'bi bi-credit-card',
            'fields' => [
                'payment_khalti_public_key' => ['label' => 'Public Key', 'type' => 'text'],
                'payment_khalti_secret_key' => ['label' => 'Secret Key', 'type' => 'password'],
                'payment_khalti_enabled' => ['label' => 'Enabled', 'type' => 'toggle'],
            ],
        ],
        'esewa' => [
            'label' => 'eSewa',
            'icon' => 'bi bi-shield-check',
            'fields' => [
                'payment_esewa_merchant_id' => ['label' => 'Merchant ID', 'type' => 'text'],
                'payment_esewa_secret_key' => ['label' => 'Secret Key', 'type' => 'password'],
                'payment_esewa_enabled' => ['label' => 'Enabled', 'type' => 'toggle'],
            ],
        ],
        'paypal' => [
            'label' => 'PayPal',
            'icon' => 'bi bi-paypal',
            'fields' => [
                'payment_paypal_client_id' => ['label' => 'Client ID', 'type' => 'text'],
                'payment_paypal_secret' => ['label' => 'Secret', 'type' => 'password'],
                'payment_paypal_mode' => ['label' => 'Mode', 'type' => 'select', 'options' => ['sandbox' => 'Sandbox', 'live' => 'Live']],
                'payment_paypal_enabled' => ['label' => 'Enabled', 'type' => 'toggle'],
            ],
        ],
        'stripe' => [
            'label' => 'Stripe',
            'icon' => 'bi bi-currency-dollar',
            'fields' => [
                'payment_stripe_publishable_key' => ['label' => 'Publishable Key', 'type' => 'text'],
                'payment_stripe_secret_key' => ['label' => 'Secret Key', 'type' => 'password'],
                'payment_stripe_webhook_secret' => ['label' => 'Webhook Secret', 'type' => 'password'],
                'payment_stripe_enabled' => ['label' => 'Enabled', 'type' => 'toggle'],
            ],
        ],
    ];

    public function index()
    {
        $allKeys = [];
        foreach ($this->gateways as $gateway) {
            $allKeys = array_merge($allKeys, array_keys($gateway['fields']));
        }

        $settings = Setting::whereIn('setting', $allKeys)->get()->keyBy('setting');

        foreach ($allKeys as $key) {
            if (!$settings->has($key)) {
                Setting::firstOrCreate(['setting' => $key], ['value' => '']);
                $settings[$key] = (object) ['value' => ''];
            }
        }

        return view('admin.payment-gateways.index', [
            'gateways' => $this->gateways,
            'settings' => $settings,
        ]);
    }

    public function update(Request $request)
    {
        $rules = [];
        foreach ($this->gateways as $gateway) {
            foreach ($gateway['fields'] as $key => $field) {
                if ($field['type'] === 'toggle') {
                    $rules[$key] = 'nullable|in:0,1';
                } elseif ($field['type'] === 'select' && isset($field['options'])) {
                    $rules[$key] = 'nullable|string|in:' . implode(',', array_keys($field['options']));
                } else {
                    $rules[$key] = 'nullable|string|max:255';
                }
            }
        }

        $validated = $request->validate($rules);

        foreach ($validated as $key => $value) {
            Setting::updateOrCreate(['setting' => $key], ['value' => $value ?? '']);
        }

        return redirect()->route('admin.payment-gateways')->with('success', 'Payment gateway settings saved.');
    }
}
