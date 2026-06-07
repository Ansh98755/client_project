<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Salon extends Model
{
    use HasFactory;

    protected $table = 'salon';

    public $timestamps = true; //by default timestamp false

    protected $fillable = [
        'uid',
        'name',
        'cover',
        'categories',
        'address',
        'lat',
        'lng',
        'about',
        'rating',
        'total_rating',
        'website',
        'timing',
        'images',
        'zipcode',
        'service_at_home',
        'verified',
        'cid',
        'have_stylist',
        'status',
        'in_home',
        'popular',
        'have_shop',
        'extra_field',
        // US 1.7 — Signup Process & Shop Image Upload
        'signup_step',
        'profile_complete',
        'verification_note',
        // US 1.1 (existing) — service_radius & lunch_break added by earlier migration
        'service_radius',
        'lunch_break',
    ];

    protected $hidden = [
        'updated_at',
        'created_at',
    ];

    protected $casts = [
        'uid' => 'integer',
        'cid' => 'integer',
        'total_rating' => 'integer',
        'service_at_home' => 'integer',
        'verified' => 'integer',
        'have_stylist' => 'integer',
        'status' => 'integer',
        'signup_step' => 'integer',
        'profile_complete' => 'integer',
    ];
}
