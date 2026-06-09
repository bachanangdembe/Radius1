<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use App\Models\User;
use App\Observers\UserObserver;

class AppServiceProvider extends ServiceProvider
{
    public function register()
    {
        $this->app->singleton(\App\Services\RadiusSyncService::class);
    }

    public function boot()
    {
        User::observe(UserObserver::class);
    }
}
