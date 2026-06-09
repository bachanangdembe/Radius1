@extends('admin.layouts.app')
@section('title', __('messages.edit_card_series'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.edit_card_series') }}: {{ $series->series }}</h4>
    <a href="{{ route('admin.card-series.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<form method="POST" action="{{ route('admin.card-series.update', $series->series) }}">
    @csrf
    @method('PUT')
    <div class="card mb-4">
        <div class="card-header">{{ __('messages.series_details') }}</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.series_name') }}</label>
                    <input type="text" class="form-control" value="{{ $series->series }}" disabled>
                    <input type="hidden" name="series" value="{{ $series->series }}">
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.card_type') }}</label>
                    <select name="cardtype" class="form-select @error('cardtype') is-invalid @enderror">
                        <option value="refill" {{ old('cardtype', $series->cardtype) == 'refill' ? 'selected' : '' }}>{{ __('messages.refill') }}</option>
                        <option value="classic" {{ old('cardtype', $series->cardtype) == 'classic' ? 'selected' : '' }}>{{ __('messages.classic') }}</option>
                    </select>
                    @error('cardtype')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.gross_value') }}</label>
                    <input type="number" step="0.01" name="gross_value" class="form-control @error('gross_value') is-invalid @enderror" value="{{ old('gross_value', $series->gross_value) }}" required>
                    @error('gross_value')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.valid_till') }}</label>
                    <input type="date" name="valid_till" class="form-control @error('valid_till') is-invalid @enderror" value="{{ old('valid_till', $series->valid_till) }}">
                    @error('valid_till')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.service_name') }}</label>
                    <select name="servicename" class="form-select @error('servicename') is-invalid @enderror">
                        <option value="">{{ __('messages.none') }}</option>
                        @foreach($services as $srv)
                            <option value="{{ $srv }}" {{ old('servicename', $series->servicename) == $srv ? 'selected' : '' }}>{{ $srv }}</option>
                        @endforeach
                    </select>
                    @error('servicename')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.expiration_type') }}</label>
                    <input type="text" name="expiration_type" class="form-control @error('expiration_type') is-invalid @enderror" value="{{ old('expiration_type', $series->expiration_type) }}" maxlength="32">
                    @error('expiration_type')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.dl_limit') }}</label>
                    <input type="number" name="dl_limit" class="form-control @error('dl_limit') is-invalid @enderror" value="{{ old('dl_limit', $series->dl_limit) }}">
                    @error('dl_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.ul_limit') }}</label>
                    <input type="number" name="ul_limit" class="form-control @error('ul_limit') is-invalid @enderror" value="{{ old('ul_limit', $series->ul_limit) }}">
                    @error('ul_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.total_limit') }}</label>
                    <input type="number" name="total_limit" class="form-control @error('total_limit') is-invalid @enderror" value="{{ old('total_limit', $series->total_limit) }}">
                    @error('total_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3">
                    <label class="form-label">{{ __('messages.online_time_limit') }}</label>
                    <input type="number" name="online_time_limit" class="form-control @error('online_time_limit') is-invalid @enderror" value="{{ old('online_time_limit', $series->online_time_limit) }}">
                    @error('online_time_limit')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.available_time') }}</label>
                    <input type="number" name="available_time" class="form-control @error('available_time') is-invalid @enderror" value="{{ old('available_time', $series->available_time) }}">
                    @error('available_time')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.simuse') }}</label>
                    <input type="number" name="simuse" class="form-control @error('simuse') is-invalid @enderror" value="{{ old('simuse', $series->simuse) }}" min="1">
                    @error('simuse')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-4">
                    <label class="form-label">{{ __('messages.group_name') }}</label>
                    <select name="groupname" class="form-select @error('groupname') is-invalid @enderror">
                        <option value="">{{ __('messages.none') }}</option>
                        @foreach($groups as $grp)
                            <option value="{{ $grp }}" {{ old('groupname', $series->groupname) == $grp ? 'selected' : '' }}>{{ $grp }}</option>
                        @endforeach
                    </select>
                    @error('groupname')<div class="invalid-feedback">{{ $message }}</div>@enderror
                </div>
                <div class="col-md-3 d-flex align-items-end">
                    <div class="form-check form-switch">
                        <input type="hidden" name="sms_verify" value="0">
                        <input type="checkbox" name="sms_verify" class="form-check-input" value="1" {{ old('sms_verify', $series->sms_verify) ? 'checked' : '' }} id="sms_verify">
                        <label class="form-check-label" for="sms_verify">{{ __('messages.sms_verify') }}</label>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="d-flex gap-2">
        <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.update_series') }}</button>
        <a href="{{ route('admin.card-series.index') }}" class="btn btn-outline-secondary">{{ __('messages.cancel') }}</a>
    </div>
</form>
@push('scripts')
<script>
var servicePrices = @json($servicePrices);
document.querySelector('select[name="servicename"]').addEventListener('change', function() {
    var price = servicePrices[this.value];
    if (price) {
        document.querySelector('input[name="gross_value"]').value = price;
    }
});
</script>
@endpush
@endsection
