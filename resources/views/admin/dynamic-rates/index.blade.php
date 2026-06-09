@extends('admin.layouts.app')
@section('title', 'Dynamic Rates')
@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="mb-0">Dynamic Rates</h4>
    <a href="{{ route('admin.dynamic-rates.create') }}" class="btn btn-primary"><i class="bi bi-plus-lg"></i> New Dynamic Rate</a>
</div>
<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-striped table-hover mb-0">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Day</th>
                        <th>Start Time</th>
                        <th>End Time</th>
                        <th>DL Rate</th>
                        <th>UL Rate</th>
                        <th>Burst DL</th>
                        <th>Burst UL</th>
                        <th>Priority</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($dynamicRates as $rate)
                        <tr>
                            <td>{{ $rate->id }}</td>
                            <td><span class="badge badge-info">{{ ['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'][$rate->day_of_week] }}</span></td>
                            <td>{{ $rate->start_time }}</td>
                            <td>{{ $rate->end_time }}</td>
                            <td>{{ number_format($rate->dl_rate) }}</td>
                            <td>{{ number_format($rate->ul_rate) }}</td>
                            <td>{{ $rate->burst_dl ?? '-' }}</td>
                            <td>{{ $rate->burst_ul ?? '-' }}</td>
                            <td>{{ $rate->priority }}</td>
                            <td>
                                <a href="{{ route('admin.dynamic-rates.edit', $rate->id) }}" class="btn btn-sm btn-outline-primary" title="Edit"><i class="bi bi-pencil"></i></a>
                                <form method="POST" action="{{ route('admin.dynamic-rates.destroy', $rate->id) }}" class="d-inline" onsubmit="return confirm('Delete Dynamic Rate #{{ $rate->id }}?')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger" title="Delete"><i class="bi bi-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="10" class="text-center text-muted py-4">No dynamic rates found.</td>
                        </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if(method_exists($dynamicRates, 'links'))
        <div class="card-footer">
            {{ $dynamicRates->links() }}
        </div>
    @endif
</div>
@endsection
