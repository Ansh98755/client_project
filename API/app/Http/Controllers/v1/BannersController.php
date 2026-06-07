<?php

namespace App\Http\Controllers\v1;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Banners;
use App\Models\Category;
use App\Models\User;
use App\Models\Cities;
use App\Models\Salon;
use App\Models\ProductCategory;
use App\Models\Products;
use Validator;
use DB;

class BannersController extends Controller
{
    /**
     * @OA\Post(
     *   path="/api/v1/banners/create",
     *   tags={"Banners"},
     *   summary="Save",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"city_id", "cover", "type", "value", "from", "to", "status"},
     *       @OA\Property(property="city_id", type="string"),
     *       @OA\Property(property="cover", type="string"),
     *       @OA\Property(property="type", type="string"),
     *       @OA\Property(property="value", type="string"),
     *       @OA\Property(property="from", type="string"),
     *       @OA\Property(property="to", type="string"),
     *       @OA\Property(property="status", type="string"),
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
            'city_id' => 'required',
            'cover' => 'required',
            'type' => 'required',
            'value' => 'required',
            'from' => 'required',
            'to' => 'required',
            'status' => 'required'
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

        $data = Banners::create($request->all());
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
     * @OA\Post(
     *   path="/api/v1/banners/getById",
     *   tags={"Banners"},
     *   summary="Get By Id",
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
    public function getById(Request $request)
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

        $data = Banners::find($request->id);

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
     *   path="/api/v1/banners/update",
     *   tags={"Banners"},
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
        $data = Banners::find($request->id)->update($request->all());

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
     *   path="/api/v1/banners/destroy",
     *   tags={"Banners"},
     *   summary="Delete",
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
        $data = Banners::find($request->id);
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


    /**
     * @OA\Get(
     *   path="/api/v1/banners/getMoreData",
     *   tags={"Banners"},
     *   summary="Get More Data",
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
    public function getMoreData(Request $request)
    {
        $response = [
            'categories' => Category::all(),
            'salons' => Salon::all(),
            'individual' => User::where('type', 'individual')->get(),
            'cities' => Cities::all(),
            'product_category' => ProductCategory::all(),
            'products' => Products::all(),
            'success' => true,
            'status' => 200,
        ];
        // ProductCategory
        // Products
        return response()->json($response, 200);
    }

    /**
     * @OA\Get(
     *   path="/api/v1/banners/getAll",
     *   tags={"Banners"},
     *   summary="Get All",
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
    public function getAll()
    {
        $data = DB::table('banners')
            ->select(
                'banners.id as id',
                'banners.city_id as city_id',
                'banners.cover as cover',
                'banners.type as type',
                'banners.value as value',
                'banners.title as title',
                'banners.from as from',
                'banners.to as to',
                'banners.status as status',
                'banners.extra_field as extra_field',
                'cities.name as city_name'
            )
            ->join('cities', 'banners.city_id', 'cities.id')
            ->get();
        foreach ($data as $loop) {

            if ($loop->type == 0) {
                $loop->cateInfo = Category::find($loop->value);
            }

            if ($loop && $loop->type && $loop->type != null && $loop->type == 1) {
                $loop->individualInfo = User::where('id', $loop->value)->first();
            }

            if ($loop && $loop->type && $loop->type != null && $loop->type == 2) {
                $loop->salonInfo = Salon::where('uid', $loop->value)->first();
            }

            if ($loop && $loop->type && $loop->type != null && $loop->type == 3) {
                $loop->categoryInfo = ProductCategory::where('id', $loop->value)->first();
            }

            if ($loop && $loop->type && $loop->type != null && $loop->type == 4) {
                $loop->productInfo = Products::where('id', $loop->value)->first();
            }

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
     *   path="/api/v1/banners/getInfoById",
     *   tags={"Banners"},
     *   summary="Get Info By Id",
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
    public function getInfoById(Request $request)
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


        $data = Banners::find($request->id);

        if (is_null($data)) {
            $response = [
                'success' => false,
                'message' => 'Data not found.',
                'status' => 404
            ];
            return response()->json($response, 404);
        }

        if ($data->type == 2 || $data->type == '2') {
            $data['restInfo'] = Salon::select('id', 'name')->where('id', $data->value)->get();
        }
        if ($data->type == 3 || $data->type == '3') {
            $ids = explode(',', $data->value);
            $data['restInfo'] = Salon::select('id', 'name')->WhereIn('id', $ids)->get();
        }

        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }
}
