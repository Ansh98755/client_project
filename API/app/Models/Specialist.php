<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Specialist extends Model
{
    use HasFactory;

    protected $table = 'specialist';

    public $timestamps = true; //by default timestamp false

    protected $fillable = [
        'salon_uid', 'cate_id', 'first_name', 'cover', 'last_name', 'status', 'extra_field',
        // US 3.5 — Staff Details, App Access & Compensation
        'mobile',
        'compensation_type',
        'commission_rate',
        'fixed_salary',
        'salary_cycle',
        'login_pin',
        'pin_reset_at',
        'is_active',
        'notes',
    ];

    protected $hidden = [
        'updated_at',
        'created_at',
        'login_pin', // never expose hashed PIN in responses
    ];

    protected $casts = [
        'uid' => 'integer',
        'status' => 'integer',
        'commission_rate' => 'float',
        'fixed_salary' => 'float',
        'is_active' => 'integer',
    ];
}
