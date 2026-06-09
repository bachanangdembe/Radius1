<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <link rel="icon" type="image/png" href="{{ asset('images/favicon.png') }}">
    <title>{{ __('messages.sign_in') }} - {{ config('app.name', 'RadiusManager') }}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    <style>
        body {
            background: #f5f7fa;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            min-height: 100vh;
            display: flex;
            align-items: center;
        }
        .login-card {
            border: none;
            border-radius: 1rem;
            box-shadow: 0 4px 24px rgba(0,0,0,0.06);
        }
        .login-card .card-body {
            padding: 2.5rem;
        }
        .login-logo {
            font-size: 2.5rem;
            color: #1a73e8;
        }
        .btn-primary {
            background: #1a73e8;
            border-color: #1a73e8;
            padding: 0.6rem 1.5rem;
        }
        .btn-primary:hover {
            background: #1557b0;
            border-color: #1557b0;
        }
        .form-control:focus {
            border-color: #1a73e8;
            box-shadow: 0 0 0 0.2rem rgba(26,115,232,0.15);
        }
        .form-check-input:checked {
            background-color: #1a73e8;
            border-color: #1a73e8;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="row justify-content-center">
            <div class="col-md-5 col-lg-4">
                <div class="card login-card">
                    <div class="card-body">
                        <div class="text-center mb-1">
                            <img src="{{ asset('images/logo.png') }}" alt="{{ config('app.name') }}" height="60" width="150" class="mb-1">
                            <p class="text-muted small">{{ __('messages.sign_in_to_account') }}</p>
                        </div>
                        <form method="POST" action="{{ route('ucp.login') }}">
                            @csrf
                            <div class="mb-3">
                                <label for="username" class="form-label">{{ __('messages.username') }}</label>
                                <input type="text" id="username" name="username" class="form-control @error('username') is-invalid @enderror" value="{{ old('username') }}" required autofocus>
                                @error('username')
                                    <div class="invalid-feedback">{{ $message }}</div>
                                @enderror
                            </div>
                            <div class="mb-3">
                                <label for="password" class="form-label">{{ __('messages.password') }}</label>
                                <input type="password" id="password" name="password" class="form-control @error('username') is-invalid @enderror" required>
                            </div>
                            <div class="mb-3 form-check">
                                <input type="checkbox" id="remember" name="remember" class="form-check-input" value="1">
                                <label class="form-check-label" for="remember">{{ __('messages.remember_me') }}</label>
                            </div>
                            <button type="submit" class="btn btn-primary w-100">
                                <i class="fas fa-sign-in-alt me-2"></i>{{ __('messages.sign_in') }}
                            </button>
                        </form>
                    </div>
                </div>
                <p class="text-center text-muted small mt-3">
                    <a href="{{ route('ucp.forgot-password') }}" class="text-decoration-none">
                        <i class="fas fa-lock me-1"></i>{{ __('messages.forgot_password') }}
                    </a>
                </p>
            </div>
        </div>
    </div>
</body>
</html>
