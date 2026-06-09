@extends('admin.layouts.app')
@section('title', __('messages.settings'))
@php $colorSettings = ['theme_color', 'bg_color', 'sidebar_color', 'card_color', 'text_color']; @endphp
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">{{ __('messages.system_settings') }}</h4>
</div>
@if($errors->any())
    <div class="alert alert-danger">
        <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
    </div>
@endif
<div class="card mb-3">
    <div class="card-header">{{ __('messages.preset_themes') }}</div>
    <div class="card-body">
        <div class="d-flex flex-wrap gap-3" id="presetThemes">
            <div class="preset-theme" data-theme='{"theme":"#4f8ef7","bg":"#1a1d23","sidebar":"#22252b","card":"#22252b","text":"#e0e0e0"}' style="cursor:pointer;border:2px solid transparent;border-radius:8px;padding:8px;width:100px;text-align:center" onclick="applyPreset(this)">
                <div style="background:#1a1d23;border-radius:6px;padding:4px">
                    <div style="background:#22252b;border-radius:4px;height:6px;margin-bottom:3px"></div>
                    <div style="background:#22252b;border-radius:4px;height:14px;margin-bottom:3px;display:flex;align-items:center;padding:0 3px">
                        <div style="background:#4f8ef7;border-radius:2px;width:16px;height:6px"></div>
                        <div style="background:#e0e0e0;border-radius:2px;width:8px;height:4px;margin-left:3px"></div>
                    </div>
                    <div style="background:#4f8ef7;border-radius:3px;height:8px"></div>
                </div>
                <div style="font-size:11px;margin-top:4px;color:var(--text-color)">{{ __('messages.theme_dark_blue') }}</div>
            </div>
            <div class="preset-theme" data-theme='{"theme":"#a855f7","bg":"#1a1d23","sidebar":"#22252b","card":"#22252b","text":"#e0e0e0"}' style="cursor:pointer;border:2px solid transparent;border-radius:8px;padding:8px;width:100px;text-align:center" onclick="applyPreset(this)">
                <div style="background:#1a1d23;border-radius:6px;padding:4px">
                    <div style="background:#22252b;border-radius:4px;height:6px;margin-bottom:3px"></div>
                    <div style="background:#22252b;border-radius:4px;height:14px;margin-bottom:3px;display:flex;align-items:center;padding:0 3px">
                        <div style="background:#a855f7;border-radius:2px;width:16px;height:6px"></div>
                        <div style="background:#e0e0e0;border-radius:2px;width:8px;height:4px;margin-left:3px"></div>
                    </div>
                    <div style="background:#a855f7;border-radius:3px;height:8px"></div>
                </div>
                <div style="font-size:11px;margin-top:4px;color:var(--text-color)">{{ __('messages.theme_dark_purple') }}</div>
            </div>
            <div class="preset-theme" data-theme='{"theme":"#22c55e","bg":"#1a1d23","sidebar":"#22252b","card":"#22252b","text":"#e0e0e0"}' style="cursor:pointer;border:2px solid transparent;border-radius:8px;padding:8px;width:100px;text-align:center" onclick="applyPreset(this)">
                <div style="background:#1a1d23;border-radius:6px;padding:4px">
                    <div style="background:#22252b;border-radius:4px;height:6px;margin-bottom:3px"></div>
                    <div style="background:#22252b;border-radius:4px;height:14px;margin-bottom:3px;display:flex;align-items:center;padding:0 3px">
                        <div style="background:#22c55e;border-radius:2px;width:16px;height:6px"></div>
                        <div style="background:#e0e0e0;border-radius:2px;width:8px;height:4px;margin-left:3px"></div>
                    </div>
                    <div style="background:#22c55e;border-radius:3px;height:8px"></div>
                </div>
                <div style="font-size:11px;margin-top:4px;color:var(--text-color)">{{ __('messages.theme_dark_green') }}</div>
            </div>
            <div class="preset-theme" data-theme='{"theme":"#ef4444","bg":"#1a1d23","sidebar":"#22252b","card":"#22252b","text":"#e0e0e0"}' style="cursor:pointer;border:2px solid transparent;border-radius:8px;padding:8px;width:100px;text-align:center" onclick="applyPreset(this)">
                <div style="background:#1a1d23;border-radius:6px;padding:4px">
                    <div style="background:#22252b;border-radius:4px;height:6px;margin-bottom:3px"></div>
                    <div style="background:#22252b;border-radius:4px;height:14px;margin-bottom:3px;display:flex;align-items:center;padding:0 3px">
                        <div style="background:#ef4444;border-radius:2px;width:16px;height:6px"></div>
                        <div style="background:#e0e0e0;border-radius:2px;width:8px;height:4px;margin-left:3px"></div>
                    </div>
                    <div style="background:#ef4444;border-radius:3px;height:8px"></div>
                </div>
                <div style="font-size:11px;margin-top:4px;color:var(--text-color)">{{ __('messages.theme_dark_red') }}</div>
            </div>
            <div class="preset-theme" data-theme='{"theme":"#f97316","bg":"#1a1d23","sidebar":"#22252b","card":"#22252b","text":"#e0e0e0"}' style="cursor:pointer;border:2px solid transparent;border-radius:8px;padding:8px;width:100px;text-align:center" onclick="applyPreset(this)">
                <div style="background:#1a1d23;border-radius:6px;padding:4px">
                    <div style="background:#22252b;border-radius:4px;height:6px;margin-bottom:3px"></div>
                    <div style="background:#22252b;border-radius:4px;height:14px;margin-bottom:3px;display:flex;align-items:center;padding:0 3px">
                        <div style="background:#f97316;border-radius:2px;width:16px;height:6px"></div>
                        <div style="background:#e0e0e0;border-radius:2px;width:8px;height:4px;margin-left:3px"></div>
                    </div>
                    <div style="background:#f97316;border-radius:3px;height:8px"></div>
                </div>
                <div style="font-size:11px;margin-top:4px;color:var(--text-color)">{{ __('messages.theme_dark_orange') }}</div>
            </div>
            <div class="preset-theme" data-theme='{"theme":"#0d6efd","bg":"#ffffff","sidebar":"#f8f9fa","card":"#ffffff","text":"#212529"}' style="cursor:pointer;border:2px solid transparent;border-radius:8px;padding:8px;width:100px;text-align:center" onclick="applyPreset(this)">
                <div style="background:#ffffff;border-radius:6px;padding:4px;border:1px solid #dee2e6">
                    <div style="background:#f8f9fa;border-radius:4px;height:6px;margin-bottom:3px"></div>
                    <div style="background:#ffffff;border-radius:4px;height:14px;margin-bottom:3px;display:flex;align-items:center;padding:0 3px;border:1px solid #eee">
                        <div style="background:#0d6efd;border-radius:2px;width:16px;height:6px"></div>
                        <div style="background:#212529;border-radius:2px;width:8px;height:4px;margin-left:3px"></div>
                    </div>
                    <div style="background:#0d6efd;border-radius:3px;height:8px"></div>
                </div>
                <div style="font-size:11px;margin-top:4px;color:var(--text-color)">{{ __('messages.theme_light') }}</div>
            </div>
            <div class="preset-theme" data-theme='{"theme":"#0ea5e9","bg":"#f0f9ff","sidebar":"#e0f2fe","card":"#ffffff","text":"#1e293b"}' style="cursor:pointer;border:2px solid transparent;border-radius:8px;padding:8px;width:100px;text-align:center" onclick="applyPreset(this)">
                <div style="background:#f0f9ff;border-radius:6px;padding:4px;border:1px solid #bae6fd">
                    <div style="background:#e0f2fe;border-radius:4px;height:6px;margin-bottom:3px"></div>
                    <div style="background:#ffffff;border-radius:4px;height:14px;margin-bottom:3px;display:flex;align-items:center;padding:0 3px;border:1px solid #eee">
                        <div style="background:#0ea5e9;border-radius:2px;width:16px;height:6px"></div>
                        <div style="background:#1e293b;border-radius:2px;width:8px;height:4px;margin-left:3px"></div>
                    </div>
                    <div style="background:#0ea5e9;border-radius:3px;height:8px"></div>
                </div>
                <div style="font-size:11px;margin-top:4px;color:var(--text-color)">{{ __('messages.theme_light_blue') }}</div>
            </div>
        </div>
    </div>
</div>
<div class="row">
    <div class="col-md-8">
        <form method="POST" action="{{ route('admin.settings.update') }}">
            @csrf
            @method('PUT')
            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <span>{{ __('messages.all_settings') }}</span>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-striped table-hover mb-0">
                            <thead>
                                <tr>
                                    <th style="width: 35%">{{ __('messages.setting') }}</th>
                                    <th>{{ __('messages.value') }}</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse($settings as $key => $value)
                                    <tr>
                                        <td><code>{{ $key }}</code></td>
                                        <td>
                                            @if(in_array($key, $colorSettings))
                                                <div class="d-flex align-items-center gap-2">
                                                    <input type="color" name="settings[{{ $key }}]" class="form-control form-control-color" value="{{ old('settings.' . $key, $value) }}" style="width:50px;height:34px;padding:2px;cursor:pointer">
                                                    <input type="text" name="settings[{{ $key }}]" class="form-control form-control-sm" value="{{ old('settings.' . $key, $value) }}" style="width:100px">
                                                </div>
                                            @else
                                                <input type="text" name="settings[{{ $key }}]" class="form-control form-control-sm" value="{{ old('settings.' . $key, $value) }}">
                                            @endif
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="2" class="text-center text-muted py-4">{{ __('messages.no_settings_found') }}</td>
                                    </tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
                <div class="card-footer">
                    <button type="submit" class="btn btn-primary"><i class="bi bi-check-lg"></i> {{ __('messages.save_settings') }}</button>
                </div>
            </div>
        </form>
    </div>
    <div class="col-md-4">
        <div class="card">
            <div class="card-header">{{ __('messages.theme_preview') }}</div>
            <div class="card-body text-center">
                @php
                    $previewBg = old('settings.bg_color', $settings['bg_color'] ?? '#1a1d23');
                    $previewSidebar = old('settings.sidebar_color', $settings['sidebar_color'] ?? '#22252b');
                    $previewCard = old('settings.card_color', $settings['card_color'] ?? '#22252b');
                    $previewText = old('settings.text_color', $settings['text_color'] ?? '#e0e0e0');
                    $previewTheme = old('settings.theme_color', $settings['theme_color'] ?? '#4f8ef7');
                @endphp
                <div id="themePreview" style="background:{{ $previewBg }};border-radius:8px;padding:12px;text-align:left">
                    <div class="preview-sidebar" style="background:{{ $previewSidebar }};border-radius:6px;padding:8px 10px;margin-bottom:8px;color:#a0a5b0;font-size:12px">
                        <i class="bi bi-speedometer2"></i> {{ __('messages.sidebar') }}
                    </div>
                    <div class="preview-card" style="background:{{ $previewCard }};border-radius:6px;padding:12px;border:1px solid rgba(128,128,128,0.15)">
                        <div class="preview-title" style="color:{{ $previewText }};font-size:13px;font-weight:600;margin-bottom:6px">{{ __('messages.card_title') }}</div>
                        <div class="preview-text" style="color:{{ $previewText }};font-size:12px;opacity:0.8;margin-bottom:10px">{{ __('messages.sample_card_content') }}</div>
                        <div class="preview-btn" style="background:{{ $previewTheme }};border:none;border-radius:4px;padding:6px 12px;color:#fff;font-size:12px;display:inline-block">
                            <i class="bi bi-check-lg"></i> {{ __('messages.primary_button') }}
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
@push('scripts')
<script>
function applyPreset(el) {
    var theme = JSON.parse(el.getAttribute('data-theme'));
    document.querySelectorAll('.preset-theme').forEach(function(p) { p.style.borderColor = 'transparent'; });
    el.style.borderColor = 'var(--theme)';
    var map = { 'theme_color': theme.theme, 'bg_color': theme.bg, 'sidebar_color': theme.sidebar, 'card_color': theme.card, 'text_color': theme.text };
    Object.keys(map).forEach(function(key) {
        var colorInput = document.querySelector('input[type="color"][name="settings[' + key + ']"]');
        var textInput = document.querySelector('input[type="text"][name="settings[' + key + ']"]');
        if (colorInput) colorInput.value = map[key];
        if (textInput) textInput.value = map[key];
    });
    updatePreview();
}
function updatePreview() {
    var bg = document.querySelector('input[type="text"][name="settings[bg_color]"]').value || '#1a1d23';
    var sidebar = document.querySelector('input[type="text"][name="settings[sidebar_color]"]').value || '#22252b';
    var card = document.querySelector('input[type="text"][name="settings[card_color]"]').value || '#22252b';
    var text = document.querySelector('input[type="text"][name="settings[text_color]"]').value || '#e0e0e0';
    var theme = document.querySelector('input[type="text"][name="settings[theme_color]"]').value || '#4f8ef7';
    var pre = document.getElementById('themePreview');
    if (!pre) return;
    pre.style.background = bg;
    pre.querySelector('.preview-sidebar').style.background = sidebar;
    pre.querySelector('.preview-card').style.background = card;
    pre.querySelector('.preview-title').style.color = text;
    pre.querySelector('.preview-text').style.color = text;
    pre.querySelector('.preview-btn').style.background = theme;
}
document.addEventListener('DOMContentLoaded', function() {
    document.querySelectorAll('input[type="color"]').forEach(function(inp) {
        inp.addEventListener('input', function() {
            var key = this.name.match(/settings\[(.+)\]/)[1];
            var textInput = document.querySelector('input[type="text"][name="settings[' + key + ']"]');
            if (textInput) textInput.value = this.value;
            updatePreview();
        });
    });
    document.querySelectorAll('input[type="text"][name^="settings["]').forEach(function(inp) {
        inp.addEventListener('input', function() {
            var key = this.name.match(/settings\[(.+)\]/)[1];
            var colorInput = document.querySelector('input[type="color"][name="settings[' + key + ']"]');
            if (colorInput) colorInput.value = this.value;
            updatePreview();
        });
    });
});
</script>
@endpush
@endsection
