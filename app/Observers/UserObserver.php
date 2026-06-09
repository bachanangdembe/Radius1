<?php

namespace App\Observers;

use App\Models\User;
use App\Services\RadiusSyncService;

class UserObserver
{
    protected RadiusSyncService $radiusSync;

    public function __construct(RadiusSyncService $radiusSync)
    {
        $this->radiusSync = $radiusSync;
    }

    public function created(User $user): void
    {
        $this->radiusSync->syncUser($user);
    }

    public function updated(User $user): void
    {
        $this->radiusSync->syncUser($user);
    }

    public function deleted(User $user): void
    {
        $this->radiusSync->removeUser($user);
    }
}
