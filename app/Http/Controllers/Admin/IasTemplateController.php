<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\IasTemplate;
use Illuminate\Http\Request;

class IasTemplateController extends Controller
{
    public function index(Request $request)
    {
        $query = IasTemplate::query();
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('iasname', 'like', "%{$request->search}%")
                  ->orWhere('servicename', 'like', "%{$request->search}%");
            });
        }
        $templates = $query->orderBy('iasname')->paginate(20)->withQueryString();
        return view('admin.ias.index', compact('templates'));
    }

    public function create()
    {
        return view('admin.ias.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'iasname' => 'required|string|max:64|unique:rm_ias_templates,iasname',
            'enable' => 'boolean',
            'price' => 'required|numeric|min:0',
            'servicename' => 'nullable|string|max:32',
            'expiration_date' => 'nullable|date',
            'dl_limit' => 'nullable|integer',
            'ul_limit' => 'nullable|integer',
            'total_limit' => 'nullable|integer',
            'online_time_limit' => 'nullable|integer',
            'expiration_type' => 'nullable|string|max:32',
            'available_time' => 'nullable|integer',
            'simuse' => 'nullable|integer|min:1',
        ]);

        $template = IasTemplate::create($validated);
        return redirect()->route('admin.ias.index')->with('success', "IAS template {$template->iasname} created.");
    }

    public function show($id)
    {
        $template = IasTemplate::findOrFail($id);
        return view('admin.ias.show', compact('template'));
    }

    public function edit($id)
    {
        $template = IasTemplate::findOrFail($id);
        return view('admin.ias.edit', compact('template'));
    }

    public function update(Request $request, $id)
    {
        $template = IasTemplate::findOrFail($id);
        $validated = $request->validate([
            'enable' => 'boolean',
            'price' => 'required|numeric|min:0',
            'servicename' => 'nullable|string|max:32',
            'expiration_date' => 'nullable|date',
            'dl_limit' => 'nullable|integer',
            'ul_limit' => 'nullable|integer',
            'total_limit' => 'nullable|integer',
            'online_time_limit' => 'nullable|integer',
            'expiration_type' => 'nullable|string|max:32',
            'available_time' => 'nullable|integer',
            'simuse' => 'nullable|integer|min:1',
        ]);

        $template->update($validated);
        return redirect()->route('admin.ias.index')->with('success', "IAS template {$template->iasname} updated.");
    }

    public function destroy($id)
    {
        $template = IasTemplate::findOrFail($id);
        $template->delete();
        return redirect()->route('admin.ias.index')->with('success', "IAS template {$template->iasname} deleted.");
    }
}
