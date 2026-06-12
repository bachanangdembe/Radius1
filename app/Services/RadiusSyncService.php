<?php

namespace App\Services;

use App\Models\User;
use App\Models\Radcheck;
use App\Models\Radreply;
use App\Models\Radusergroup;
use App\Models\Service;

class RadiusSyncService
{
    public function syncUser(User $user): void
    {
        $this->syncPassword($user);
        $this->syncDhcpMac($user);
        $this->syncGroup($user);
        $this->syncAttributes($user);
    }

    public function removeUser(User $user): void
    {
        Radcheck::where('username', $user->username)->delete();
        Radreply::where('username', $user->username)->delete();
        Radusergroup::where('username', $user->username)->delete();
        if ($user->mac) {
            Radcheck::where('username', $user->mac)->delete();
            Radreply::where('username', $user->mac)->delete();
            Radusergroup::where('username', $user->mac)->delete();
        }
    }

    protected function syncDhcpMac(User $user): void
    {
        // Clean up stale MAC radcheck entries (e.g. when acctype changed from DHCP)
        if ($user->getOriginal('mac') && $user->getOriginal('mac') !== $user->mac) {
            Radcheck::where('username', $user->getOriginal('mac'))->delete();
            Radreply::where('username', $user->getOriginal('mac'))->delete();
            Radusergroup::where('username', $user->getOriginal('mac'))->delete();
        }
        if ($user->getOriginal('acctype') == 8 && $user->getOriginal('mac') && (int)$user->acctype !== 8) {
            Radcheck::where('username', $user->getOriginal('mac'))->delete();
            Radreply::where('username', $user->getOriginal('mac'))->delete();
            Radusergroup::where('username', $user->getOriginal('mac'))->delete();
            return;
        }

        if (!((int)$user->acctype === 8 && $user->mac)) {
            return;
        }

        Radcheck::updateOrCreate(
            ['username' => $user->mac, 'attribute' => 'Cleartext-Password'],
            ['op' => ':=', 'value' => $user->mac]
        );
        Radcheck::updateOrCreate(
            ['username' => $user->mac, 'attribute' => 'Auth-Type'],
            ['op' => ':=', 'value' => $user->enableuser ? 'Accept' : 'Reject']
        );
    }

    protected function syncPassword(User $user): void
    {
        if ($user->password) {
            $pwHash = preg_match('/^[0-9a-f]{32}$/i', $user->password) ? $user->password : md5($user->password);
        } else {
            $pwHash = null;
        }

        if ($pwHash) {
            Radcheck::updateOrCreate(
                ['username' => $user->username, 'attribute' => 'MD5-Password'],
                ['op' => ':=', 'value' => $pwHash]
            );
        } else {
            Radcheck::where('username', $user->username)->where('attribute', 'MD5-Password')->delete();
        }

        Radcheck::updateOrCreate(
            ['username' => $user->username, 'attribute' => 'Auth-Type'],
            ['op' => ':=', 'value' => $user->enableuser ? 'Accept' : 'Reject']
        );
    }

    protected function syncGroup(User $user): void
    {
        Radusergroup::where('username', $user->username)->delete();

        if ($user->groupname) {
            Radusergroup::create([
                'username' => $user->username,
                'groupname' => $user->groupname,
                'priority' => 0,
            ]);
        }
    }

    protected function syncAttributes(User $user): void
    {
        $attrs = [];
        $service = $user->servicePlan()->first();

        $dlRate = $user->dl_rate ?? $service?->dl_rate;
        $ulRate = $user->ul_rate ?? $service?->ul_rate;
        $dlLimit = $user->dl_limit ?? $service?->dl_limit;
        $ulLimit = $user->ul_limit ?? $service?->ul_limit;
        $totalLimit = $user->total_limit ?? $service?->total_limit;
        $sessionTimeout = $user->online_time_limit ?? $service?->online_time_limit;

        if ($dlRate || $ulRate) {
            $rateLimit = '';
            if ($dlRate) $rateLimit .= $dlRate . 'M';
            $rateLimit .= '/';
            if ($ulRate) $rateLimit .= $ulRate . 'M';
            $attrs['Mikrotik-Rate-Limit'] = $rateLimit;
        }

        if ($totalLimit) {
            $attrs['ChilliSpot-Max-Total-Octets'] = (string)($totalLimit * 1024 * 1024);
        }
        if ($dlLimit) {
            $attrs['ChilliSpot-Max-Down-Octets'] = (string)($dlLimit * 1024 * 1024);
        }
        if ($ulLimit) {
            $attrs['ChilliSpot-Max-Up-Octets'] = (string)($ulLimit * 1024 * 1024);
        }
        if ($sessionTimeout) {
            $attrs['Session-Timeout'] = (string)($sessionTimeout * 3600);
        }
        if ($user->static_ip) {
            $attrs['Framed-IP-Address'] = $user->static_ip;
        }
        if ($user->ippool) {
            $attrs['Framed-Pool'] = $user->ippool;
        }
        if ($user->simuse > 0) {
            $simulCount = Radcheck::where('username', $user->username)
                ->where('attribute', 'Simultaneous-Use')->first();
            if ($simulCount) {
                $simulCount->update(['value' => (string)$user->simuse]);
            } else {
                Radcheck::create([
                    'username' => $user->username,
                    'attribute' => 'Simultaneous-Use',
                    'op' => ':=',
                    'value' => (string)$user->simuse,
                ]);
            }
        } else {
            Radcheck::where('username', $user->username)
                ->where('attribute', 'Simultaneous-Use')->delete();
        }
        if ($user->ip_mode === 'dhcp') {
            $attrs['Framed-IP-Netmask'] = '255.255.255.255';
        }

        Radreply::where('username', $user->username)->delete();

        foreach ($attrs as $attr => $value) {
            Radreply::create([
                'username' => $user->username,
                'attribute' => $attr,
                'op' => ':=',
                'value' => $value,
            ]);
        }
    }
}
