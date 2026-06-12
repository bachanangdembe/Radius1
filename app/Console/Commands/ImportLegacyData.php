<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;

class ImportLegacyData extends Command
{
    protected $signature = 'radius:import-legacy-data
                            {--nas : Import NAS devices from database/nas.sql}
                            {--ippools : Import IP pools from database/rm_ippools.sql}
                            {--services : Import services from database/rm_services.sql}
                            {--users : Import users from database/rm_users.sql}
                            {--all : Import all legacy data}';

    protected $description = 'Import legacy data from SQL dump files';

    protected $serviceIdMap = [];

    public function handle()
    {
        $all = $this->option('all');
        $exit = 0;

        if ($all || $this->option('users')) {
            if ($this->importUsers() !== 0) $exit = 1;
        }
        if ($all || $this->option('nas')) {
            if ($this->importNas() !== 0) $exit = 1;
        }
        if ($all || $this->option('ippools')) {
            if ($this->importIpPools() !== 0) $exit = 1;
        }
        if ($all || $this->option('services')) {
            if ($this->importServices() !== 0) $exit = 1;
        }

        if (!$all && !$this->option('users') && !$this->option('nas') && !$this->option('ippools') && !$this->option('services')) {
            $this->error('Specify at least one flag: --nas, --ippools, --services, --users, or --all');
            return 1;
        }

        return $exit;
    }

    protected function importUsers()
    {
        $this->info('=== Importing Users ===');
        $file = database_path('rm_users.sql');
        if (!file_exists($file)) { $this->error("File not found: {$file}"); return 1; }

        $sql = file_get_contents($file);
        preg_match_all("/INSERT INTO `rm_users`[^;]+;/i", $sql, $matches);
        if (empty($matches[0])) { $this->error('No INSERT statements found.'); return 1; }

        $inserted = 0; $skipped = 0; $errors = [];

        foreach ($matches[0] as $insertSql) {
            preg_match("/VALUES\s*(.+);/s", $insertSql, $valueMatch);
            if (!isset($valueMatch[1])) continue;

            foreach ($this->splitRows($valueMatch[1]) as $rowStr) {
                $row = $this->parseRow($rowStr);
                if (count($row) < 56) { continue; }

                $username = $this->clean($row[0]);
                if (!$username) continue;
                if (DB::table('rm_users')->where('username', $username)->exists()) { $skipped++; continue; }

                $data = [
                    'username' => $username,
                    'password' => $this->clean($row[1]),
                    'enableuser' => (int)$row[3],
                    'firstname' => $this->clean($row[7]),
                    'lastname' => $this->clean($row[8]),
                    'company' => $this->clean($row[9]),
                    'phone' => $this->clean($row[10]),
                    'mobile' => $this->clean($row[11]),
                    'address' => $this->clean($row[12]),
                    'city' => $this->clean($row[13]),
                    'zip' => $this->clean($row[14]),
                    'country' => $this->clean($row[15]),
                    'state' => $this->clean($row[16]),
                    'comment' => $this->clean($row[17]),
                    'mac' => $this->clean($row[20]),
                    'expiration' => $this->cleanDate($row[22]),
                    'online_time_limit' => $this->secToHours($row[23]),
                    'service' => null,
                    'static_ip' => $this->clean($row[26]) ?: $this->clean($row[25]),
                    'createdon' => $this->cleanDate($row[31]) ?? now(),
                    'acctype' => $this->parseAcctype((int)$row[32], (int)$row[21]),
                    'deposit' => (float)trim((string)$row[33], "' "),
                    'owner' => $this->clean($row[36]),
                    'vatid' => $this->clean($row[37]),
                    'email' => $this->clean($row[38]),
                    'maccm' => $this->clean($row[39]),
                    'language' => $this->clean($row[54]) ?: 'English',
                    'email_alert' => (int)$row[52],
                    'sms_alert' => (int)$row[53],
                    'total_limit' => $this->bytesToMb($row[6]),
                    'dl_limit' => $this->bytesToMb($row[5]),
                    'ul_limit' => $this->bytesToMb($row[4]),
                    'verification_code' => $this->clean($row[42]),
                    'verified' => (int)$row[43],
                    'contractid' => $this->clean($row[48]),
                    'contract_valid_till' => $this->cleanDate($row[49]),
                    'simuse' => 1,
                ];

                try {
                    DB::transaction(function () use ($data, $username, &$inserted) {
                        DB::table('rm_users')->insert($data);
                        DB::table('radcheck')->insert([
                            ['username' => $username, 'attribute' => 'Cleartext-Password', 'op' => ':=', 'value' => $data['password']],
                            ['username' => $username, 'attribute' => 'Auth-Type', 'op' => ':=', 'value' => 'Accept'],
                        ]);
                        $inserted++;
                    });
                } catch (\Exception $e) {
                    $errors[] = "{$username}: " . $e->getMessage();
                }
            }
        }

        $this->line("Imported: {$inserted}, Skipped: {$skipped}, Errors: " . count($errors));
        foreach ($errors as $err) { $this->error($err); }
        return 0;
    }

    protected function importNas()
    {
        $this->info('=== Importing NAS Devices ===');
        $file = database_path('nas.sql');
        if (!file_exists($file)) { $this->error("File not found: {$file}"); return 1; }

        $sql = file_get_contents($file);
        preg_match("/INSERT INTO `nas`[^;]+;/i", $sql, $m);
        if (empty($m[0])) { $this->error('No INSERT found.'); return 1; }

        preg_match("/VALUES\s*(.+);/s", $m[0], $vm);
        $inserted = 0; $skipped = 0;

        foreach ($this->splitRows($vm[1]) as $rowStr) {
            $row = $this->parseRow($rowStr);
            if (count($row) < 12) continue;

            $nasname = $this->clean($row[1]);
            if (!$nasname) continue;
            if (DB::table('rm_nas')->where('nasname', $nasname)->exists()) { $this->warn("Skipping NAS {$nasname}"); $skipped++; continue; }

            $type = $this->clean($row[3]);
            if ($type === '0' || $type === '' || $type === null) $type = 'Mikrotik';

            DB::table('rm_nas')->insert([
                'nasname' => $nasname,
                'nasipaddress' => $nasname,
                'type' => $type,
                'secret' => $this->clean($row[5]),
                'description' => $this->clean($row[7]) ?: $this->clean($row[2]),
                'community' => $this->clean($row[6]),
                'apiusername' => $this->clean($row[10]),
                'apipassword' => $this->clean($row[11]),
                'enable_mtik_api' => min((int)$row[12], 1),
                'cisco_bandwidth' => (int)$row[9] ? 'enabled' : 'none',
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            $this->line("Imported NAS: {$nasname}");
            $inserted++;
        }
        $this->info("NAS: {$inserted} inserted, {$skipped} skipped");
        return 0;
    }

    protected function importIpPools()
    {
        $this->info('=== Importing IP Pools ===');
        $file = database_path('rm_ippools.sql');
        if (!file_exists($file)) { $this->error("File not found: {$file}"); return 1; }

        $sql = file_get_contents($file);
        preg_match("/INSERT INTO `rm_ippools`[^;]+;/i", $sql, $m);
        if (empty($m[0])) { $this->error('No INSERT found.'); return 1; }

        preg_match("/VALUES\s*(.+);/s", $m[0], $vm);
        $inserted = 0; $skipped = 0;

        $poolMap = $this->buildPoolIdMap();

        foreach ($this->splitRows($vm[1]) as $rowStr) {
            $row = $this->parseRow($rowStr);
            if (count($row) < 7) continue;

            $poolname = $this->clean($row[2]);
            if (!$poolname) continue;
            if (DB::table('rm_ippools')->where('poolname', $poolname)->exists()) { $this->warn("Skipping pool {$poolname}"); $skipped++; continue; }

            $nextPoolId = (int)$row[6];
            $nextPool = $nextPoolId > 0 ? ($poolMap[$nextPoolId] ?? null) : null;

            DB::table('rm_ippools')->insert([
                'poolname' => $poolname,
                'first_ip' => $this->clean($row[3]),
                'last_ip' => $this->clean($row[4]),
                'next_pool' => $nextPool,
                'description' => $this->clean($row[5]),
                'type' => 'RADIUS',
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            $this->line("Imported pool: {$poolname}");
            $inserted++;
        }
        $this->info("Pools: {$inserted} inserted, {$skipped} skipped");
        return 0;
    }

    protected function importServices()
    {
        $this->info('=== Importing Services ===');
        $file = database_path('rm_services.sql');
        if (!file_exists($file)) { $this->error("File not found: {$file}"); return 1; }

        $sql = file_get_contents($file);
        preg_match("/INSERT INTO `rm_services`[^;]+;/i", $sql, $m);
        if (empty($m[0])) { $this->error('No INSERT found.'); return 1; }

        preg_match("/VALUES\s*(.+);/s", $m[0], $vm);
        $inserted = 0; $skipped = 0;

        $srvIdMap = $this->buildServiceIdMap();

        foreach ($this->splitRows($vm[1]) as $rowStr) {
            $row = $this->parseRow($rowStr);
            if (count($row) < 66) continue;

            $srvname = $this->clean($row[1]);
            if (!$srvname) continue;
            if (DB::table('rm_services')->where('srvname', $srvname)->exists()) { $this->warn("Skipping service {$srvname}"); $skipped++; continue; }

            $unitPrice = (float)$this->raw($row[11]);
            $unitPriceTax = (float)$this->raw($row[37]);
            $vatPercent = $unitPrice > 0 && $unitPriceTax > 0 ? round($unitPriceTax / $unitPrice * 100, 2) : 0;

            $downrate = (int)$this->raw($row[3]);
            $uprate = (int)$this->raw($row[4]);
            $dlRate = $downrate > 0 ? (int)round($downrate / 1000) : null;
            $ulRate = $uprate > 0 ? (int)round($uprate / 1000) : null;

            $timebaseExp = (int)$this->raw($row[13]);
            $inittimeExp = (int)$this->raw($row[20]);
            $expirationLimit = $inittimeExp > 0 ? $inittimeExp : null;

            $nextSrv = (int)$this->raw($row[52]);
            $nextDaily = (int)$this->raw($row[53]);
            $nextDisabled = (int)$this->raw($row[54]);

            $data = [
                'srvname' => $srvname,
                'enable' => min((int)$this->raw($row[46]), 1),
                'srctype' => (int)$this->raw($row[25]),
                'price_net' => round($unitPrice - $unitPriceTax, 2),
                'price_gross' => round($unitPrice, 2),
                'vat' => $vatPercent,
                'dl_rate' => $dlRate,
                'ul_rate' => $ulRate,
                'dl_limit' => $this->bytesToMb($row[47]),
                'ul_limit' => $this->bytesToMb($row[48]),
                'total_limit' => $this->bytesToMb($row[49]),
                'expiration_limit' => $expirationLimit,
                'online_time_limit' => (int)$this->raw($row[50]) > 0 ? (int)$this->raw($row[50]) : null,
                'priority' => (int)$this->raw($row[51]),
                'burst_dl' => (int)$this->raw($row[40]) ?: null,
                'burst_ul' => (int)$this->raw($row[41]) ?: null,
                'burst_threshold_dl' => (int)$this->raw($row[42]) ?: null,
                'burst_threshold_ul' => (int)$this->raw($row[43]) ?: null,
                'burst_time_dl' => (int)$this->raw($row[44]) ?: null,
                'burst_time_ul' => (int)$this->raw($row[45]) ?: null,
                'ippool' => $this->clean($row[10]),
                'description' => $this->clean($row[2]),
                'min_amount' => (float)$this->raw($row[31]) ?: null,
                'min_additional_amount' => (float)$this->raw($row[32]) ?: null,
                'additional_price_net' => (float)$this->raw($row[12]) ?: null,
                'additional_price_gross' => (float)$this->raw($row[12]) ?: null,
                'reset_ctr' => min((int)$this->raw($row[33]), 1),
                'add_mode_date' => min((int)$this->raw($row[26]), 1),
                'add_mode_traffic' => min((int)$this->raw($row[28]), 1),
                'add_mode_time' => min((int)$this->raw($row[27]), 1),
                'time_unit' => (int)$this->raw($row[16]) ?: null,
                'daily_dl_quota' => $this->bytesToMb($row[47]),
                'daily_ul_quota' => $this->bytesToMb($row[48]),
                'daily_time_quota' => (int)$this->raw($row[50]),
                'daily_total_quota' => $this->bytesToMb($row[49]),
                'next_expired_service' => $nextSrv > 0 ? ($srvIdMap[$nextSrv] ?? null) : null,
                'next_daily_service' => $nextDaily > 0 ? ($srvIdMap[$nextDaily] ?? null) : null,
                'next_disabled_service' => $nextDisabled > 0 ? ($srvIdMap[$nextDisabled] ?? null) : null,
                'available_ucp' => min((int)$this->raw($row[55]), 1),
                'auto_renew' => min((int)$this->raw($row[56]), 1),
                'carry_over_mb' => (int)$this->raw($row[57]),
                'ignore_static_ip' => min((int)$this->raw($row[65]), 1),
                'generate_tftp_boot' => min((int)$this->raw($row[61]), 1),
                'advanced_cm_config' => min((int)$this->raw($row[63]), 1),
                'cisco_policymap_dl' => $this->clean($row[58]),
                'cisco_policymap_ul' => $this->clean($row[59]),
                'custom_radius_attrs' => $this->clean($row[60]),
                'created_at' => now(),
                'updated_at' => now(),
            ];

            DB::table('rm_services')->insert($data);
            $this->line("Imported service: {$srvname}");
            $inserted++;
        }

        $this->info("Services: {$inserted} inserted, {$skipped} skipped");
        return 0;
    }

    protected function raw($v)
    {
        return trim((string)$v, "' ");
    }

    protected function splitRows($valuesStr)
    {
        $rows = [];
        $current = '';
        $depth = 0;
        $inString = false;
        $len = strlen($valuesStr);
        for ($i = 0; $i < $len; $i++) {
            $ch = $valuesStr[$i];
            if ($inString) {
                if ($ch === "'" && $i + 1 < $len && $valuesStr[$i + 1] === "'") { $current .= "''"; $i++; }
                elseif ($ch === "'") { $inString = false; $current .= "'"; }
                else { $current .= $ch; }
            } else {
                if ($ch === "'") { $inString = true; $current .= "'"; }
                elseif ($ch === '(') { $depth++; if ($depth > 1) $current .= '('; }
                elseif ($ch === ')') { $depth--; if ($depth > 0) $current .= ')'; elseif ($depth === 0) { $rows[] = $current; $current = ''; } }
                elseif ($depth > 0) { $current .= $ch; }
            }
        }
        return $rows;
    }

    protected function parseRow($rowStr)
    {
        $values = []; $current = ''; $inString = false; $len = strlen($rowStr);
        for ($i = 0; $i < $len; $i++) {
            $ch = $rowStr[$i];
            if ($inString) {
                if ($ch === "'" && $i + 1 < $len && $rowStr[$i + 1] === "'") { $current .= "'"; $i++; }
                elseif ($ch === "'") { $inString = false; $values[] = $current . "'"; $current = ''; }
                else { $current .= $ch; }
            } else {
                if ($ch === "'") { $inString = true; $current = "'"; }
                elseif ($ch === ',') { if (trim($current) !== '') $values[] = trim($current); $current = ''; }
                else { $current .= $ch; }
            }
        }
        if (trim($current) !== '') $values[] = trim($current);
        return $values;
    }

    protected function clean($v)
    {
        if ($v === null) return null;
        $val = trim((string)$v, "' ");
        return $val === '' ? null : $val;
    }

    protected function cleanDate($v)
    {
        $val = trim((string)$v, "' ");
        if (!$val || $val === '0000-00-00' || $val === '0000-00-00 00:00:00') return null;
        try { return Carbon::parse($val)->format('Y-m-d'); } catch (\Exception $e) { return null; }
    }

    protected function bytesToMb($v)
    {
        $b = (float)trim((string)$v, "' ");
        if ($b <= 0) return null;
        return (int)round($b / (1024 * 1024));
    }

    protected function secToHours($v)
    {
        $sec = (int)trim((string)$v, "' ");
        if ($sec <= 0) return null;
        $h = (int)round($sec / 3600);
        return $h > 0 ? $h : null;
    }

    protected function parseAcctype($acctype, $usemacauth)
    {
        if ($acctype > 0) return $acctype;
        if ($usemacauth) return 1;
        return 0;
    }

    protected function buildPoolIdMap()
    {
        $map = [];
        $sql = file_get_contents(database_path('rm_ippools.sql'));
        preg_match("/INSERT INTO `rm_ippools`[^;]+;/i", $sql, $m);
        if (!empty($m[0])) {
            preg_match("/VALUES\s*(.+);/s", $m[0], $vm);
            foreach ($this->splitRows($vm[1]) as $rowStr) {
                $row = $this->parseRow($rowStr);
                if (count($row) >= 7) {
                    $map[(int)$row[0]] = $this->clean($row[2]);
                }
            }
        }
        return $map;
    }

    protected function buildServiceIdMap()
    {
        $map = [];
        $file = database_path('rm_services.sql');
        if (!file_exists($file)) return $map;
        $sql = file_get_contents($file);
        preg_match("/INSERT INTO `rm_services`[^;]+;/i", $sql, $m);
        if (!empty($m[0])) {
            preg_match("/VALUES\s*(.+);/s", $m[0], $vm);
            foreach ($this->splitRows($vm[1]) as $rowStr) {
                $row = $this->parseRow($rowStr);
                if (count($row) >= 2) {
                    $map[(int)$row[0]] = $this->clean($row[1]);
                }
            }
        }
        return $map;
    }
}
