<?php
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Ucp\Auth\LoginController;
use App\Http\Controllers\Ucp\Auth\ForgotPasswordController;
use App\Http\Controllers\Ucp\DashboardController;
use App\Http\Controllers\Ucp\ProfileController;
use App\Http\Controllers\Ucp\InvoiceController;
use App\Http\Controllers\Ucp\RegisterController;
use App\Http\Controllers\Ucp\RouterController;
use App\Http\Controllers\PaymentController;
use App\Http\Controllers\RedeemCardController;
use App\Http\Controllers\Ucp\TopupController;

Route::get('/login', [LoginController::class, 'create'])->name('ucp.login');
Route::post('/login', [LoginController::class, 'store']);

Route::get('/register', [RegisterController::class, 'create'])->name('ucp.register');
Route::post('/register', [RegisterController::class, 'store']);

Route::get('/forgot-password', [ForgotPasswordController::class, 'create'])->name('ucp.forgot-password');
Route::post('/forgot-password', [ForgotPasswordController::class, 'store']);

Route::middleware(['auth:radius-user', 'locale'])->group(function () {
    Route::post('/logout', [LoginController::class, 'destroy'])->name('ucp.logout');
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('ucp.dashboard');
    Route::get('/profile', [ProfileController::class, 'index'])->name('ucp.profile');
    Route::post('/profile', [ProfileController::class, 'update']);
    Route::post('/password', [ProfileController::class, 'changePassword'])->name('ucp.password');
    Route::get('/invoices', [InvoiceController::class, 'index'])->name('ucp.invoices');
    Route::get('/invoices/{id}', [InvoiceController::class, 'show'])->name('ucp.invoice-show');

    Route::get('/router', [RouterController::class, 'index'])->name('ucp.router');
    Route::post('/router/ssid', [RouterController::class, 'changeSsid'])->name('ucp.router.ssid');
    Route::post('/router/password', [RouterController::class, 'changePassword'])->name('ucp.router.password');
    Route::post('/router/reboot', [RouterController::class, 'reboot'])->name('ucp.router.reboot');

    Route::post('/payment/khalti/initiate', [PaymentController::class, 'khaltiInitiate'])->name('ucp.payment.khalti.initiate');

    Route::post('/redeem-card', [RedeemCardController::class, 'ucpRedeem'])->name('ucp.redeem-card');
    Route::post('/use-balance', [TopupController::class, 'useBalance'])->name('ucp.use-balance');
});
