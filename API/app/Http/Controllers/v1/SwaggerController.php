<?php

namespace App\Http\Controllers\v1;

/**
 * @OA\Info(
 *   title="TrimTime API",
 *   version="1.2.0",
 *   description="TrimTime — SaaS Salon & Freelancer Management System API (PRD v1.2).
 *
 * ## Authentication
 * All protected endpoints require a Bearer JWT token in the `Authorization` header.
 * Obtain a token via `POST /api/v1/auth/login`.
 *
 * ## New in v1.2
 * - **US 1.7** Salon signup process & shop image upload
 * - **US 2.5** Category default images for services
 * - **US 3.5** Staff details, PIN login & compensation model
 * - **US 3.6** Owner wallet — online payments & platform commission",
 *   @OA\Contact(email="support@trimtime.app"),
 *   @OA\License(name="Proprietary")
 * )
 *
 * @OA\Server(url="/", description="Current server")
 *
 * @OA\SecurityScheme(
 *   securityScheme="bearerAuth",
 *   type="http",
 *   scheme="bearer",
 *   bearerFormat="JWT",
 *   description="JWT token obtained from POST /api/v1/auth/login. Prefix: Bearer {token}"
 * )
 *
 * @OA\Tag(name="Auth",       description="Authentication & account management")
 * @OA\Tag(name="Salon",      description="Salon profile, signup steps & verification (US 1.7)")
 * @OA\Tag(name="Services",   description="Service catalog with category default images (US 2.5)")
 * @OA\Tag(name="Specialist", description="Staff management, PIN login & compensation (US 3.5)")
 * @OA\Tag(name="Wallet",     description="Owner wallet — online payments & commission (US 3.6)")
 * @OA\Tag(name="Appointments", description="Appointment booking & management")
 * @OA\Tag(name="Packages",   description="Service packages")
 * @OA\Tag(name="Category",   description="Service categories with default images")
 */
class SwaggerController
{
    // This class exists only to host the top-level OpenAPI annotations.
    // No routes point to it.
}
