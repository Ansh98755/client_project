<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\Route;

/**
 * Scans every v1 route that maps to a controller method, reads the
 * method body to extract Validator rules, and writes a @OA\Post / @OA\Get
 * doc-block stub directly above the method — skipping any method that
 * already carries an @OA annotation.
 *
 * Usage:
 *   php artisan swagger:annotate          # dry-run (show what would change)
 *   php artisan swagger:annotate --write  # actually write files
 *   php artisan swagger:annotate --write && php artisan l5-swagger:generate
 */
class GenerateSwaggerAnnotations extends Command
{
    protected $signature   = 'swagger:annotate {--write : Write annotations to controller files}';
    protected $description = 'Auto-generate @OA Swagger annotations for every un-annotated v1 controller method';

    // ── controller-class → human-readable tag ────────────────────────────────
    private array $tagMap = [
        'AuthController'             => 'Auth',
        'AddressController'          => 'Address',
        'AppointmentsController'     => 'Appointments',
        'BannersController'          => 'Banners',
        'BlogsController'            => 'Blogs',
        'CategoryController'         => 'Category',
        'ChatRoomsController'        => 'Chats',
        'CitiesController'           => 'Cities',
        'CommissionController'       => 'Commission',
        'ComplaintsController'       => 'Complaints',
        'ContactsController'         => 'Contacts',
        'ConversionsController'      => 'Chats',
        'IndividualController'       => 'Individual',
        'OffersController'           => 'Offers',
        'OtpController'              => 'OTP',
        'PackagesController'         => 'Packages',
        'PackagesReviewsController'  => 'PackagesReviews',
        'PagesController'            => 'Pages',
        'PaymentsController'         => 'Payments',
        'PaytmPayController'         => 'Payments',
        'ProductCategoryController'  => 'ProductCategories',
        'ProductOrdersController'    => 'ProductOrders',
        'ProductReviewsController'   => 'ProductReviews',
        'ProductSubCategoryController' => 'ProductSubCategories',
        'ProductsController'         => 'Products',
        'OwnerReviewsController'     => 'OwnerReviews',
        'ReferralController'         => 'Referral',
        'ReferralCodesController'    => 'Referral',
        'RegisterRequestController'  => 'RegisterRequest',
        'ServiceReviewsController'   => 'ServiceReviews',
        'SettingsController'         => 'Settings',
        'SalonController'            => 'Salon',
        'ServicesController'         => 'Services',
        'SpecialistController'       => 'Specialist',
        'TimeslotController'         => 'Timeslots',
        'WalletController'           => 'Wallet',
    ];

    public function handle(): int
    {
        $write = $this->option('write');

        // ── 1. Collect all v1 routes grouped by controller file ──────────────
        $byFile = [];   // filePath => [ [httpMethod, path, controllerClass, methodName, hasJwt], ... ]

        foreach (Route::getRoutes() as $route) {
            $action = $route->getAction();
            if (!isset($action['controller'])) {
                continue;
            }

            $parts = explode('@', $action['controller']);
            if (count($parts) !== 2) {
                continue;
            }
            [$class, $method] = $parts;

            // Only handle our v1 controllers
            if (!str_contains($class, 'Controllers\\v1\\')) {
                continue;
            }

            try {
                $ref  = new \ReflectionClass($class);
                $file = $ref->getFileName();
            } catch (\Throwable) {
                continue;
            }

            $httpMethods = $route->methods();
            $httpMethod  = in_array('POST', $httpMethods) ? 'POST' : strtoupper($httpMethods[0] ?? 'GET');
            $path        = '/' . ltrim($route->uri(), '/');
            $middleware  = $route->gatherMiddleware();
            $hasJwt      = in_array('jwt', $middleware) || in_array('jwt.auth', $middleware);

            $byFile[$file][] = [
                'httpMethod' => $httpMethod,
                'path'       => $path,
                'class'      => $class,
                'method'     => $method,
                'hasJwt'     => $hasJwt,
            ];
        }

        // ── 2. Process each controller file ──────────────────────────────────
        $totalAnnotated = 0;

        foreach ($byFile as $filePath => $routes) {
            $source   = file_get_contents($filePath);
            $modified = $source;
            $changed  = false;

            foreach ($routes as $r) {
                $methodName = $r['method'];

                // Skip if this method already has @OA annotation
                if ($this->methodHasAnnotation($source, $methodName)) {
                    continue;
                }

                $annotation = $this->buildAnnotation($r, $source);
                $modified   = $this->injectAnnotation($modified, $methodName, $annotation);
                $changed    = true;
                $totalAnnotated++;

                $this->line("  <info>+</info> {$r['class']}@{$methodName}  [{$r['httpMethod']} {$r['path']}]");
            }

            if ($changed && $write) {
                file_put_contents($filePath, $modified);
            }
        }

        if ($totalAnnotated === 0) {
            $this->info('All methods already have @OA annotations. Nothing to do.');
            return 0;
        }

        if ($write) {
            $this->info("\n✔ Wrote annotations for {$totalAnnotated} method(s).");
            $this->info('Run: php artisan l5-swagger:generate');
        } else {
            $this->warn("\nDry-run: {$totalAnnotated} method(s) would be annotated. Add --write to apply.");
        }

        return 0;
    }

    // ─────────────────────────────────────────────────────────────────────────

    /**
     * Check if the method already has an @OA annotation in its docblock.
     * Strategy: split into lines, find "public function methodName(", then
     * scan up to 60 lines above it looking for "@OA\".
     */
    private function methodHasAnnotation(string $source, string $methodName): bool
    {
        $lines   = explode("\n", $source);
        $total   = count($lines);
        $escaped = preg_quote($methodName, '/');

        for ($i = 0; $i < $total; $i++) {
            if (preg_match('/public\s+function\s+' . $escaped . '\s*\(/', $lines[$i])) {
                // Scan up to 60 lines above this line for @OA\
                $lookback = max(0, $i - 60);
                for ($j = $lookback; $j < $i; $j++) {
                    if (str_contains($lines[$j], '@OA\\')) {
                        return true;
                    }
                }
                return false;
            }
        }
        return false;
    }

    /**
     * Extract Validator::make rules from a method body.
     * Returns ['fieldName' => 'rules|string', ...]
     */
    private function extractValidatorRules(string $source, string $methodName): array
    {
        // Grab method body (from "public function X(" to next "public function" or end of class)
        $pattern = '/public\s+function\s+' . preg_quote($methodName, '/') . '\s*\([^)]*\)[^{]*\{(.*?)(?=public\s+function|\}\s*\})/s';
        if (!preg_match($pattern, $source, $m)) {
            return [];
        }
        $body = $m[1];

        // Find Validator::make($request->all(), [...]) or Validator::make($request->all(),[...])
        if (!preg_match('/Validator::make\s*\(\s*\$request->all\(\)\s*,\s*\[([^\]]+)\]/s', $body, $vm)) {
            return [];
        }
        $rulesBlock = $vm[1];

        // Parse each 'field' => 'rules' line
        $rules = [];
        preg_match_all("/'([^']+)'\s*=>\s*'([^']+)'/", $rulesBlock, $matches, PREG_SET_ORDER);
        foreach ($matches as $match) {
            $rules[$match[1]] = $match[2];
        }

        return $rules;
    }

    /**
     * Map a Laravel validation rule string to an OAS type.
     */
    private function ruleToOasType(string $rule): array
    {
        $parts = explode('|', $rule);
        $type  = 'string';
        $extra = [];

        foreach ($parts as $p) {
            $p = trim($p);
            if ($p === 'integer' || $p === 'numeric') {
                $type = 'integer';
            } elseif ($p === 'boolean') {
                $type = 'boolean';
            } elseif ($p === 'array') {
                $type = 'array';
            } elseif (str_starts_with($p, 'max:')) {
                $extra['maximum'] = (int) substr($p, 4);
            } elseif (str_starts_with($p, 'min:')) {
                $extra['minimum'] = (int) substr($p, 4);
            }
        }

        return array_merge(['type' => $type], $extra);
    }

    /**
     * Build the full @OA docblock for a route.
     */
    private function buildAnnotation(array $r, string $source): string
    {
        $httpMethod  = $r['httpMethod'];
        $path        = $r['path'];
        $class       = $r['class'];
        $methodName  = $r['method'];
        $hasJwt      = $r['hasJwt'];

        // Derive short class name for tag
        $shortClass  = class_basename($class);
        $tag         = $this->tagMap[$shortClass] ?? $shortClass;

        // Human-readable summary from method name (camelCase → words)
        $summary     = ucfirst(trim(preg_replace('/([A-Z])/', ' $1', $methodName)));

        // OA verb class
        $oaVerb      = match ($httpMethod) {
            'GET'    => 'Get',
            'DELETE' => 'Delete',
            'PUT'    => 'Put',
            'PATCH'  => 'Patch',
            default  => 'Post',
        };

        // Extract validator rules
        $rules = $this->extractValidatorRules($source, $methodName);

        // Build required array — skip wildcard keys like "images.*"
        $requiredFields = [];
        foreach ($rules as $field => $rule) {
            if (!str_contains($field, '.') && str_contains($rule, 'required')) {
                $requiredFields[] = $field;
            }
        }

        // ── Build annotation string ──────────────────────────────────────────
        $lines = [];
        $lines[] = '    /**';
        $lines[] = "     * @OA\\{$oaVerb}(";
        $lines[] = "     *   path=\"{$path}\",";
        $lines[] = "     *   tags={\"{$tag}\"},";
        $lines[] = "     *   summary=\"{$summary}\",";

        if ($hasJwt) {
            $lines[] = '     *   security={{"bearerAuth":{}}},';
        }

        // Request body (POST only, and only when there are rules)
        if ($oaVerb === 'Post' && !empty($rules)) {
            $reqArr  = implode(', ', array_map(fn($f) => '"' . $f . '"', $requiredFields));
            $lines[] = '     *   @OA\RequestBody(required=true,';
            $lines[] = '     *     @OA\JsonContent(';
            if (!empty($requiredFields)) {
                $lines[] = "     *       required={{$reqArr}},";
            }
            foreach ($rules as $field => $rule) {
                // Skip wildcard array-item rules like "images.*"
                if (str_contains($field, '.')) {
                    continue;
                }
                $oasType  = $this->ruleToOasType($rule);
                $typePart = $oasType['type'];
                $nullable = str_contains($rule, 'nullable') ? ', nullable=true' : '';
                $extra    = '';
                if (isset($oasType['minimum'])) {
                    $extra .= ", minimum={$oasType['minimum']}";
                }
                if (isset($oasType['maximum'])) {
                    $extra .= ", maximum={$oasType['maximum']}";
                }
                // Arrays must include @OA\Items
                if ($typePart === 'array') {
                    $lines[] = "     *       @OA\\Property(property=\"{$field}\", type=\"array\"{$extra}{$nullable}, @OA\\Items(type=\"string\")),";
                } else {
                    $lines[] = "     *       @OA\\Property(property=\"{$field}\", type=\"{$typePart}\"{$extra}{$nullable}),";
                }
            }
            $lines[] = '     *     )';
            $lines[] = '     *   ),';
        }

        // Standard responses
        $lines[] = '     *   @OA\Response(response=200, description="Success",';
        $lines[] = '     *     @OA\JsonContent(';
        $lines[] = '     *       @OA\Property(property="success", type="boolean", example=true),';
        $lines[] = '     *       @OA\Property(property="data", type="object"),';
        $lines[] = '     *       @OA\Property(property="status", type="integer", example=200)';
        $lines[] = '     *     )';
        $lines[] = '     *   ),';
        $lines[] = '     *   @OA\Response(response=404, description="Not found"),';
        $lines[] = '     *   @OA\Response(response=422, description="Validation error")';
        $lines[] = '     * )';
        $lines[] = '     */';

        return implode("\n", $lines) . "\n";
    }

    /**
     * Inject the annotation docblock just before "public function {methodName}(".
     */
    private function injectAnnotation(string $source, string $methodName, string $annotation): string
    {
        // Match "    public function methodName(" — preserve leading whitespace
        $pattern = '/(    public function ' . preg_quote($methodName, '/') . '\s*\()/';
        return preg_replace($pattern, $annotation . '$1', $source, 1);
    }
}
