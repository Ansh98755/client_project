<?php

return [
    'default' => 'default',

    'documentations' => [
        'default' => [
            'api' => [
                'title' => 'TrimTime API',
            ],

            'routes' => [
                /*
                 * Route for accessing the Swagger UI.
                 * URL: /api/documentation
                 */
                'api' => 'api/documentation',
            ],

            'paths' => [
                /*
                 * Absolute path to the generated JSON/YAML file.
                 */
                'docs' => storage_path('api-docs'),

                /*
                 * File name of the generated doc.
                 */
                'docs_json' => 'api-docs.json',
                'docs_yaml' => 'api-docs.yaml',

                /*
                 * Folders where your annotations live.
                 * L5-Swagger will scan these recursively.
                 */
                'annotations' => [
                    base_path('app/Http/Controllers'),
                ],

                /*
                 * Absolute path to directory where to export views.
                 */
                'views' => base_path('resources/views/vendor/l5-swagger'),

                /*
                 * Edit to set the api's base path.
                 */
                'base' => env('L5_SWAGGER_BASE_PATH', null),

                /*
                 * Absolute path to export generated JSON doc file.
                 */
                'format_to_use_for_docs' => env('L5_FORMAT_TO_USE_FOR_DOCS', 'json'),

                /*
                 * Absolute path to directory where to store swagger related files.
                 */
                'excludes' => [],
            ],

            'scanOptions' => [
                'default_processors_configuration' => [],

                /*
                 * Allows you to define which HTTP Processors are used.
                 */
                'processors' => [],

                /*
                 * Allows to set annotations patterns to exclude from OpenApi spec.
                 */
                'exclude' => [],

                /*
                 * PHP doc analyzer and OpenApi spec.
                 */
                'open_api_spec_version' => env('L5_SWAGGER_OPEN_API_SPEC_VERSION', \L5Swagger\Generator::OPEN_API_DEFAULT_SPEC_VERSION),
            ],

            'securityDefinitions' => [
                'securitySchemes' => [
                    'bearerAuth' => [
                        'type'         => 'http',
                        'scheme'       => 'bearer',
                        'bearerFormat' => 'JWT',
                    ],
                ],
                'security' => [],
            ],

            'generate_always' => env('L5_SWAGGER_GENERATE_ALWAYS', false),

            'generate_yaml_copy' => env('L5_SWAGGER_GENERATE_YAML_COPY', false),

            'proxy' => false,

            'additional_config_url' => null,

            'operations_sort' => env('L5_SWAGGER_OPERATIONS_SORT', null),

            'validator_url' => null,

            'ui' => [
                'display' => [
                    'doc_expansion' => env('L5_SWAGGER_UI_DOC_EXPANSION', 'none'),
                    'filter'        => env('L5_SWAGGER_UI_FILTERS', true),
                ],

                'authorization' => [
                    'persist_authorization' => env('L5_SWAGGER_UI_PERSIST_AUTHORIZATION', true),

                    'oauth2' => [
                        'use_pkce_with_authorization_code_grant' => false,
                    ],
                ],
            ],

            'constants' => [
                'L5_SWAGGER_CONST_HOST' => env('L5_SWAGGER_CONST_HOST', 'http://localhost'),
            ],
        ],
    ],

    'defaults' => [
        'routes' => [
            'docs'      => 'docs',
            'oauth2_callback' => 'api/oauth2-callback',
            'middleware' => [
                'api'    => [],
                'asset'  => [],
                'docs'   => [],
                'oauth2' => [],
            ],
            'group_options' => [],
        ],

        'paths' => [
            'docs'         => storage_path('api-docs'),
            'views'        => base_path('resources/views/vendor/l5-swagger'),
            'base'         => env('L5_SWAGGER_BASE_PATH', null),
            'swagger_ui_assets_path' => env('L5_SWAGGER_UI_ASSETS_PATH', 'vendor/swagger-api/swagger-ui/dist/'),
            'excludes'     => [],
        ],

        'scanOptions' => [
            'default_processors_configuration' => [],
            'processors' => [],
            'exclude'    => [],
            'open_api_spec_version' => env('L5_SWAGGER_OPEN_API_SPEC_VERSION', \L5Swagger\Generator::OPEN_API_DEFAULT_SPEC_VERSION),
        ],

        'securityDefinitions' => [
            'securitySchemes' => [],
            'security'        => [],
        ],

        'generate_always'    => env('L5_SWAGGER_GENERATE_ALWAYS', false),
        'generate_yaml_copy' => env('L5_SWAGGER_GENERATE_YAML_COPY', false),
        'proxy'              => false,
        'additional_config_url' => null,
        'operations_sort'    => env('L5_SWAGGER_OPERATIONS_SORT', null),
        'validator_url'      => null,

        'ui' => [
            'display' => [
                'doc_expansion' => env('L5_SWAGGER_UI_DOC_EXPANSION', 'none'),
                'filter'        => env('L5_SWAGGER_UI_FILTERS', true),
            ],
            'authorization' => [
                'persist_authorization' => env('L5_SWAGGER_UI_PERSIST_AUTHORIZATION', true),
                'oauth2' => [
                    'use_pkce_with_authorization_code_grant' => false,
                ],
            ],
        ],

        'constants' => [
            'L5_SWAGGER_CONST_HOST' => env('L5_SWAGGER_CONST_HOST', 'http://localhost'),
        ],
    ],
];
