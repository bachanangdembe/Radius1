<?php

namespace App\Services;

use App\Models\Setting;

class PaymentService
{
    protected $settings;

    public function __construct()
    {
        $this->settings = Setting::pluck('value', 'setting');
    }

    public function verifyKhalti($token, $amount)
    {
        $secretKey = $this->settings->get('payment_khalti_secret_key');

        $client = new \GuzzleHttp\Client();
        $response = $client->post('https://khalti.com/api/v2/payment/verify/', [
            'headers' => [
                'Authorization' => 'Key ' . $secretKey,
                'Content-Type' => 'application/json',
            ],
            'json' => [
                'token' => $token,
                'amount' => $amount,
            ],
        ]);

        $body = json_decode($response->getBody(), true);

        if (isset($body['state']['idx'])) {
            return [
                'success' => true,
                'transaction_id' => $body['idx'],
                'amount' => $body['amount'] / 100,
                'data' => $body,
            ];
        }

        return ['success' => false, 'message' => $body['detail'] ?? 'Verification failed'];
    }

    public function verifyESewa($referenceId, $totalAmount)
    {
        $merchantId = $this->settings->get('payment_esewa_merchant_id');
        $secretKey = $this->settings->get('payment_esewa_secret_key');

        $url = "https://esewa.com.np/epay/transrec";
        $params = [
            'amt' => $totalAmount,
            'scd' => $merchantId,
            'rid' => $referenceId,
            'pid' => $referenceId,
        ];

        $client = new \GuzzleHttp\Client();
        $response = $client->post($url, ['form_params' => $params]);
        $body = (string) $response->getBody();

        if (strpos($body, 'Success') !== false) {
            return [
                'success' => true,
                'transaction_id' => $referenceId,
                'amount' => $totalAmount,
            ];
        }

        return ['success' => false, 'message' => 'eSewa verification failed'];
    }

    public function verifyPayPal($orderId)
    {
        $clientId = $this->settings->get('payment_paypal_client_id');
        $secret = $this->settings->get('payment_paypal_secret');
        $mode = $this->settings->get('payment_paypal_mode', 'sandbox');

        $baseUrl = $mode === 'live' ? 'https://api.paypal.com' : 'https://api.sandbox.paypal.com';

        $client = new \GuzzleHttp\Client();

        $auth = $client->post("$baseUrl/v1/oauth2/token", [
            'auth' => [$clientId, $secret],
            'form_params' => ['grant_type' => 'client_credentials'],
        ]);
        $authBody = json_decode($auth->getBody(), true);
        $accessToken = $authBody['access_token'];

        $response = $client->get("$baseUrl/v2/checkout/orders/$orderId", [
            'headers' => ['Authorization' => "Bearer $accessToken"],
        ]);
        $order = json_decode($response->getBody(), true);

        if (($order['status'] ?? '') === 'COMPLETED') {
            $amount = 0;
            foreach ($order['purchase_units'] ?? [] as $unit) {
                $amount += (float) ($unit['amount']['value'] ?? 0);
            }
            return [
                'success' => true,
                'transaction_id' => $orderId,
                'amount' => $amount,
                'data' => $order,
            ];
        }

        return ['success' => false, 'message' => 'PayPal payment not completed'];
    }

    public function verifyStripe($sessionId)
    {
        $secretKey = $this->settings->get('payment_stripe_secret_key');

        $client = new \GuzzleHttp\Client();
        $response = $client->get("https://api.stripe.com/v1/checkout/sessions/$sessionId", [
            'headers' => ['Authorization' => "Bearer $secretKey"],
        ]);
        $session = json_decode($response->getBody(), true);

        if (($session['payment_status'] ?? '') === 'paid') {
            return [
                'success' => true,
                'transaction_id' => $session['payment_intent'],
                'amount' => $session['amount_total'] / 100,
                'data' => $session,
            ];
        }

        return ['success' => false, 'message' => 'Stripe payment not completed'];
    }

    public function isGatewayEnabled($gateway)
    {
        return $this->settings->get("payment_{$gateway}_enabled") === '1';
    }

    public function getGatewayConfig($gateway)
    {
        $prefix = "payment_{$gateway}_";
        $config = [];
        foreach ($this->settings as $name => $value) {
            if (strpos($name, $prefix) === 0) {
                $key = substr($name, strlen($prefix));
                $config[$key] = $value;
            }
        }
        return $config;
    }
}
