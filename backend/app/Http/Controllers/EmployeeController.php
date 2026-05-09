<?php

namespace App\Http\Controllers;

use App\Models\Employee;
use Illuminate\Http\Request;

class EmployeeController extends Controller
{
    public function index()
    {
        return response()->json(Employee::orderBy('created_at', 'desc')->get());
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:employees',
            'phone' => 'nullable|string|max:20',
            'department' => 'nullable|string|max:100',
            'position' => 'nullable|string|max:100',
            'salary' => 'nullable|numeric',
            'joining_date' => 'required|date',
            'is_active' => 'boolean',
            'profile_image' => 'nullable|string'
        ]);

        $employee = Employee::create($validated);
        return response()->json($employee, 201);
    }

    public function show($id)
    {
        $employee = Employee::findOrFail($id);
        return response()->json($employee);
    }

    public function update(Request $request, $id)
    {
        $employee = Employee::findOrFail($id);

        $validated = $request->validate([
            'name' => 'sometimes|required|string|max:255',
            'email' => 'sometimes|required|string|email|max:255|unique:employees,email,' . $employee->id,
            'phone' => 'nullable|string|max:20',
            'department' => 'nullable|string|max:100',
            'position' => 'nullable|string|max:100',
            'salary' => 'nullable|numeric',
            'joining_date' => 'sometimes|required|date',
            'is_active' => 'boolean',
            'profile_image' => 'nullable|string'
        ]);

        $employee->update($validated);
        return response()->json($employee);
    }

    public function destroy($id)
    {
        $employee = Employee::findOrFail($id);
        $employee->delete();
        return response()->json(['message' => 'Employee deleted successfully']);
    }

    public function dashboard()
    {
        $total = Employee::count();
        $active = Employee::where('is_active', true)->count();
        
        $fiveYearsAgo = now()->subYears(5);
        $flaggedGreen = Employee::where('is_active', true)
            ->whereNotNull('joining_date')
            ->where('joining_date', '<=', $fiveYearsAgo)
            ->count();

        return response()->json([
            'total_employees' => $total,
            'active_employees' => $active,
            'inactive_employees' => $total - $active,
            'flagged_green' => $flaggedGreen
        ]);
    }
}
