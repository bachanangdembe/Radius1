<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <link rel="icon" type="image/png" href="{{ asset('images/favicon.png') }}">
    <title>{{ config('app.name') }} - {{ __('messages.admin_panel') }}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <style>
        body {
            background: linear-gradient(135deg, #1e293b 0%, #334155 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: 'Times New Roman', Times, serif;
        }
        .login-card {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            width: 420px;
            padding: 2.5rem;
        }
        .login-card .brand {
            text-align: center;
            margin-bottom: 1.5rem;
        }
        .login-card .brand img {
            max-height: 90px;
        }
        .login-card .form-label {
            font-weight: 600;
            color: #374151;
        }
        .login-card .form-control {
            border-radius: 8px;
            padding: 0.6rem 1rem;
            border: 1px solid #d1d5db;
        }
        .login-card .form-control:focus {
            border-color: #1e293b;
            box-shadow: 0 0 0 0.2rem rgba(30, 41, 59, 0.15);
        }
        .login-card .btn-primary {
            background: #1e293b;
            border: none;
            border-radius: 8px;
            padding: 0.7rem;
            font-weight: 600;
            width: 100%;
        }
        .login-card .btn-primary:hover {
            background: #0f172a;
        }
        .login-card .form-check-input:checked {
            background-color: #1e293b;
            border-color: #1e293b;
        }
        .alert-danger {
            border-radius: 8px;
            font-size: 0.9rem;
        }
    </style>
</head>
<body>
    <div class="login-card">
        <div class="brand">
            <img src="{{ asset('images/logo.png') }}" alt="{{ __('messages.app_name') }}" height="90" width="165" class="mb-2">
        </div>
        <div class="text-center mb-3">
            <select class="form-select form-select-sm d-inline-block w-auto" onchange="window.location='/locale/'+this.value">
                <option value="en" {{ app()->getLocale() == 'en' ? 'selected' : '' }}>{{ __('messages.english') }}</option>
                <option value="ne" {{ app()->getLocale() == 'ne' ? 'selected' : '' }}>{{ __('messages.nepali') }}</option>
            </select>
        </div>

        @if ($errors->any())
            <div class="alert alert-danger">
                @foreach ($errors->all() as $error)
                    <div>{{ $error }}</div>
                @endforeach
            </div>
        @endif

        @if (session('status'))
            <div class="alert alert-success">
                {{ session('status') }}
            </div>
        @endif

        <form method="POST" action="{{ route('admin.login') }}">
            @csrf

            <div class="mb-3">
                <label for="managername" class="form-label">{{ __('messages.username') }}</label>
                <input id="managername" type="text" class="form-control @error('managername') is-invalid @enderror" name="managername" value="{{ old('managername') }}" required autofocus autocomplete="username">
                @error('managername')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>

            <div class="mb-3">
                <label for="password" class="form-label">{{ __('messages.password') }}</label>
                <input id="password" type="password" class="form-control @error('password') is-invalid @enderror" name="password" required autocomplete="current-password">
                @error('password')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>

            <div class="mb-3 form-check">
                <input type="checkbox" class="form-check-input" id="remember" name="remember">
                <label class="form-check-label" for="remember">{{ __('messages.remember_me') }}</label>
            </div>

            <button type="submit" class="btn btn-primary">
                <i class="bi bi-box-arrow-in-right me-2"></i>{{ __('messages.login') }}
            </button>
        </form>
    </div>
</body>
</html>
