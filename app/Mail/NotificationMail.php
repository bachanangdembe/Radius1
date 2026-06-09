<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Queue\SerializesModels;

class NotificationMail extends Mailable
{
    use Queueable, SerializesModels;

    public $messageContent;
    public $companyName;

    public function __construct(string $subject, string $messageContent, string $companyName = 'RadiusManager')
    {
        $this->subject($subject);
        $this->messageContent = $messageContent;
        $this->companyName = $companyName;
    }

    public function build()
    {
        return $this->markdown('emails.notification');
    }
}
