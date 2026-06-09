@extends('admin.layouts.app')
@section('title', __('messages.send_notification'))
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.send_notification') }}</h4>
    <a href="{{ route('admin.notifications.index') }}" class="btn btn-outline-secondary"><i class="bi bi-arrow-left"></i> {{ __('messages.back') }}</a>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<div class="card">
    <div class="card-body">
        <form method="POST" action="{{ route('admin.notifications.store') }}">
            @csrf
            <div class="row g-3">
                <div class="col-md-6">
                    <label class="form-label">{{ __('messages.type') }} <span class="text-danger">*</span></label>
                    <select name="type" id="type" class="form-select">
                        <option value="email" {{ old('type') === 'email' ? 'selected' : '' }}>{{ __('messages.email') }}</option>
                        <option value="sms" {{ old('type') === 'sms' ? 'selected' : '' }}>{{ __('messages.sms') }}</option>
                    </select>
                </div>
                <div class="col-md-6">
                    <label class="form-label">{{ __('messages.recipient') }} <span class="text-danger">*</span></label>
                    <input type="text" name="recipient" class="form-control" value="{{ old('recipient') }}" placeholder="{{ __('messages.recipient_placeholder') }}">
                </div>
                <div class="col-12" id="subject-group">
                    <label class="form-label">{{ __('messages.subject') }}</label>
                    <input type="text" name="subject" class="form-control" value="{{ old('subject') }}" placeholder="{{ __('messages.subject_placeholder') }}">
                </div>
                <div class="col-12">
                    <label class="form-label">{{ __('messages.message') }} <span class="text-danger">*</span></label>
                    <textarea name="message" class="form-control" rows="6" placeholder="{{ __('messages.message_placeholder') }}">{{ old('message') }}</textarea>
                </div>
                <div class="col-12">
                    <button type="submit" class="btn btn-primary"><i class="bi bi-send"></i> {{ __('messages.send_notification') }}</button>
                </div>
            </div>
        </form>
    </div>
</div>
@endsection
@push('scripts')
<script>
document.getElementById('type')?.addEventListener('change', function(e) {
    var group = document.getElementById('subject-group');
    group.style.display = e.target.value === 'email' ? '' : 'none';
});
// initial state
if (document.getElementById('type')?.value !== 'email') {
    document.getElementById('subject-group').style.display = 'none';
}
</script>
@endpush
