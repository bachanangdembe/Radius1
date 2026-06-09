<x-mail::message>
# {{ $companyName }}

{{ $messageContent }}

<x-mail::button :url="config('app.url')">
Login
</x-mail::button>

Thanks,<br>
{{ $companyName }}
</x-mail::message>
