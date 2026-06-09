<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ __('messages.bulk_print_title', ['series' => $series->series]) }}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <style>
        @page { margin: 20px; }
        body {
            margin: 0;
            padding: 20px;
            background: #fff;
            font-family: 'Courier New', monospace;
        }
        .print-container {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(420px, 1fr));
            gap: 24px;
            justify-items: center;
        }
        .credit-card {
            width: 420px;
            height: 260px;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
            border-radius: 18px;
            padding: 24px 28px;
            position: relative;
            box-shadow: 0 8px 24px rgba(0,0,0,0.15);
            color: #fff;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            page-break-inside: avoid;
            break-inside: avoid;
        }
        .card-top {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
        }
        .card-logo {
            height: 36px;
            width: auto;
        }
        .card-chip {
            width: 48px;
            height: 36px;
            background: linear-gradient(135deg, #d4af37, #f0d060);
            border-radius: 6px;
            position: relative;
            opacity: 0.9;
        }
        .card-chip::after {
            content: '';
            position: absolute;
            left: 10px;
            top: 8px;
            width: 28px;
            height: 20px;
            border: 1.5px solid #b8962e;
            border-radius: 3px;
        }
        .card-number {
            font-size: 22px;
            letter-spacing: 3px;
            word-spacing: 8px;
            font-family: 'Courier New', monospace;
            text-shadow: 0 1px 2px rgba(0,0,0,0.3);
        }
        .card-details {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
        }
        .card-field label {
            font-size: 9px;
            text-transform: uppercase;
            letter-spacing: 1.5px;
            color: rgba(255,255,255,0.6);
            display: block;
            margin-bottom: 2px;
        }
        .card-field .value {
            font-size: 16px;
            font-family: 'Courier New', monospace;
            color: #fff;
        }
        .card-field .value.small {
            font-size: 13px;
        }
        .card-bottom {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 10px;
            color: rgba(255,255,255,0.5);
        }
        .card-badge {
            background: rgba(255,255,255,0.15);
            padding: 2px 10px;
            border-radius: 10px;
            font-size: 11px;
            letter-spacing: 0.5px;
        }
        .no-print {
            text-align: center;
            margin-bottom: 24px;
        }
        .series-info {
            text-align: center;
            margin-bottom: 24px;
            color: #666;
            font-size: 14px;
        }
        @media print {
            .no-print, .series-info { display: none; }
            body { padding: 0; }
            .credit-card { box-shadow: none; border: 1px solid #ccc; }
        }
    </style>
</head>
<body>
    <div class="no-print">
        <button onclick="window.print()" class="btn btn-primary"><i class="bi bi-printer"></i> Print All ({{ $series->refillCards->count() }} cards)</button>
        <button onclick="window.close()" class="btn btn-secondary">Close</button>
    </div>
    <div class="series-info">
        <strong>{{ $series->series }}</strong> &mdash; {{ $series->quantity }} {{ __('messages.cards') }} &mdash; {{ number_format($series->gross_value, 2) }} {{ __('messages.each') }}
    </div>
    <div class="print-container">
        @foreach($series->refillCards as $card)
            <div class="credit-card">
                <div class="card-top">
                    <div>
                        <img src="{{ asset('images/logo.png') }}" alt="Logo" class="card-logo" onerror="this.style.display='none'">
                    </div>
                    <div class="card-chip"></div>
                </div>
                <div class="card-number">{{ chunk_split($card->pin, 4, ' ') }}</div>
                <div class="card-details">
                    <div class="card-field">
                        <label>{{ __('messages.card_password') }}</label>
                        <div class="value">{{ $card->password }}</div>
                    </div>
                    <div class="card-field">
                        <label>{{ __('messages.card_value') }}</label>
                        <div class="value">{{ number_format($card->gross_value, 2) }}</div>
                    </div>
                    <div class="card-field">
                        <label>{{ __('messages.card_validity') }}</label>
                        <div class="value small">{{ $card->valid_till ?? __('messages.unlimited') }}</div>
                    </div>
                    <div class="card-field">
                        <label>{{ __('messages.card_service') }}</label>
                        <div class="value small">{{ $card->servicename ?? '-' }}</div>
                    </div>
                </div>
                <div class="card-bottom">
                    <span>{{ __('messages.powered_by') }} {{ $companyName ?? config('app.name') }}</span>
                    <span class="card-badge">{{ $card->status == 'active' ? __('messages.active') : strtoupper($card->status) }}</span>
                </div>
            </div>
        @endforeach
    </div>
</body>
</html>