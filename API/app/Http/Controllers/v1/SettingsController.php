<?php

namespace App\Http\Controllers\v1;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Settings;
use App\Models\User;
use Validator;
use DB;

class SettingsController extends Controller
{
    /**
     * @OA\Post(
     *   path="/api/v1/setttings/save",
     *   tags={"Settings"},
     *   summary="Save",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"name", "mobile", "email", "address", "city", "state", "country", "zip", "tax", "delivery_type", "delivery_charge", "currencySymbol", "currencySide", "currencyCode", "appDirection", "logo", "sms_name", "sms_creds", "have_shop", "findType", "reset_pwd", "user_login", "freelancer_login", "user_verify_with", "search_radius", "country_modal", "default_country_code", "default_city_id", "default_delivery_zip", "social", "app_color", "app_status", "fcm_token", "status", "allowDistance", "searchResultKind"},
     *       @OA\Property(property="name", type="string"),
     *       @OA\Property(property="mobile", type="string"),
     *       @OA\Property(property="email", type="string"),
     *       @OA\Property(property="address", type="string"),
     *       @OA\Property(property="city", type="string"),
     *       @OA\Property(property="state", type="string"),
     *       @OA\Property(property="country", type="string"),
     *       @OA\Property(property="zip", type="string"),
     *       @OA\Property(property="tax", type="string"),
     *       @OA\Property(property="delivery_type", type="string"),
     *       @OA\Property(property="delivery_charge", type="string"),
     *       @OA\Property(property="currencySymbol", type="string"),
     *       @OA\Property(property="currencySide", type="string"),
     *       @OA\Property(property="currencyCode", type="string"),
     *       @OA\Property(property="appDirection", type="string"),
     *       @OA\Property(property="logo", type="string"),
     *       @OA\Property(property="sms_name", type="string"),
     *       @OA\Property(property="sms_creds", type="string"),
     *       @OA\Property(property="have_shop", type="string"),
     *       @OA\Property(property="findType", type="string"),
     *       @OA\Property(property="reset_pwd", type="string"),
     *       @OA\Property(property="user_login", type="string"),
     *       @OA\Property(property="freelancer_login", type="string"),
     *       @OA\Property(property="user_verify_with", type="string"),
     *       @OA\Property(property="search_radius", type="string"),
     *       @OA\Property(property="country_modal", type="string"),
     *       @OA\Property(property="default_country_code", type="string"),
     *       @OA\Property(property="default_city_id", type="string"),
     *       @OA\Property(property="default_delivery_zip", type="string"),
     *       @OA\Property(property="social", type="string"),
     *       @OA\Property(property="app_color", type="string"),
     *       @OA\Property(property="app_status", type="string"),
     *       @OA\Property(property="fcm_token", type="string"),
     *       @OA\Property(property="status", type="string"),
     *       @OA\Property(property="allowDistance", type="string"),
     *       @OA\Property(property="searchResultKind", type="string"),
     *     )
     *   ),
     *   @OA\Response(response=200, description="Success",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="data", type="object"),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=404, description="Not found"),
     *   @OA\Response(response=422, description="Validation error")
     * )
     */
    public function save(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required',
            'mobile' => 'required',
            'email' => 'required',
            'address' => 'required',
            'city' => 'required',
            'state' => 'required',
            'country' => 'required',
            'zip' => 'required',
            'tax' => 'required',
            'delivery_type' => 'required',
            'delivery_charge' => 'required',
            'currencySymbol' => 'required',
            'currencySide' => 'required',
            'currencyCode' => 'required',
            'appDirection' => 'required',
            'logo' => 'required',
            'sms_name' => 'required',
            'sms_creds' => 'required',
            'have_shop' => 'required',
            'findType' => 'required',
            'reset_pwd' => 'required',
            'user_login' => 'required',
            'freelancer_login' => 'required',
            'user_verify_with' => 'required',
            'search_radius' => 'required',
            'country_modal' => 'required',
            'default_country_code' => 'required',
            'default_city_id' => 'required',
            'default_delivery_zip' => 'required',
            'social' => 'required',
            'app_color' => 'required',
            'app_status' => 'required',
            'fcm_token' => 'required',
            'status' => 'required',
            'allowDistance' => 'required',
            'searchResultKind' => 'required',
        ]);
        if ($validator->fails()) {
            $response = [
                'success' => false,
                'message' => 'Validation Error.',
                $validator->errors(),
                'status' => 500
            ];
            return response()->json($response, 404);
        }

        $data = Settings::create($request->all());
        if (is_null($data)) {
            $response = [
                'data' => $data,
                'message' => 'error',
                'status' => 500,
            ];
            return response()->json($response, 200);
        }
        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Get(
     *   path="/api/v1/settings/getById",
     *   tags={"Settings"},
     *   summary="Get By Id",
     *   security={{"bearerAuth":{}}},
     *   @OA\Response(response=200, description="Success",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="data", type="object"),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=404, description="Not found"),
     *   @OA\Response(response=422, description="Validation error")
     * )
     */
    public function getById(Request $request)
    {
        $data = Settings::first();
        if (is_null($data)) {
            $response = [
                'success' => false,
                'message' => 'Data not found.',
                'status' => 404
            ];
            return response()->json($response, 404);
        }

        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/setttings/update",
     *   tags={"Settings"},
     *   summary="Update",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"id"},
     *       @OA\Property(property="id", type="string"),
     *     )
     *   ),
     *   @OA\Response(response=200, description="Success",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="data", type="object"),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=404, description="Not found"),
     *   @OA\Response(response=422, description="Validation error")
     * )
     */
    public function update(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'id' => 'required',
        ]);
        if ($validator->fails()) {
            $response = [
                'success' => false,
                'message' => 'Validation Error.',
                $validator->errors(),
                'status' => 500
            ];
            return response()->json($response, 404);
        }
        $data = Settings::find($request->id)->update($request->all());

        if (is_null($data)) {
            $response = [
                'success' => false,
                'message' => 'Data not found.',
                'status' => 404
            ];
            return response()->json($response, 404);
        }
        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    public function delete(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'id' => 'required',
        ]);
        if ($validator->fails()) {
            $response = [
                'success' => false,
                'message' => 'Validation Error.',
                $validator->errors(),
                'status' => 500
            ];
            return response()->json($response, 404);
        }
        $data = Settings::find($request->id);
        if ($data) {
            $data->delete();
            $response = [
                'data' => $data,
                'success' => true,
                'status' => 200,
            ];
            return response()->json($response, 200);
        }
        $response = [
            'success' => false,
            'message' => 'Data not found.',
            'status' => 404
        ];
        return response()->json($response, 404);
    }

    public function getAll()
    {
        $data = Settings::all();
        if (is_null($data)) {
            $response = [
                'success' => false,
                'message' => 'Data not found.',
                'status' => 404
            ];
            return response()->json($response, 404);
        }

        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    public function getDefaultSettings()
    {
        $settings = Settings::take(1)->first();

        $response = [
            'data' => $settings,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Get(
     *   path="/api/v1/settings/getDefault",
     *   tags={"Settings"},
     *   summary="Get Default",
     *   @OA\Response(response=200, description="Success",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="data", type="object"),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=404, description="Not found"),
     *   @OA\Response(response=422, description="Validation error")
     * )
     */
    public function getDefault(Request $request)
    {
        $settings = Settings::first();
        $support = User::select('id', 'first_name', 'last_name')->where('type', 'admin')->first();
        $data = [
            'settings' => $settings,
            'support' => $support,
        ];

        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    public function getAppSettingsByLanguageId(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'id' => 'required',
        ]);
        if ($validator->fails()) {
            $response = [
                'success' => false,
                'message' => 'Validation Error.',
                $validator->errors(),
                'status' => 500
            ];
            return response()->json($response, 404);
        }
        $settings = Settings::take(1)->first();
        $response = [
            'data' => $settings,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    public function getSettingsForOwner()
    {
        $data = DB::table('settings')
            ->select('*')->get();
        if (is_null($data)) {
            $response = [
                'success' => false,
                'message' => 'Data not found.',
                'status' => 404
            ];
            return response()->json($response, 404);
        }

        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }
}
