<?php

namespace App\Providers;

use Illuminate\Auth\EloquentUserProvider;
use Illuminate\Contracts\Auth\Authenticatable;
use Illuminate\Support\Facades\Hash;

class RadiusUserProvider extends EloquentUserProvider
{
    public function validateCredentials(Authenticatable $user, array $credentials)
    {
        $plain = $credentials['password'];
        $hashed = $user->getAuthPassword();

        if (!$hashed) return false;

        if (strlen($hashed) === 60 && preg_match('/^\$2[ayb]\$/', $hashed)) {
            return Hash::check($plain, $hashed);
        }

        if (preg_match('/^[0-9a-f]{32}$/i', $hashed)) {
            return md5($plain) === $hashed;
        }

        return $hashed === $plain;
    }
}
