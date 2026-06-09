<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\UserGroup;
use Illuminate\Http\Request;

class UserGroupController extends Controller
{
    protected function denyReseller()
    {
        $manager = auth('manager')->user();
        if ($manager && !$manager->list_services) {
            abort(403, 'Resellers are not allowed to modify user groups.');
        }
    }

    public function index(Request $request)
    {
        $query = UserGroup::query();
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('groupname', 'like', "%{$request->search}%")
                  ->orWhere('description', 'like', "%{$request->search}%");
            });
        }
        $userGroups = $query->orderBy('groupname')->paginate(20)->withQueryString();
        return view('admin.user-groups.index', compact('userGroups'));
    }

    public function create()
    {
        $this->denyReseller();
        return view('admin.user-groups.create');
    }

    public function store(Request $request)
    {
        $this->denyReseller();
        $validated = $request->validate([
            'groupname' => 'required|string|max:64|unique:rm_usergroups,groupname',
            'description' => 'nullable|string|max:255',
        ]);

        $userGroup = UserGroup::create($validated);
        return redirect()->route('admin.user-groups.index')->with('success', "User Group {$userGroup->groupname} created.");
    }

    public function show($id)
    {
        $userGroup = UserGroup::findOrFail($id);
        return view('admin.user-groups.show', compact('userGroup'));
    }

    public function edit($id)
    {
        $this->denyReseller();
        $userGroup = UserGroup::findOrFail($id);
        return view('admin.user-groups.edit', compact('userGroup'));
    }

    public function update(Request $request, $id)
    {
        $this->denyReseller();
        $userGroup = UserGroup::findOrFail($id);
        $validated = $request->validate([
            'description' => 'nullable|string|max:255',
        ]);

        $userGroup->update($validated);
        return redirect()->route('admin.user-groups.index')->with('success', "User Group {$userGroup->groupname} updated.");
    }

    public function destroy($id)
    {
        $this->denyReseller();
        $userGroup = UserGroup::findOrFail($id);
        $userGroup->delete();
        return redirect()->route('admin.user-groups.index')->with('success', "User Group {$userGroup->groupname} deleted.");
    }
}
