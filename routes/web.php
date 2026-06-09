<?php

use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Session;

Route::get('/locale/{locale}', function ($locale) {
    if (in_array($locale, ['en', 'ne'])) {
        Session::put('locale', $locale);
    }
    return redirect()->route('admin.login');
})->name('locale.switch');

Route::get('/', function () {
    return redirect()->route('admin.login');
});

Route::get('/login', function () {
    return redirect()->route('admin.login');
});

Route::get('/register', function () {
    return redirect()->route('ucp.register');
});

Route::post('/payment/khalti/verify', [App\Http\Controllers\PaymentController::class, 'verifyKhalti'])->name('payment.khalti.verify');
Route::get('/payment/khalti/success', [App\Http\Controllers\PaymentController::class, 'gatewayReturn'])->defaults('gateway', 'khalti')->name('payment.khalti.success');
Route::get('/payment/khalti/failure', [App\Http\Controllers\PaymentController::class, 'gatewayReturn'])->defaults('gateway', 'khalti')->name('payment.khalti.failure');
Route::post('/payment/esewa/success', [App\Http\Controllers\PaymentController::class, 'eSewaSuccess'])->name('payment.esewa.success');
Route::get('/payment/paypal/success', [App\Http\Controllers\PaymentController::class, 'paypalSuccess'])->name('payment.paypal.success');
Route::get('/payment/stripe/success', [App\Http\Controllers\PaymentController::class, 'stripeSuccess'])->name('payment.stripe.success');

Route::post('/webhook/payment/{gateway}', [App\Http\Controllers\PaymentController::class, 'webhook'])->name('webhook.payment');
