<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\NotificationLog;
use App\Models\Setting;
use App\Mail\NotificationMail;
use Illuminate\Support\Facades\Mail;

class SendNotifications extends Command
{
    protected $signature = 'radius:send-notifications';
    protected $description = 'Send pending email/SMS notifications';

    public function handle()
    {
        $settings = Setting::all()->pluck('value', 'setting');
        $companyName = $settings->get('company_name', config('app.name', 'RadiusManager'));
        $sent = 0;
        $failed = 0;

        NotificationLog::where('status', 'pending')
            ->orderBy('created_at')
            ->chunk(50, function ($notifications) use ($settings, $companyName, &$sent, &$failed) {
                foreach ($notifications as $notification) {
                    try {
                        if ($notification->type === 'email') {
                            config([
                                'mail.mailers.smtp.host' => $settings->get('mail_host', config('mail.mailers.smtp.host')),
                                'mail.mailers.smtp.port' => $settings->get('mail_port', config('mail.mailers.smtp.port')),
                                'mail.mailers.smtp.username' => $settings->get('mail_username', config('mail.mailers.smtp.username')),
                                'mail.mailers.smtp.password' => $settings->get('mail_password', config('mail.mailers.smtp.password')),
                                'mail.mailers.smtp.encryption' => $settings->get('mail_encryption', config('mail.mailers.smtp.encryption')),
                                'mail.from.address' => $settings->get('mail_from_address', config('mail.from.address')),
                                'mail.from.name' => $settings->get('mail_from_name', config('mail.from.name')),
                            ]);

                            Mail::send(
                                new NotificationMail(
                                    $notification->subject ?? 'Notification',
                                    $notification->message,
                                    $companyName
                                )
                            );
                        } elseif ($notification->type === 'sms') {
                            $this->sendSms($notification, $settings);
                        }

                        $notification->status = 'sent';
                        $notification->sent_at = now();
                        $notification->save();
                        $sent++;
                    } catch (\Exception $e) {
                        $notification->status = 'failed';
                        $notification->save();
                        $failed++;
                        $this->error("Failed #{$notification->id}: {$e->getMessage()}");
                    }
                }
            });

        $this->info("Done. Sent: {$sent}, Failed: {$failed}");
    }

    protected function sendSms(NotificationLog $notification, $settings): void
    {
        $apiUrl = $settings->get('sms_api_url');
        $apiKey = $settings->get('sms_api_key');
        $senderId = $settings->get('sms_sender_id');

        if (!$apiUrl) {
            throw new \RuntimeException('SMS API URL not configured');
        }

        $payload = [
            'api_key' => $apiKey,
            'sender' => $senderId,
            'to' => $notification->recipient,
            'message' => $notification->message,
        ];

        $ch = curl_init($apiUrl);
        curl_setopt_array($ch, [
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => http_build_query($payload),
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => 15,
        ]);
        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);

        if ($httpCode !== 200) {
            throw new \RuntimeException("SMS API returned HTTP {$httpCode}: {$response}");
        }
    }
}
