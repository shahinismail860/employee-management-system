<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Employee extends Model
{
    use HasFactory;
    protected $fillable = [
        'name',
        'email',
        'phone',
        'department',
        'position',
        'salary',
        'joining_date',
        'is_active',
        'profile_image'
    ];

    protected $casts = [
        'is_active' => 'boolean',
        'joining_date' => 'date',
    ];

    protected $appends = ['is_flagged_green'];

    public function getIsFlaggedGreenAttribute()
    {
        if (!$this->is_active || !$this->joining_date) {
            return false;
        }

        $yearsOfService = $this->joining_date->diffInYears(now());
        return $yearsOfService >= 5;
    }
}
