<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Admin\Auth\LoginController;
use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\UserController;
use App\Http\Controllers\Admin\ServiceController;
use App\Http\Controllers\Admin\NasController;
use App\Http\Controllers\Admin\InvoiceController;
use App\Http\Controllers\Admin\CardSeriesController;
use App\Http\Controllers\Admin\RefillCardController;
use App\Http\Controllers\Admin\ClassicCardController;
use App\Http\Controllers\Admin\ManagerController;
use App\Http\Controllers\Admin\SettingController;
use App\Http\Controllers\Admin\AccessPointController;
use App\Http\Controllers\Admin\CmtsController;
use App\Http\Controllers\Admin\IpPoolController;
use App\Http\Controllers\Admin\UserGroupController;
use App\Http\Controllers\Admin\IasTemplateController;
use App\Http\Controllers\Admin\ManagerPortalController;
use App\Http\Controllers\Admin\ReceiptVerificationController;
use App\Http\Controllers\Admin\ReportController;
use App\Http\Controllers\Admin\BankSettingController;
use App\Http\Controllers\Admin\SpecialAccountingController;
use App\Http\Controllers\Admin\DynamicRateController;
use App\Http\Controllers\Admin\NotificationController;
use App\Http\Controllers\Admin\NotificationSettingController;
use App\Http\Controllers\Admin\ScheduledServiceController;
use App\Http\Controllers\Admin\RadiusConfigController;
use App\Http\Controllers\Admin\OltController;
use App\Http\Controllers\RedeemCardController;

Route::get('/login', [LoginController::class, 'create'])->name('admin.login');
Route::post('/login', [LoginController::class, 'store']);

Route::middleware(['auth:manager', 'locale'])->group(function () {
    Route::post('/logout', [LoginController::class, 'destroy'])->name('admin.logout');
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('admin.dashboard');

    Route::get('/settings', [SettingController::class, 'index'])->name('admin.settings.index');
    Route::put('/settings', [SettingController::class, 'update'])->name('admin.settings.update');

    Route::middleware('permission:manage_users')->group(function () {
        Route::resource('users', UserController::class)->names('admin.users');
        Route::post('users/{id}/grace', [UserController::class, 'grace'])->name('admin.users.grace');
        Route::post('users/{id}/topup', [UserController::class, 'topup'])->name('admin.users.topup');
        Route::post('users/{id}/change-service', [UserController::class, 'changeService'])->name('admin.users.change-service');
        Route::post('users/{id}/redeem-card', [RedeemCardController::class, 'adminRedeem'])->name('admin.users.redeem-card');
    });

    Route::middleware('permission:manage_services')->group(function () {
        Route::resource('services', ServiceController::class)->names('admin.services');
    });

Route::middleware('permission:manage_nas')->group(function () {
    Route::resource('nas', NasController::class)->names('admin.nas');
    Route::post('/mikrotik/disconnect/{userId}', [App\Http\Controllers\Admin\MikrotikController::class, 'disconnect'])->name('admin.mikrotik.disconnect');
    Route::post('/mikrotik/disconnect-online', [App\Http\Controllers\Admin\MikrotikController::class, 'disconnectOnline'])->name('admin.mikrotik.disconnect-online');
});

    Route::middleware('permission:manage_ap')->group(function () {
        Route::resource('ap', AccessPointController::class)->names('admin.ap');
    });

    Route::middleware('permission:manage_cmts')->group(function () {
        Route::resource('cmts', CmtsController::class)->names('admin.cmts');
    });

    Route::middleware('permission:manage_olts')->group(function () {
        Route::resource('olts', OltController::class)->names('admin.olts');
        Route::get('olts/{olt}/ont-list', [OltController::class, 'ontList'])->name('admin.olts.ont-list');
        Route::get('olts/{olt}/ont-status/{interface}', [OltController::class, 'ontStatus'])->name('admin.olts.ont-status');
        Route::post('olts/{olt}/reboot-ont', [OltController::class, 'rebootOnt'])->name('admin.olts.reboot-ont');
        Route::get('olts/{olt}/signals', [OltController::class, 'signals'])->name('admin.olts.signals');
    });

    Route::middleware('permission:manage_ippools')->group(function () {
        Route::resource('ip-pools', IpPoolController::class)->names('admin.ip-pools');
    });

    Route::middleware('permission:manage_usergroups')->group(function () {
        Route::resource('user-groups', UserGroupController::class)->names('admin.user-groups');
    });

    Route::middleware('permission:manage_invoices')->group(function () {
        Route::resource('invoices', InvoiceController::class)->names('admin.invoices');
        Route::get('invoices/{id}/download', [InvoiceController::class, 'download'])->name('admin.invoices.download');
    });

    Route::middleware('permission:manage_cards')->group(function () {
        Route::resource('card-series', CardSeriesController::class)->names('admin.card-series');
        Route::get('card-series/{card_series}/print-cards', [CardSeriesController::class, 'printCards'])->name('admin.card-series.print-cards');
        Route::resource('refill-cards', RefillCardController::class)->names('admin.refill-cards');
        Route::get('refill-cards/{refill_card}/card', [RefillCardController::class, 'showCard'])->name('admin.refill-cards.card');
        Route::resource('classic-cards', ClassicCardController::class)->names('admin.classic-cards');
        Route::resource('ias', IasTemplateController::class)->names('admin.ias');
    });

    Route::middleware('permission:manage_managers')->group(function () {
        Route::resource('managers', ManagerController::class)->names('admin.managers');
    });

    Route::middleware('permission:manage_reports')->group(function () {
        Route::get('/payment-gateways', [App\Http\Controllers\Admin\PaymentGatewayController::class, 'index'])->name('admin.payment-gateways');
    Route::post('/payment-gateways', [App\Http\Controllers\Admin\PaymentGatewayController::class, 'update']);

    Route::prefix('reports')->name('admin.reports.')->group(function () {
            Route::get('/traffic', [ReportController::class, 'traffic'])->name('traffic');
            Route::get('/online', [ReportController::class, 'online'])->name('online');
            Route::get('/syslog', [ReportController::class, 'syslog'])->name('syslog');
            Route::get('/postauth', [ReportController::class, 'postauth'])->name('postauth');
            Route::get('/connections', [ReportController::class, 'connectionTracking'])->name('connections');
        });
    });

    Route::resource('bank-settings', BankSettingController::class)->names('admin.bank-settings');

    Route::resource('dynamic-rates', DynamicRateController::class)->names('admin.dynamic-rates');

    Route::resource('special-accounting', SpecialAccountingController::class)->names('admin.special-accounting');

    Route::resource('notifications', NotificationController::class)->names('admin.notifications');
    Route::get('/notification-settings', [NotificationSettingController::class, 'index'])->name('admin.notification-settings');
    Route::post('/notification-settings', [NotificationSettingController::class, 'update']);

    Route::resource('scheduled-services', ScheduledServiceController::class)->names('admin.scheduled-services');
    Route::post('/scheduled-services/{id}/approve', [ScheduledServiceController::class, 'approve'])->name('admin.scheduled-services.approve');
    Route::post('/scheduled-services/{id}/execute', [ScheduledServiceController::class, 'execute'])->name('admin.scheduled-services.execute');
    Route::post('/scheduled-services/{id}/cancel', [ScheduledServiceController::class, 'cancel'])->name('admin.scheduled-services.cancel');

    Route::get('/radius-config', [RadiusConfigController::class, 'index'])->name('admin.radius-config');

    Route::prefix('portal')->name('admin.manager-portal.')->group(function () {
        Route::get('/', [ManagerPortalController::class, 'dashboard'])->name('dashboard');
        Route::post('/topup', [ManagerPortalController::class, 'topup'])->name('topup');
        Route::get('/profile', [ManagerPortalController::class, 'profile'])->name('profile');
        Route::post('/profile', [ManagerPortalController::class, 'updateProfile']);
    });

    Route::prefix('receipts')->name('admin.receipts.')->group(function () {
        Route::get('/', [ReceiptVerificationController::class, 'index'])->name('index');
        Route::post('/{id}/approve', [ReceiptVerificationController::class, 'approve'])->name('approve');
        Route::post('/{id}/reject', [ReceiptVerificationController::class, 'reject'])->name('reject');
    });
});
