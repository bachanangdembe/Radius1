<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;

class ImportLegacyUsers extends Command
{
    protected $signature = 'radius:import-legacy {file? : Path to the SQL file}';
    protected $description = 'Import users from legacy rm_users.sql dump into current system';

    public function handle()
    {
        $file = $this->argument('file') ?: database_path('rm_users.sql');

        if (!file_exists($file)) {
            $this->error("File not found: {$file}");
            return 1;
        }

        $sql = file_get_contents($file);
        preg_match_all("/INSERT INTO `rm_users`[^;]+;/i", $sql, $matches);

        if (empty($matches[0])) {
            $this->error('No INSERT statements found in the SQL file.');
            return 1;
        }

        $this->info('Parsing INSERT statements...');

        $inserted = 0;
        $skipped = 0;
        $errors = [];

        foreach ($matches[0] as $insertSql) {
            preg_match("/VALUES\s*(.+);/s", $insertSql, $valueMatch);
            if (!isset($valueMatch[1])) {
                $errors[] = 'Could not parse VALUES';
                continue;
            }

            $rows = $this->splitRows($valueMatch[1]);

            foreach ($rows as $rowStr) {
                $row = $this->parseValues($rowStr);
                if (count($row) < 56) {
                    $errors[] = 'Expected 56 cols, got ' . count($row) . ' near: ' . (isset($row[0]) ? substr($row[0], 0, 40) : 'unknown');
                    continue;
                }

                $username = $this->clean($row[0]);
                if (!$username) continue;

                if (DB::table('rm_users')->where('username', $username)->exists()) {
                    $this->warn("Skipping {$username} — already exists");
                    $skipped++;
                    continue;
                }

                $expiration = $this->cleanDate($row[22]);
                $createdon = $this->cleanDate($row[31]);
                $contractValid = $this->cleanDate($row[49]);
                $staticIp = $this->clean($row[26]) ?: $this->clean($row[25]);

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
                    'expiration' => $expiration,
                    'online_time_limit' => $this->parseOnlineTimeLimit($row[23]),
                    'service' => null,
                    'static_ip' => $staticIp,
                    'createdon' => $createdon ?? now(),
                    'acctype' => $this->parseAcctype((int)$row[32], (int)$row[21]),
                    'deposit' => $this->cleanFloat($row[33]),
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
                    'contract_valid_till' => $contractValid,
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
                    $this->line("Imported: {$username}");
                } catch (\Exception $e) {
                    $errors[] = "{$username}: " . $e->getMessage();
                }
            }
        }

        $this->newLine();
        $this->info("Done. Inserted: {$inserted}, Skipped: {$skipped}, Errors: " . count($errors));
        foreach ($errors as $err) {
            $this->error($err);
        }

        return 0;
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
                if ($ch === "'" && $i + 1 < $len && $valuesStr[$i + 1] === "'") {
                    $current .= "''";
                    $i++;
                } elseif ($ch === "'") {
                    $inString = false;
                    $current .= "'";
                } else {
                    $current .= $ch;
                }
            } else {
                if ($ch === "'") {
                    $inString = true;
                    $current .= "'";
                } elseif ($ch === '(') {
                    if ($depth > 0) $current .= '(';
                    $depth++;
                } elseif ($ch === ')') {
                    $depth--;
                    if ($depth > 0) {
                        $current .= ')';
                    } elseif ($depth === 0) {
                        $rows[] = $current;
                        $current = '';
                    }
                } elseif ($ch === ',' && $depth === 0) {
                    // skip — separator between rows
                } elseif ($depth > 0) {
                    $current .= $ch;
                }
                // skip whitespace and commas at depth 0 (between rows)
            }
        }
        return $rows;
    }

    protected function parseValues($rowStr)
    {
        $values = [];
        $current = '';
        $inString = false;
        $len = strlen($rowStr);

        for ($i = 0; $i < $len; $i++) {
            $ch = $rowStr[$i];
            if ($inString) {
                if ($ch === "'" && $i + 1 < $len && $rowStr[$i + 1] === "'") {
                    $current .= "'";
                    $i++;
                } elseif ($ch === "'") {
                    $inString = false;
                    $values[] = $current . "'";
                    $current = '';
                } else {
                    $current .= $ch;
                }
            } else {
                if ($ch === "'") {
                    $inString = true;
                    $current = "'";
                } elseif ($ch === ',') {
                    if (trim($current) !== '') {
                        $values[] = trim($current);
                    }
                    $current = '';
                } else {
                    $current .= $ch;
                }
            }
        }
        if (trim($current) !== '') {
            $values[] = trim($current);
        }
        return $values;
    }

    protected function clean($value)
    {
        if ($value === null) return null;
        $val = trim((string)$value, "' ");
        return $val === '' ? null : $val;
    }

    protected function cleanDate($value)
    {
        $val = trim((string)$value, "' ");
        if (!$val || $val === '0000-00-00' || $val === '0000-00-00 00:00:00') {
            return null;
        }
        try {
            return Carbon::parse($val)->format('Y-m-d');
        } catch (\Exception $e) {
            return null;
        }
    }

    protected function cleanFloat($value)
    {
        return (float)trim((string)$value, "' ");
    }

    protected function bytesToMb($value)
    {
        $bytes = (float)trim((string)$value, "' ");
        if ($bytes <= 0) return null;
        return (int)round($bytes / (1024 * 1024));
    }

    protected function parseOnlineTimeLimit($value)
    {
        $seconds = (int)trim((string)$value, "' ");
        if ($seconds <= 0) return null;
        $hours = (int)round($seconds / 3600);
        return $hours > 0 ? $hours : null;
    }

    protected function parseAcctype($acctype, $usemacauth)
    {
        if ($acctype > 0) return $acctype;
        if ($usemacauth) return 1;
        return 0;
    }
}
