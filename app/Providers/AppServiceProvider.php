<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use Illuminate\Pagination\Paginator;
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
        Paginator::useBootstrapFive();
        User::observe(UserObserver::class);
    }
}
