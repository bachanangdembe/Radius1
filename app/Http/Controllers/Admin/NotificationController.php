<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\NotificationLog;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    public function index(Request $request)
    {
        $query = NotificationLog::query();

        if ($request->search) {
            $query->where('recipient', 'like', "%{$request->search}%");
        }

        $notifications = $query->orderBy('created_at', 'desc')->paginate(20)->withQueryString();

        return view('admin.notifications.index', compact('notifications'));
    }

    public function create()
    {
        return view('admin.notifications.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'type'      => 'required|in:email,sms',
            'recipient' => 'required|string|max:128',
            'subject'   => 'nullable|string|max:255',
            'message'   => 'required|string',
        ]);

        $validated['status'] = 'pending';

        NotificationLog::create($validated);

        return redirect()->route('admin.notifications.index')
            ->with('success', 'Notification queued successfully.');
    }

    public function show($id)
    {
        $notification = NotificationLog::findOrFail($id);

        return view('admin.notifications.show', compact('notification'));
    }
}
