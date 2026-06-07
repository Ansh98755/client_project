<?php

namespace App\Http\Controllers\v1;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Services;
use Validator;
use App\Models\Category;

class ServicesController extends Controller
{
    /**
     * @OA\Post(
     *   path="/api/v1/freelancer_services/create",
     *   tags={"Services"},
     *   summary="Create a service (US 2.5: cover is optional — falls back to category default)",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"uid","name","cate_id","duration","price","off","discount","images","extra_field","status","descriptions"},
     *       @OA\Property(property="uid", type="integer", example=1),
     *       @OA\Property(property="name", type="string", example="Classic Haircut"),
     *       @OA\Property(property="cate_id", type="integer", example=1),
     *       @OA\Property(property="cover", type="string", nullable=true, description="Optional — category default used if omitted"),
     *       @OA\Property(property="duration", type="integer", example=30),
     *       @OA\Property(property="price", type="number", example=500),
     *       @OA\Property(property="off", type="integer", example=0),
     *       @OA\Property(property="discount", type="number", example=0),
     *       @OA\Property(property="images", type="string", example="[]"),
     *       @OA\Property(property="extra_field", type="string", example="{}"),
     *       @OA\Property(property="status", type="integer", example=1),
     *       @OA\Property(property="descriptions", type="string", example="A clean classic cut")
     *     )
     *   ),
     *   @OA\Response(response=200, description="Service created",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="data", type="object"),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   )
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/freelancer_services/create",
     *   tags={"Services"},
     *   summary="Save",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"uid", "name", "cate_id", "duration", "price", "off", "discount", "images", "extra_field", "status", "descriptions"},
     *       @OA\Property(property="uid", type="string"),
     *       @OA\Property(property="name", type="string"),
     *       @OA\Property(property="cate_id", type="string"),
     *       @OA\Property(property="duration", type="string"),
     *       @OA\Property(property="price", type="string"),
     *       @OA\Property(property="off", type="string"),
     *       @OA\Property(property="discount", type="string"),
     *       @OA\Property(property="images", type="string"),
     *       @OA\Property(property="extra_field", type="string"),
     *       @OA\Property(property="status", type="string"),
     *       @OA\Property(property="descriptions", type="string"),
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
            'uid'          => 'required',
            'name'         => 'required',
            'cate_id'      => 'required',
            'duration'     => 'required',
            'price'        => 'required',
            'off'          => 'required',
            'discount'     => 'required',
            'images'       => 'required',
            // cover is now optional (US 2.5 AC1)
            'extra_field'  => 'required',
            'status'       => 'required',
            'descriptions' => 'required',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 404);
        }

        $payload = $request->all();
        // US 2.5 AC1: if no custom cover, mark as default so resolution logic applies
        $payload['cover_is_default'] = empty($payload['cover']) ? 1 : 0;

        $data = Services::create($payload);
        if (is_null($data)) {
            return response()->json(['data' => $data, 'message' => 'error', 'status' => 500], 200);
        }

        // Attach resolved cover for the response
        $data->resolved_cover = $this->resolveServiceCover($data);

        return response()->json(['data' => $data, 'success' => true, 'status' => 200], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/freelancer_services/getServiceById",
     *   tags={"Services"},
     *   summary="Get Service By Id",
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
    /**
     * @OA\Post(
     *   path="/api/v1/freelancer_services/getInfo",
     *   tags={"Services"},
     *   summary="Get Service By Id",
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
    public function getServiceById(Request $request)
    {
        $validator = Validator::make($request->all(), ['id' => 'required']);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 404);
        }

        $data = Services::find($request->id);
        if (is_null($data)) {
            return response()->json(['success' => false, 'message' => 'Data not found.', 'status' => 404], 404);
        }

        // US 2.5: attach resolved cover + category info
        $this->appendServiceMeta([$data]);

        return response()->json(['data' => $data, 'success' => true, 'status' => 200], 200);
    }
    /**
     * @OA\Post(
     *   path="/api/v1/freelancer_services/getById",
     *   tags={"Services"},
     *   summary="Get By U I D",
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
    public function getByUID(Request $request)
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

        $data = Services::where('uid', $request->id)->first();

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
     *   path="/api/v1/freelancer_services/getMyServices",
     *   tags={"Services"},
     *   summary="Get My Services",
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
    /**
     * @OA\Post(
     *   path="/api/v1/freelancer_services/getFreelancerServices",
     *   tags={"Services"},
     *   summary="Get My Services",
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
    public function getMyServices(Request $request)
    {
        $validator = Validator::make($request->all(), ['id' => 'required']);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 404);
        }

        $data = Services::where('uid', $request->id)->get();

        // US 2.5: resolve cover + attach category for every service in one pass
        $this->appendServiceMeta($data);

        return response()->json(['data' => $data, 'success' => true, 'status' => 200], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/freelancer_services/update",
     *   tags={"Services"},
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
        $validator = Validator::make($request->all(), ['id' => 'required']);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 404);
        }

        $service = Services::find($request->id);
        if (is_null($service)) {
            return response()->json(['success' => false, 'message' => 'Data not found.', 'status' => 404], 404);
        }

        $payload = $request->all();

        // US 2.5 AC4: uploading a custom cover → mark not default; clearing cover → revert to default
        if (array_key_exists('cover', $payload)) {
            $payload['cover_is_default'] = empty($payload['cover']) ? 1 : 0;
        }

        $service->update($payload);
        $service = $service->fresh();
        $service->resolved_cover = $this->resolveServiceCover($service);

        return response()->json(['data' => $service, 'success' => true, 'status' => 200], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/freelancer_services/destroy",
     *   tags={"Services"},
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
        $data = Services::find($request->id);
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
     *   path="/api/v1/freelancer_services/getAll",
     *   tags={"Services"},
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
        $data = Services::all();

        // US 2.5: resolve cover for every service
        $this->appendServiceMeta($data);

        return response()->json(['data' => $data, 'success' => true, 'status' => 200], 200);
    }

    public function getActiveItem(Request $request)
    {
        $data = Services::where('status', 1)->get();

        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/freelancer_services/getByCategoryId",
     *   tags={"Services"},
     *   summary="Get By Category Id",
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"id", "uid"},
     *       @OA\Property(property="id", type="string"),
     *       @OA\Property(property="uid", type="string"),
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
    public function getByCategoryId(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'id' => 'required',
            'uid' => 'required',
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
        $data = Services::where(['cate_id' => $request->id, 'uid' => $request->uid, 'status' => 1])->get();
        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    public function importData(Request $request)
    {
    }

    // ─────────────────────────────────────────────
    // US 2.5 — Image Resolution Helper
    // ─────────────────────────────────────────────

    /**
     * Resolves the display cover for a service following the PRD fallback chain:
     * 1. Owner-uploaded custom image (cover_is_default = 0 AND cover is set)
     * 2. Category default image (categories.default_image)
     * 3. Platform generic fallback placeholder
     *
     * @param  Services  $service
     * @return string|null  resolved image filename/URL
     */
    private function resolveServiceCover(Services $service): ?string
    {
        // (1) Custom image
        if (!empty($service->cover) && $service->cover_is_default == 0) {
            return $service->cover;
        }

        // (2) Category default image
        $category = Category::find($service->cate_id);
        if ($category && !empty($category->default_image)) {
            return $category->default_image;
        }

        // (3) Platform generic fallback
        return 'default_placeholder.jpg';
    }

    /**
     * Applies resolveServiceCover to a collection/array of services and appends category data.
     */
    private function appendServiceMeta($services): void
    {
        foreach ($services as $service) {
            $service->resolved_cover = $this->resolveServiceCover($service);
            if ($service->cate_id) {
                $service->web_cates_data = Category::where('id', $service->cate_id)->first();
            }
        }
    }
}
