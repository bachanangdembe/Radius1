<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Service;
use App\Models\UserGroup;
use App\Models\Manager;
use App\Models\Radacct;
use App\Models\Setting;
use App\Models\Invoice;
use App\Models\ManagerTransaction;
use App\Models\ScheduledService;
use App\Services\RadiusSyncService;
use Illuminate\Http\Request;

class UserController extends Controller
{
    public function index(Request $request)
    {
        $query = User::query()->withCount(['radaccts as online_count' => function ($q) {
            $q->whereNull('acctstoptime');
        }]);
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('username', 'like', "%{$request->search}%")
                  ->orWhere('firstname', 'like', "%{$request->search}%")
                  ->orWhere('lastname', 'like', "%{$request->search}%")
                  ->orWhere('email', 'like', "%{$request->search}%")
                  ->orWhere('mobile', 'like', "%{$request->search}%");
            });
        }
        if ($request->acctype !== null && $request->acctype !== '') {
            $query->where('acctype', $request->acctype);
        }
        if ($request->service) {
            $query->where('service', $request->service);
        }
        if ($request->owner) {
            $query->where('owner', $request->owner);
        } elseif (!auth('manager')->user()->access_all_users) {
            $query->where('owner', auth('manager')->user()->managername);
        }
        if ($request->status === 'disabled') {
            $query->where('enableuser', false);
        }
        if ($request->status === 'expired') {
            $query->where('expiration', '<', now());
        }
        $sort = in_array($request->sort, ['username', 'firstname', 'owner', 'createdon', 'expiration']) ? $request->sort : 'createdon';
        $dir = $request->dir === 'asc' ? 'asc' : 'desc';
        $users = $query->orderBy($sort, $dir)->paginate(20)->withQueryString();
        $services = Service::orderBy('srvname')->get();
        $managers = Manager::orderBy('managername')->get();
        return view('admin.users.index', compact('users', 'services', 'managers'));
    }

    public function create()
    {
        $services = Service::where('enable', true)->orderBy('srvname')->get();
        $groups = UserGroup::orderBy('groupname')->get();
        $managers = Manager::where('enable', true)->orderBy('managername')->get();
        return view('admin.users.create', compact('services', 'groups', 'managers'));
    }

    public function store(Request $request, RadiusSyncService $radiusSync)
    {
        $validated = $request->validate([
            'username' => 'required|string|max:32|unique:rm_users,username',
            'password' => 'nullable|string|max:64|confirmed',
            'firstname' => 'nullable|string|max:64',
            'lastname' => 'nullable|string|max:64',
            'email' => 'nullable|email|max:64',
            'phone' => 'nullable|string|max:32',
            'mobile' => 'nullable|string|max:32',
            'service' => 'nullable|string|max:32',
            'groupname' => 'nullable|string|max:32',
            'owner' => 'nullable|string|max:32',
            'acctype' => 'nullable|integer|in:0,1,2,3,4,5,6,7,8',
            'enableuser' => 'boolean',
            'invoice_alert' => 'boolean',
            'email_alert' => 'boolean',
            'sms_alert' => 'boolean',
            'edit_ucp_profile' => 'boolean',
            'edit_ucp_password' => 'boolean',
            'deposit' => 'nullable|numeric',
            'expiration' => 'nullable|date',
            'simuse' => 'nullable|integer|min:0',
            'mac' => 'nullable|string|regex:/^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$/|unique:rm_users,mac',
            'static_ip' => 'nullable|ip',
            'ippool' => 'nullable|string|max:32',
            'ip_mode' => 'nullable|string|in:dhcp,pppoe,hotspot',
        ]);

        if ($validated['acctype'] == 8 && empty($validated['mac'])) {
            return back()->withErrors(['mac' => __('messages.mac_required_for_dhcp')])->withInput();
        }

        if (auth('manager')->user()->username !== 'admin' && !auth('manager')->user()->access_all_users) {
            $validated['owner'] = auth('manager')->user()->managername;
        }
        if (!auth('manager')->user()->list_services) {
            unset($validated['expiration'], $validated['deposit'], $validated['static_ip']);
        }
        $validated['createdon'] = now();
        if (!isset($validated['simuse'])) {
            $validated['simuse'] = 1;
        }
        if (!isset($validated['expiration'])) {
            $validated['expiration'] = now();
        }
        $user = User::create($validated);
        $radiusSync->syncUser($user);
        return redirect()->route('admin.users.index')->with('success', "User {$user->username} created.");
    }

    public function show($id)
    {
        $user = User::findOrFail($id);
        $invoices = $user->invoices()->orderBy('created_at', 'desc')->take(20)->get();
        $radaccts = $user->radaccts()->orderBy('radacctid', 'desc')->take(20)->get();
        $manager = auth('manager')->user();
        $services = Service::where('enable', true)
            ->where(function ($q) use ($manager) {
                if ($manager->username !== 'admin' && !$manager->access_all_users) {
                    $q->where('available_for_managers', 'like', "%{$manager->managername}%");
                }
            })
            ->orderBy('srvname')->get();
        return view('admin.users.show', compact('user', 'invoices', 'radaccts', 'services'));
    }

    public function edit($id)
    {
        $user = User::findOrFail($id);
        $services = Service::where('enable', true)->orderBy('srvname')->get();
        $groups = UserGroup::orderBy('groupname')->get();
        $managers = Manager::where('enable', true)->orderBy('managername')->get();
        return view('admin.users.edit', compact('user', 'services', 'groups', 'managers'));
    }

    public function update(Request $request, $id, RadiusSyncService $radiusSync)
    {
        $user = User::findOrFail($id);
        $validated = $request->validate([
            'password' => 'nullable|string|max:64|confirmed',
            'firstname' => 'nullable|string|max:64',
            'lastname' => 'nullable|string|max:64',
            'email' => 'nullable|email|max:64',
            'phone' => 'nullable|string|max:32',
            'mobile' => 'nullable|string|max:32',
            'service' => 'nullable|string|max:32',
            'groupname' => 'nullable|string|max:32',
            'owner' => 'nullable|string|max:32',
            'acctype' => 'nullable|integer|in:0,1,2,3,4,5,6,7,8',
            'enableuser' => 'boolean',
            'invoice_alert' => 'boolean',
            'email_alert' => 'boolean',
            'sms_alert' => 'boolean',
            'edit_ucp_profile' => 'boolean',
            'edit_ucp_password' => 'boolean',
            'deposit' => 'nullable|numeric',
            'expiration' => 'nullable|date',
            'simuse' => 'nullable|integer|min:0',
            'mac' => 'nullable|string|regex:/^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$/|unique:rm_users,mac,' . $user->username . ',username',
            'static_ip' => 'nullable|ip',
            'ippool' => 'nullable|string|max:32',
            'ip_mode' => 'nullable|string|in:dhcp,pppoe,hotspot',
        ]);

        if ($validated['acctype'] == 8 && empty($validated['mac'])) {
            return back()->withErrors(['mac' => __('messages.mac_required_for_dhcp')])->withInput();
        }

        if (empty($validated['password'])) {
            unset($validated['password']);
        }
        if (auth('manager')->user()->username !== 'admin' && !auth('manager')->user()->access_all_users) {
            unset($validated['owner']);
        }
        if (!auth('manager')->user()->edit_privileged_user_data) {
            unset($validated['service'], $validated['groupname'], $validated['expiration'], $validated['deposit']);
            unset($validated['static_ip'], $validated['online_time_limit'], $validated['simuse']);
            unset($validated['dl_rate'], $validated['ul_rate']);
        }
        if (!auth('manager')->user()->edit_mac_address) {
            unset($validated['mac']);
        }
        $user->update($validated);
        $radiusSync->syncUser($user);
        return redirect()->route('admin.users.index')->with('success', "User {$user->username} updated.");
    }

    public function changeService(Request $request, $id)
    {
        $user = User::findOrFail($id);
        $manager = auth('manager')->user();
        if ($manager->username !== 'admin' && !$manager->access_all_users) {
            if ($user->owner !== $manager->managername) {
                return back()->with('error', 'You can only change service for your own users.');
            }
        }
        $request->validate(['service' => 'required|string|max:32']);
        $service = Service::where('srvname', $request->service)->where('enable', true)->first();
        if (!$service) {
            return back()->with('error', 'Invalid or disabled service.');
        }
        if ($service->srvname === $user->service) {
            return back()->with('error', 'User already has this service.');
        }
        if ($manager->username !== 'admin' && !$manager->access_all_users) {
            $available = explode(',', $service->available_for_managers ?? '');
            $available = array_map('trim', $available);
            if (!in_array($manager->managername, $available)) {
                return back()->with('error', 'This service is not available to you.');
            }
        }
        ScheduledService::create([
            'username' => $user->username,
            'old_service' => $user->service,
            'new_service' => $service->srvname,
            'requested_on' => now(),
            'requested_by' => $manager->managername,
            'scheduled_to' => $user->expiration ?? now(),
            'status' => 'pending',
        ]);
        return back()->with('success', "Service change to {$service->srvname} scheduled for {$user->username}. It will apply after the current service expires.");
    }

    public function grace(Request $request, $id, RadiusSyncService $radiusSync)
    {
        $user = User::findOrFail($id);

        if ($user->graced_at) {
            return redirect()->route('admin.users.edit', $user->username)
                ->with('error', "{$user->username} already has a grace period applied. Topup required before applying grace again.");
        }
        $graceDays = (int) Setting::where('setting', 'grace_period')->value('value');
        $user->expiration = now()->addDays($graceDays);
        $user->enableuser = true;
        $user->graced_at = now();
        $comment = trim($request->input('grace_comment', ''));
        if ($comment) {
            $user->comment = $user->comment
                ? $user->comment . "\n[Grace] " . $comment
                : "[Grace] " . $comment;
        }
        $user->save();
        $radiusSync->syncUser($user);
        return redirect()->route('admin.users.edit', $user->username)
            ->with('success', "Grace period of {$graceDays} days applied to {$user->username}.");
    }

    public function topup(Request $request, $id, RadiusSyncService $radiusSync)
    {
        $user = User::findOrFail($id);
        $amount = (float) $request->input('amount', 0);
        if ($amount <= 0) {
            return back()->with('error', 'Invalid topup amount.');
        }
        $manager = auth('manager')->user();
        $isSuperadmin = $manager->username === 'admin' || $manager->access_all_users;
        if (!$isSuperadmin) {
            if (($manager->balance ?? 0) < $amount) {
                return back()->with('error', 'Insufficient balance. Your balance: ' . number_format($manager->balance ?? 0, 2));
            }
            $manager->decrement('balance', $amount);
            ManagerTransaction::create([
                'managername' => $manager->managername,
                'amount' => -$amount,
                'transaction_date' => now(),
            ]);
        }
        $service = $user->servicePlan;
        $extendDays = 0;
        if ($service && $service->expiration_limit > 0 && $service->price_gross > 0) {
            $planDays = (int)$service->expiration_limit * 30;
            $dailyRate = $service->price_gross / $planDays;
            $extendDays = (int)floor($amount / $dailyRate);
        }
        $base = $user->expiration && $user->expiration > now() ? $user->expiration : now();
        if ($user->graced_at) {
            $graceDays = (int) Setting::where('setting', 'grace_period')->value('value');
            $user->graced_at = null;
        } else {
            $graceDays = 0;
        }
        if ($extendDays > 0) {
            $user->expiration = $base->copy()->addDays($extendDays)->setTime((int)now()->format('H'), (int)now()->format('i'), (int)now()->format('s'));
        }
        if ($extendDays > 0 || ($service && $service->expiration_limit > 0)) {
            $user->enableuser = true;
        }
        $user->deposit = 0;
        $user->save();
        $radiusSync->syncUser($user);
        $vatPercent = $service ? (float)($service->vat ?? 0) : 0;
        $serviceName = $service ? $service->srvname : 'N/A';
        $netAmount = $vatPercent > 0 ? round($amount / (1 + ($vatPercent / 100)), 2) : $amount;
        $vatAmount = $amount - $netAmount;
        $invNumber = 'INV-' . date('Ymd') . '-' . str_pad(mt_rand(1, 9999), 4, '0', STR_PAD_LEFT);
        $invoice = Invoice::create([
            'inv_number' => $invNumber,
            'inv_date' => now(),
            'username' => $user->username,
            'managername' => $manager->managername,
            'description' => "Topup - {$serviceName}",
            'price_net' => $netAmount,
            'price_gross' => $amount,
            'vat' => $vatAmount,
            'vat_percent' => $vatPercent,
            'paymode' => 'topup',
            'inv_type' => 'Topup',
            'payment_completed_on' => now(),
            'paid' => true,
            'new_expiration' => $user->expiration ? $user->expiration : null,
            'days_added' => $extendDays,
            'fullname' => trim(($user->firstname ?? '') . ' ' . ($user->lastname ?? '')),
            'address' => $user->address ?? null,
            'city' => $user->city ?? null,
            'state' => $user->state ?? null,
            'zip' => $user->zip ?? null,
            'country' => $user->country ?? null,
        ]);
        return back()->with('success', "Topup of {$amount} applied to {$user->username}. Invoice #{$invNumber} generated.");
    }

    public function destroy($id, RadiusSyncService $radiusSync)
    {
        $user = User::findOrFail($id);
        $radiusSync->removeUser($user);
        $user->delete();
        return redirect()->route('admin.users.index')->with('success', "User {$user->username} deleted.");
    }
}
