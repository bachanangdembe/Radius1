<?php

namespace App\Services;

class MikrotikApiService
{
    protected $socket;
    protected $host;
    protected $port;
    protected $username;
    protected $password;
    protected $timeout;

    public function __construct($host, $username, $password, $port = 8728, $timeout = 10)
    {
        $this->host = $host;
        $this->port = $port;
        $this->username = $username;
        $this->password = $password;
        $this->timeout = $timeout;
    }

    public static function fromNas($nas)
    {
        return new static(
            $nas->nasipaddress ?: $nas->nasname,
            $nas->apiusername,
            $nas->apipassword,
            8728,
            10
        );
    }

    public function connect()
    {
        $errno = null;
        $errstr = null;
        $this->socket = @fsockopen($this->host, $this->port, $errno, $errstr, $this->timeout);
        if (!$this->socket) {
            throw new \Exception("Cannot connect to {$this->host}:{$this->port} - $errstr ($errno)");
        }
        stream_set_timeout($this->socket, $this->timeout);
    }

    public function login()
    {
        $this->writeSentence('/login');
        $response = $this->readResponse();

        if (isset($response['done']['ret'])) {
            $challenge = $response['done']['ret'];
            $hash = md5(chr(0) . $this->password . pack('H*', $challenge));
            $this->writeSentence('/login', false, 'name=' . $this->username, 'response=00' . $hash);
        } else {
            $this->writeSentence('/login', false, 'name=' . $this->username, 'password=' . $this->password);
        }

        $response = $this->readResponse();
        if (!isset($response['done'])) {
            throw new \Exception('Mikrotik login failed: ' . json_encode($response));
        }
    }

    public function disconnectUser($userId)
    {
        $this->writeSentence('/ip/hotspot/active/print', '?user=' . $userId);
        $active = $this->readResponse();

        foreach ($active as $entry) {
            if (isset($entry['!re'])) {
                $this->writeSentence('/ip/hotspot/active/remove', '=.id=' . $entry['!re']['.id']);
                $this->readResponse();
            }
        }

        $this->writeSentence('/ppp/active/print', '?user=' . $userId);
        $pppActive = $this->readResponse();

        foreach ($pppActive as $entry) {
            if (isset($entry['!re'])) {
                $this->writeSentence('/ppp/active/remove', '=.id=' . $entry['!re']['.id']);
                $this->readResponse();
            }
        }
    }

    public function getActiveUsers()
    {
        $this->writeSentence('/ip/hotspot/active/print');
        $hotspot = $this->readResponse();

        $this->writeSentence('/ppp/active/print');
        $ppp = $this->readResponse();

        $users = [];

        foreach ($hotspot as $entry) {
            if (isset($entry['!re'])) {
                $users[] = array_merge(['type' => 'hotspot'], $entry['!re']);
            }
        }

        foreach ($ppp as $entry) {
            if (isset($entry['!re'])) {
                $users[] = array_merge(['type' => 'ppp'], $entry['!re']);
            }
        }

        return $users;
    }

    public function setBandwidth($user, $downloadKbps, $uploadKbps)
    {
        $rateLimit = ($uploadKbps > 0 ? $uploadKbps . 'k' : '0') . '/' . ($downloadKbps > 0 ? $downloadKbps . 'k' : '0');
        $this->writeSentence('/ppp/secret/set', '=.id=' . $user, '=profile=' . $rateLimit);
        return $this->readResponse();
    }

    public function setWifiSsid($interface, $ssid)
    {
        $this->writeSentence('/interface/wireless/set', '=.id=' . $interface, '=ssid=' . $ssid);
        return $this->readResponse();
    }

    public function setWifiPassword($interface, $password)
    {
        $this->writeSentence('/interface/wireless/security-profiles/set', '=.id=' . $interface, '=wpa2-pre-shared-key=' . $password);
        return $this->readResponse();
    }

    public function reboot()
    {
        $this->writeSentence('/system/reboot', '=yes');
        return $this->readResponse();
    }

    public function disconnect()
    {
        if ($this->socket) {
            $this->writeSentence('/quit');
            fclose($this->socket);
            $this->socket = null;
        }
    }

    protected function writeSentence()
    {
        $args = func_get_args();
        $tag = array_shift($args);

        $words = [];
        foreach ($args as $arg) {
            if ($arg !== false) {
                $words[] = $arg;
            }
        }

        $words[] = '';
        $cmd = '/' . $tag;
        array_unshift($words, $cmd);

        foreach ($words as $word) {
            $this->writeWord($word);
        }
    }

    protected function writeWord($word)
    {
        $len = strlen($word);
        if ($len < 0x80) {
            fwrite($this->socket, chr($len));
        } elseif ($len < 0x4000) {
            fwrite($this->socket, chr(($len >> 8) | 0x80) . chr($len & 0xFF));
        } elseif ($len < 0x200000) {
            fwrite($this->socket, chr(($len >> 16) | 0xC0) . chr(($len >> 8) & 0xFF) . chr($len & 0xFF));
        } else {
            fwrite($this->socket, chr(0xE0) . chr(($len >> 24) & 0xFF) . chr(($len >> 16) & 0xFF) . chr(($len >> 8) & 0xFF) . chr($len & 0xFF));
        }
        fwrite($this->socket, $word);
    }

    protected function readWord()
    {
        $byte = fread($this->socket, 1);
        if ($byte === false || $byte === '') {
            return null;
        }

        $ord = ord($byte);
        if ($ord < 0x80) {
            $len = $ord;
        } elseif ($ord < 0xC0) {
            $byte2 = ord(fread($this->socket, 1));
            $len = (($ord & 0x3F) << 8) + $byte2;
        } elseif ($ord < 0xE0) {
            $byte2 = ord(fread($this->socket, 1));
            $byte3 = ord(fread($this->socket, 1));
            $len = (($ord & 0x1F) << 16) + ($byte2 << 8) + $byte3;
        } else {
            $byte2 = ord(fread($this->socket, 1));
            $byte3 = ord(fread($this->socket, 1));
            $byte4 = ord(fread($this->socket, 1));
            $byte5 = ord(fread($this->socket, 1));
            $len = (($ord & 0x1F) << 24) + ($byte2 << 16) + ($byte3 << 8) + $byte4 + $byte5;
        }

        if ($len === 0) {
            return '';
        }

        return fread($this->socket, $len);
    }

    protected function readResponse()
    {
        $response = [];
        while (true) {
            $word = $this->readWord();
            if ($word === null) {
                break;
            }
            if ($word === '') {
                break;
            }
            if ($word === '!done' || $word === '!trap' || $word === '!fatal') {
                $entry = [];
                while (true) {
                    $attr = $this->readWord();
                    if ($attr === null || $attr === '') {
                        break;
                    }
                    if (strpos($attr, '=') !== false) {
                        list($key, $val) = explode('=', $attr, 2);
                        $entry[$key] = $val;
                    }
                }
                $response[] = [$word => $entry];
                if ($word === '!done' || $word === '!fatal') {
                    break;
                }
            } elseif ($word === '!re') {
                $entry = [];
                while (true) {
                    $attr = $this->readWord();
                    if ($attr === null || $attr === '') {
                        break;
                    }
                    if (strpos($attr, '=') !== false) {
                        list($key, $val) = explode('=', $attr, 2);
                        $entry[$key] = $val;
                    }
                }
                $response[] = ['!re' => $entry];
            }
        }

        if (count($response) === 1 && isset($response[0]['!trap'])) {
            throw new \Exception('Mikrotik API error: ' . ($response[0]['!trap']['message'] ?? 'Unknown error'));
        }

        return $response;
    }

    public function __destruct()
    {
        $this->disconnect();
    }
}
