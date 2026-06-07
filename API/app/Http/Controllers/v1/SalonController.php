<?php

namespace App\Http\Controllers\v1;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Salon;
use App\Models\Banners;
use App\Models\Category;
use App\Models\User;
use App\Models\Cities;
use App\Models\Settings;
use App\Models\Individual;
use App\Models\Services;
use App\Models\Specialist;
use App\Models\Packages;
use App\Models\Commission;
use App\Models\Products;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\Storage;
use Validator;
use DB;
use Artisan;

class SalonController extends Controller
{
    /**
     * @OA\Post(
     *   path="/api/v1/salon/create",
     *   tags={"Salon"},
     *   summary="Save",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"uid", "name", "cover", "categories", "address", "lat", "lng", "about", "rating", "total_rating", "website", "timing", "images", "zipcode", "service_at_home", "verified", "status", "have_stylist", "in_home", "popular", "have_shop", "rate"},
     *       @OA\Property(property="uid", type="string"),
     *       @OA\Property(property="name", type="string"),
     *       @OA\Property(property="cover", type="string"),
     *       @OA\Property(property="categories", type="string"),
     *       @OA\Property(property="address", type="string"),
     *       @OA\Property(property="lat", type="string"),
     *       @OA\Property(property="lng", type="string"),
     *       @OA\Property(property="about", type="string"),
     *       @OA\Property(property="rating", type="string"),
     *       @OA\Property(property="total_rating", type="string"),
     *       @OA\Property(property="website", type="string"),
     *       @OA\Property(property="timing", type="string"),
     *       @OA\Property(property="images", type="string"),
     *       @OA\Property(property="zipcode", type="string"),
     *       @OA\Property(property="service_at_home", type="string"),
     *       @OA\Property(property="verified", type="string"),
     *       @OA\Property(property="status", type="string"),
     *       @OA\Property(property="have_stylist", type="string"),
     *       @OA\Property(property="in_home", type="string"),
     *       @OA\Property(property="popular", type="string"),
     *       @OA\Property(property="have_shop", type="string"),
     *       @OA\Property(property="rate", type="string"),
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
            'uid' => 'required',
            'name' => 'required',
            'cover' => 'required',
            'categories' => 'required',
            'address' => 'required',
            'lat' => 'required',
            'lng' => 'required',
            'about' => 'required',
            'rating' => 'required',
            'total_rating' => 'required',
            'website' => 'required',
            'timing' => 'required',
            'images' => 'required',
            'zipcode' => 'required',
            'service_at_home' => 'required',
            'verified' => 'required',
            'status' => 'required',
            'have_stylist' => 'required',
            'in_home' => 'required',
            'popular' => 'required',
            'have_shop' => 'required',
            'rate' => 'required',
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

        $data = Salon::create($request->all());
        if (is_null($data)) {
            $response = [
                'data' => $data,
                'message' => 'error',
                'status' => 500,
            ];
            return response()->json($response, 200);
        }
        Commission::create([
            'uid' => $request->uid,
            'rate' => $request->rate,
            'status' => 1,
        ]);
        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/getById",
     *   tags={"Salon"},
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

        $data = Salon::where('uid', $request->id)->first();
        if ($data && $data->categories && $data->categories != null) {
            $ids = explode(',', $data->categories);
            $cats = Category::WhereIn('id', $ids)->get();
            $data->web_cates_data = $cats;
        }
        if ($data && $data->cid && $data->cid != null) {
            $data->city_data = Cities::find($data->cid);
        }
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
     *   path="/api/v1/salon/getSearchResult",
     *   tags={"Salon"},
     *   summary="Get Search Result",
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
    public function getSearchResult(Request $request)
    {
        $str = "";
        if ($request->has('param') && $request->has('lat') && $request->has('lng')) {
            $str = $request->param;
            $lat = $request->lat;
            $lng = $request->lng;
        }
        $searchQuery = Settings::select('allowDistance', 'searchResultKind')->first();
        $categories = Category::where(['status' => 1])->get();
        if ($searchQuery->searchResultKind == 1) {
            $values = 3959; // miles
            $distanceType = 'miles';
        } else {
            $values = 6371; // km
            $distanceType = 'km';
        }

        $salon = Salon::select(DB::raw('salon.id as id,salon.uid as uid,salon.name as name,salon.rating as rating,
        salon.total_rating as total_rating,salon.address as address,salon.cover as cover,salon.lat as salon_lat,salon.lng as salon_lng, ( ' . $values . ' * acos( cos( radians(' . $lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $lng . ') ) + sin( radians(' . $lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where('salon.name', 'like', '%' . $str . '%')
            ->where(['salon.status' => 1, 'salon.in_home' => 1])
            ->get();

        $freelancer = Individual::select(DB::raw('individual.id as id,individual.uid as uid,individual.categories,individual.lat as lat,individual.lng as lng,users.first_name as first_name,users.last_name as last_name,users.cover as cover, ( ' . $values . ' * acos( cos( radians(' . $lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $lng . ') ) + sin( radians(' . $lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->join('users', 'individual.uid', 'users.id')
            ->where('users.first_name', 'like', '%' . $str . '%')
            ->where(['individual.status' => 1, 'individual.in_home' => 1])
            ->get();
        foreach ($freelancer as $loop) {
            $loop->distance = round($loop->distance, 2);
        }
        foreach ($salon as $loop) {
            $loop->distance = round($loop->distance, 2);
        }
        $response = [
            'salon' => $salon,
            'individual' => $freelancer,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/getHomeData",
     *   tags={"Salon"},
     *   summary="Get Home Data",
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"lat", "lng"},
     *       @OA\Property(property="lat", type="string"),
     *       @OA\Property(property="lng", type="string"),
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
    public function getHomeData(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'lat' => 'required',
            'lng' => 'required',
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
        $searchQuery = Settings::select('allowDistance', 'searchResultKind')->first();
        $categories = Category::where(['status' => 1])->get();
        if ($searchQuery->searchResultKind == 1) {
            $values = 3959; // miles
            $distanceType = 'miles';
        } else {
            $values = 6371; // km
            $distanceType = 'km';
        }

        $salon = Salon::select(DB::raw('salon.id as id,salon.uid as uid,salon.name as name,salon.rating as rating,
        salon.total_rating as total_rating,salon.address as address,salon.cover as cover,salon.lat as salon_lat,salon.lng as salon_lng, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['salon.status' => 1, 'salon.in_home' => 1])
            ->get();

        $freelancer = Individual::select(DB::raw('individual.id as id,individual.uid as uid,individual.lat as lat,individual.lng as lng, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['individual.status' => 1, 'individual.in_home' => 1])
            ->get();
        foreach ($freelancer as $loop) {
            $loop->userInfo = User::select('first_name', 'last_name', 'cover')->find($loop->uid);
        }

        $categories = Category::where('status', 1)->get();

        $cities = Cities::select(DB::raw('cities.id as id,cities.name as name, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['cities.status' => 1])
            ->first();
        $banners = [];
        if (isset($cities) && $cities) {
            $banners = Banners::where('city_id', $cities->id)->get();
        }
        $salonUID = $salon->pluck('uid')->toArray();
        $freelancerUID = $freelancer->pluck('uid')->toArray();
        $uidArray = Arr::collapse([$salonUID, $freelancerUID]);
        $products = Products::where('in_home', 1)->WhereIn('freelacer_id', $uidArray)->limit(10)->get();
        $response = [
            'salon' => $salon,
            'categories' => $categories,
            'individual' => $freelancer,
            'cities' => $cities,
            'banners' => $banners,
            'products' => $products,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/getHomeDataWeb",
     *   tags={"Salon"},
     *   summary="Get Home Data Web",
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"lat", "lng"},
     *       @OA\Property(property="lat", type="string"),
     *       @OA\Property(property="lng", type="string"),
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
    public function getHomeDataWeb(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'lat' => 'required',
            'lng' => 'required',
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
        $searchQuery = Settings::select('allowDistance', 'searchResultKind')->first();
        $categories = Category::where(['status' => 1])->get();
        if ($searchQuery->searchResultKind == 1) {
            $values = 3959; // miles
            $distanceType = 'miles';
        } else {
            $values = 6371; // km
            $distanceType = 'km';
        }

        $salon = Salon::select(DB::raw('salon.id as id,salon.uid as uid,salon.name as name,salon.rating as rating,
        salon.total_rating as total_rating,salon.address as address,salon.cover as cover,salon.lat as salon_lat,salon.lng as salon_lng,salon.categories, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['salon.status' => 1, 'salon.in_home' => 1])
            ->get();
        foreach ($salon as $loop) {
            $ids = explode(',', $loop->categories);
            $loop->categories = Category::select('id', 'name', 'cover')->WhereIn('id', $ids)->get();
        }

        $freelancer = Individual::select(DB::raw('individual.id as id,individual.fee_start as fee_start,individual.categories,individual.total_rating as total_rating,individual.rating as rating,individual.uid as uid,individual.lat as lat,individual.lng as lng, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['individual.status' => 1, 'individual.in_home' => 1])
            ->get();
        foreach ($freelancer as $loop) {
            $loop->userInfo = User::select('first_name', 'last_name', 'cover')->find($loop->uid);
            $ids = explode(',', $loop->categories);
            $loop->categories = Category::select('id', 'name', 'cover')->WhereIn('id', $ids)->get();
        }
        // foreach($freelancer as $loop){
        //     $loop->userInfo = User::select('first_name','last_name','cover')->find($loop->uid);
        // }

        $categories = Category::where('status', 1)->get();

        $cities = Cities::select(DB::raw('cities.id as id,cities.name as name, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['cities.status' => 1])
            ->first();
        $banners = [];
        if (isset($cities) && $cities) {
            $banners = Banners::where('city_id', $cities->id)->get();
        }
        $salonUID = $salon->pluck('uid')->toArray();
        $freelancerUID = $freelancer->pluck('uid')->toArray();
        $uidArray = Arr::collapse([$salonUID, $freelancerUID]);
        $products = Products::where('in_home', 1)->WhereIn('freelacer_id', $uidArray)->limit(10)->get();
        $response = [
            'salon' => $salon,
            'categories' => $categories,
            'individual' => $freelancer,
            'cities' => $cities,
            'banners' => $banners,
            'products' => $products,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/getTopFreelancer",
     *   tags={"Salon"},
     *   summary="Get Top Freelancer",
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"lat", "lng"},
     *       @OA\Property(property="lat", type="string"),
     *       @OA\Property(property="lng", type="string"),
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
    public function getTopFreelancer(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'lat' => 'required',
            'lng' => 'required',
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
        $searchQuery = Settings::select('allowDistance', 'searchResultKind')->first();
        $categories = Category::where(['status' => 1])->get();
        if ($searchQuery->searchResultKind == 1) {
            $values = 3959; // miles
            $distanceType = 'miles';
        } else {
            $values = 6371; // km
            $distanceType = 'km';
        }

        $data = Individual::select(DB::raw('individual.id as id,individual.uid as uid,individual.categories,individual.fee_start as fee_start,
        individual.rating as rating,individual.total_rating as total_rating, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['individual.status' => 1, 'individual.in_home' => 1])
            ->get();
        foreach ($data as $loop) {
            $loop->userInfo = User::select('first_name', 'last_name', 'cover')->find($loop->uid);
            $ids = explode(',', $loop->categories);
            $loop->categories = Category::select('id', 'name', 'cover')->WhereIn('id', $ids)->get();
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
     *   path="/api/v1/salon/getTopSalon",
     *   tags={"Salon"},
     *   summary="Get Top Salon",
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"lat", "lng"},
     *       @OA\Property(property="lat", type="string"),
     *       @OA\Property(property="lng", type="string"),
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
    public function getTopSalon(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'lat' => 'required',
            'lng' => 'required',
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
        $searchQuery = Settings::select('allowDistance', 'searchResultKind')->first();
        $categories = Category::where(['status' => 1])->get();
        if ($searchQuery->searchResultKind == 1) {
            $values = 3959; // miles
            $distanceType = 'miles';
        } else {
            $values = 6371; // km
            $distanceType = 'km';
        }

        $data = Salon::select(DB::raw('salon.id as id,salon.uid as uid,salon.name as name,salon.rating as rating,
        salon.total_rating as total_rating,salon.address as address,salon.cover as cover,salon.categories as categories, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['salon.status' => 1, 'salon.in_home' => 1])
            ->get();

        foreach ($data as $loop) {
            $ids = explode(',', $loop->categories);
            $loop->categories = Category::select('id', 'name', 'cover')->WhereIn('id', $ids)->get();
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
     *   path="/api/v1/salon/getDataFromCategory",
     *   tags={"Salon"},
     *   summary="Get Data From Category",
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"lat", "lng", "id"},
     *       @OA\Property(property="lat", type="string"),
     *       @OA\Property(property="lng", type="string"),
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
    public function getDataFromCategory(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'lat' => 'required',
            'lng' => 'required',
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
        $searchQuery = Settings::select('allowDistance', 'searchResultKind')->first();
        $categories = Category::where(['status' => 1])->get();
        if ($searchQuery->searchResultKind == 1) {
            $values = 3959; // miles
            $distanceType = 'miles';
        } else {
            $values = 6371; // km
            $distanceType = 'km';
        }

        $salon = Salon::select(DB::raw('salon.id as id,salon.uid as uid,salon.name as name,salon.rating as rating,
        salon.total_rating as total_rating,salon.address as address,salon.cover as cover,salon.categories, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['salon.status' => 1, 'salon.in_home' => 1])
            ->whereRaw("find_in_set('" . $request->id . "',salon.categories)")
            ->get();
        foreach ($salon as $loop) {
            $ids = explode(',', $loop->categories);
            $loop->categories = Category::select('id', 'name', 'cover')->WhereIn('id', $ids)->get();
        }

        $freelancer = Individual::select(DB::raw('individual.id as id,individual.uid as uid,individual.categories, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['individual.status' => 1, 'individual.in_home' => 1])
            ->whereRaw("find_in_set('" . $request->id . "',individual.categories)")
            ->get();
        foreach ($freelancer as $loop) {
            $loop->userInfo = User::select('first_name', 'last_name', 'cover')->find($loop->uid);
            $ids = explode(',', $loop->categories);
            $loop->categories = Category::select('id', 'name', 'cover')->WhereIn('id', $ids)->get();
        }

        $response = [
            'salon' => $salon,
            'individual' => $freelancer,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/getDataFromCategoryWeb",
     *   tags={"Salon"},
     *   summary="Get Data From Category Web",
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"lat", "lng", "id"},
     *       @OA\Property(property="lat", type="string"),
     *       @OA\Property(property="lng", type="string"),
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
    public function getDataFromCategoryWeb(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'lat' => 'required',
            'lng' => 'required',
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
        $searchQuery = Settings::select('allowDistance', 'searchResultKind')->first();
        $categories = Category::where(['status' => 1])->get();
        if ($searchQuery->searchResultKind == 1) {
            $values = 3959; // miles
            $distanceType = 'miles';
        } else {
            $values = 6371; // km
            $distanceType = 'km';
        }

        $salon = Salon::select(DB::raw('salon.id as id,salon.uid as uid,salon.name as name,salon.rating as rating,
        salon.total_rating as total_rating,salon.address as address,salon.cover as cover,salon.categories, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['salon.status' => 1, 'salon.in_home' => 1])
            ->whereRaw("find_in_set('" . $request->id . "',salon.categories)")
            ->get();
        foreach ($salon as $loop) {
            $ids = explode(',', $loop->categories);
            $loop->categories = Category::select('id', 'name', 'cover')->WhereIn('id', $ids)->get();
        }

        $freelancer = Individual::select(DB::raw('individual.id as id,individual.uid as uid,individual.categories,individual.fee_start as fee_start,
        individual.rating as rating,individual.total_rating as total_rating, ( ' . $values . ' * acos( cos( radians(' . $request->lat . ') ) * cos( radians( lat ) ) * cos( radians( lng ) - radians(' . $request->lng . ') ) + sin( radians(' . $request->lat . ') ) * sin( radians( lat ) ) ) ) AS distance'))
            ->having('distance', '<', (int) $searchQuery->allowDistance)
            ->orderBy('distance')
            ->where(['individual.status' => 1, 'individual.in_home' => 1])
            ->whereRaw("find_in_set('" . $request->id . "',individual.categories)")
            ->get();
        foreach ($freelancer as $loop) {
            $loop->userInfo = User::select('first_name', 'last_name', 'cover')->find($loop->uid);
            $ids = explode(',', $loop->categories);
            $loop->categories = Category::select('id', 'name', 'cover')->WhereIn('id', $ids)->get();
        }

        $response = [
            'salon' => $salon,
            'individual' => $freelancer,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/update",
     *   tags={"Salon"},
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
        $data = Salon::find($request->id)->update($request->all());
        Commission::where('uid', $request->uid)->update(['rate' => $request->rate]);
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
     *   path="/api/v1/salon/destroy",
     *   tags={"Salon"},
     *   summary="Delete",
     *   security={{"bearerAuth":{}}},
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
    public function delete(Request $request)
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
        $data = Salon::find($request->id);
        $data2 = User::find($request->uid);
        DB::table('commission')->where('uid', $request->uid)->delete();
        if ($data && $data2) {
            $data->delete();
            $data2->delete();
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
     *   path="/api/v1/salon/getAll",
     *   tags={"Salon"},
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
        $data = Salon::all();

        if (is_null($data)) {
            $response = [
                'success' => false,
                'message' => 'Data not found.',
                'status' => 404
            ];
            return response()->json($response, 404);
        }
        foreach ($data as $loop) {
            if ($loop && $loop->categories && $loop->categories != null) {
                $ids = explode(',', $loop->categories);
                $cats = Category::WhereIn('id', $ids)->get();
                $loop->web_cates_data = $cats;
            }
            if ($loop && $loop->cid && $loop->cid != null) {
                $loop->city_data = Cities::find($loop->cid);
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
     * @OA\Get(
     *   path="/api/v1/salon/getListForOffers",
     *   tags={"Salon"},
     *   summary="Get List For Offers",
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
    public function getListForOffers(Request $request)
    {
        $salon = Salon::all();
        $individuals = DB::table('individual')
            ->select('individual.*', 'users.first_name as first_name', 'users.last_name as last_name')
            ->join('users', 'individual.uid', 'users.id')
            ->get();
        $data = [];

        foreach ($salon as $row) {
            array_push($data, (object) [
                'name' => $row->name,
                'id' => $row->uid,
            ]);
        }

        foreach ($individuals as $row) {
            array_push($data, (object) [
                'name' => $row->first_name . ' ' . $row->last_name,
                'id' => $row->uid,
            ]);
        }
        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    public function getActiveCities(Request $request)
    {
        $data = Salon::where('status', 1)->get();
        $response = [
            'data' => $data,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    public function importData(Request $request)
    {
        $request->validate([
            "csv_file" => "required",
        ]);
        $file = $request->file("csv_file");
        $csvData = file_get_contents($file);
        $rows = array_map("str_getcsv", explode("\n", $csvData));
        $header = array_shift($rows);
        foreach ($rows as $row) {
            if (isset($row[0])) {
                if ($row[0] != "") {

                    if (count($header) == count($row)) {
                        $row = array_combine($header, $row);
                        $insertInfo = array(
                            'id' => $row['id'],
                            'name' => $row['name'],
                            'lat' => $row['lat'],
                            'lng' => $row['lng'],
                            'status' => $row['status'],
                        );
                        $checkLead = Salon::where("id", "=", $row["id"])->first();
                        if (!is_null($checkLead)) {
                            DB::table('cities')->where("id", "=", $row["id"])->update($insertInfo);
                        } else {
                            DB::table('cities')->insert($insertInfo);
                        }
                    }
                }
            }
        }
        $response = [
            'data' => 'Done',
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/salonDetails",
     *   tags={"Salon"},
     *   summary="Salon Details",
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
    public function salonDetails(Request $request)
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
        $data = Salon::where('uid', $request->id)->first();
        $userInfo = User::where('id', $request->id)->first();
        $data['email'] = $userInfo->email;
        $data['mobile'] = $userInfo->mobile;
        $services = Services::select('cate_id')->where(['uid' => $request->id, 'status' => 1])->get()->pluck('cate_id');
        $specialist = Specialist::where('salon_uid', $request->id)->get();
        $categories = Category::where('status', 1)->WhereIn('id', $services)->get();
        foreach ($categories as $loop) {
            $loop->services = Services::where(['status' => 1, 'cate_id' => $loop->id, 'uid' => $request->id])->count();
        }
        $packages = Packages::where('uid', $request->id)->get();
        $response = [
            'data' => $data,
            'categories' => $categories,
            'specialist' => $specialist,
            'packages' => $packages,
            'success' => true,
            'status' => 200,
        ];
        return response()->json($response, 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/getByIdAdmin",
     *   tags={"Salon"},
     *   summary="Get By Id Admin",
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
    public function getByIdAdmin(Request $request)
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

        $data = Salon::where('uid', $request->id)->first();
        $data->makeVisible(['extra_field']);
        if ($data && $data->categories && $data->categories != null) {
            $ids = explode(',', $data->categories);
            $cats = Category::WhereIn('id', $ids)->get();
            $data->web_cates_data = $cats;
        }
        if ($data && $data->cid && $data->cid != null) {
            $data->city_data = Cities::find($data->cid);
        }
        $commission = Commission::where('uid', $request->id)->first();
        if ($commission && $commission->uid && $commission->uid != null && $commission->rate && $commission->rate != null) {
            $data->commission = $commission;
        }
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

    // ─────────────────────────────────────────────
    // US 1.7 — Signup Process & Shop Image Upload
    // ─────────────────────────────────────────────

    /**
     * @OA\Post(
     *   path="/api/v1/salon/updateSignupStep",
     *   tags={"Salon"},
     *   summary="Save progress for a signup step (US 1.7)",
     *   description="Auto-saves the last completed signup step (1–8). Marks profile_complete=1 when step 7 is done.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id","step"},
     *       @OA\Property(property="salon_id", type="integer", example=1),
     *       @OA\Property(property="step", type="integer", minimum=1, maximum=8, example=5)
     *     )
     *   ),
     *   @OA\Response(response=200, description="Step saved",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="signup_step", type="integer", example=5),
     *       @OA\Property(property="profile_complete", type="integer", example=0),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=404, description="Salon not found"),
     *   @OA\Response(response=422, description="Validation error")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/salon/updateSignupStep",
     *   tags={"Salon"},
     *   summary="Update Signup Step",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id", "step"},
     *       @OA\Property(property="salon_id", type="integer"),
     *       @OA\Property(property="step", type="integer", minimum=1, maximum=8),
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
    public function updateSignupStep(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'salon_id' => 'required|integer',
            'step'     => 'required|integer|min:1|max:8',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', 'errors' => $validator->errors(), 'status' => 422], 422);
        }

        $salon = Salon::where('uid', $request->salon_id)->orWhere('id', $request->salon_id)->first();
        if (!$salon) {
            return response()->json(['success' => false, 'message' => 'Salon not found.', 'status' => 404], 404);
        }

        $profileComplete = ($request->step >= 7) ? 1 : 0;
        $salon->update([
            'signup_step'      => $request->step,
            'profile_complete' => $profileComplete,
        ]);

        return response()->json([
            'success'          => true,
            'signup_step'      => $salon->fresh()->signup_step,
            'profile_complete' => $salon->fresh()->profile_complete,
            'status'           => 200,
        ], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/getSignupStatus",
     *   tags={"Salon"},
     *   summary="Get current signup step & verification status (US 1.7)",
     *   description="Returns signup_step, profile_complete, verified, and verification_note for a salon.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id"},
     *       @OA\Property(property="salon_id", type="integer", example=1)
     *     )
     *   ),
     *   @OA\Response(response=200, description="Signup status",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="data", type="object",
     *         @OA\Property(property="signup_step", type="integer", example=5),
     *         @OA\Property(property="profile_complete", type="integer", example=0),
     *         @OA\Property(property="verified", type="integer", example=0, description="0=pending, 1=approved, 2=rejected"),
     *         @OA\Property(property="verification_note", type="string", nullable=true)
     *       ),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=404, description="Salon not found")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/salon/getSignupStatus",
     *   tags={"Salon"},
     *   summary="Get Signup Status",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id"},
     *       @OA\Property(property="salon_id", type="integer"),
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
    public function getSignupStatus(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'salon_id' => 'required|integer',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', 'errors' => $validator->errors(), 'status' => 422], 422);
        }

        $salon = Salon::where('uid', $request->salon_id)->orWhere('id', $request->salon_id)->first();
        if (!$salon) {
            return response()->json(['success' => false, 'message' => 'Salon not found.', 'status' => 404], 404);
        }

        return response()->json([
            'data' => [
                'signup_step'       => (int) $salon->signup_step,
                'profile_complete'  => (int) $salon->profile_complete,
                'verified'          => (int) $salon->verified,
                'verification_note' => $salon->verification_note,
            ],
            'success' => true,
            'status'  => 200,
        ], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/updateVerification",
     *   tags={"Salon"},
     *   summary="Admin: approve or reject a salon (US 1.7 Step 8)",
     *   description="Sets verified = 1 (approved) or 2 (rejected) with optional rejection note.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id","verified"},
     *       @OA\Property(property="salon_id", type="integer", example=1),
     *       @OA\Property(property="verified", type="integer", enum={0,1,2}, example=1),
     *       @OA\Property(property="verification_note", type="string", nullable=true, example="Missing required documents")
     *     )
     *   ),
     *   @OA\Response(response=200, description="Verification status updated"),
     *   @OA\Response(response=404, description="Salon not found")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/salon/updateVerification",
     *   tags={"Salon"},
     *   summary="Update Verification",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id", "verified"},
     *       @OA\Property(property="salon_id", type="integer"),
     *       @OA\Property(property="verified", type="string"),
     *       @OA\Property(property="verification_note", type="string", maximum=1000, nullable=true),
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
    public function updateVerification(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'salon_id'          => 'required|integer',
            'verified'          => 'required|in:0,1,2',
            'verification_note' => 'nullable|string|max:1000',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', 'errors' => $validator->errors(), 'status' => 422], 422);
        }

        $salon = Salon::where('uid', $request->salon_id)->orWhere('id', $request->salon_id)->first();
        if (!$salon) {
            return response()->json(['success' => false, 'message' => 'Salon not found.', 'status' => 404], 404);
        }

        $salon->update([
            'verified'          => $request->verified,
            'verification_note' => $request->verification_note,
        ]);

        $labels = [0 => 'Pending', 1 => 'Approved', 2 => 'Rejected'];
        return response()->json([
            'data'    => $salon->fresh(),
            'message' => 'Salon ' . ($labels[$request->verified] ?? 'Updated') . ' successfully.',
            'success' => true,
            'status'  => 200,
        ], 200);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // US 1.7 — Shop Image Upload  (AC 1–8)
    // ─────────────────────────────────────────────────────────────────────────

    /**
     * @OA\Post(
     *   path="/api/v1/salon/uploadShopImages",
     *   tags={"Salon"},
     *   summary="Upload shop images during or after signup (US 1.7 Step 5)",
     *   description="Accepts 1–8 images (JPG/PNG/WEBP, ≤5 MB each, min 800×600 px). The first image in the upload becomes the cover. Existing images are preserved; new ones are appended until the 8-slot limit. Storage path: salon_images/{salon_id}/{timestamp}_{hash}.{ext}.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\MediaType(mediaType="multipart/form-data",
     *       @OA\Schema(
     *         required={"salon_id","images"},
     *         @OA\Property(property="salon_id", type="integer", example=1),
     *         @OA\Property(property="images", type="array", @OA\Items(type="string", format="binary")),
     *         @OA\Property(property="set_cover_index", type="integer", example=0, description="0-based index of the uploaded image to set as cover (default 0 = first)")
     *       )
     *     )
     *   ),
     *   @OA\Response(response=200, description="Images uploaded",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="cover", type="string", example="salon_images/1/1712345678_abc123.jpg"),
     *       @OA\Property(property="images", type="array", @OA\Items(type="string")),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=422, description="Validation error"),
     *   @OA\Response(response=404, description="Salon not found")
     * )
     */
    public function uploadShopImages(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'salon_id'        => 'required|integer',
            'images'          => 'required|array|min:1',
            'images.*'        => 'required|file|mimes:jpg,jpeg,png,webp|max:5120',
            'set_cover_index' => 'nullable|integer|min:0',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', 'errors' => $validator->errors(), 'status' => 422], 422);
        }

        $salon = Salon::where('uid', $request->salon_id)->orWhere('id', $request->salon_id)->first();
        if (!$salon) {
            return response()->json(['success' => false, 'message' => 'Salon not found.', 'status' => 404], 404);
        }

        // Decode existing gallery (cover excluded from the images JSON array)
        $existingImages = [];
        if (!empty($salon->images)) {
            $decoded = json_decode($salon->images, true);
            if (is_array($decoded)) {
                $existingImages = $decoded;
            }
        }
        // Include current cover in total count
        $currentCount = count($existingImages) + (!empty($salon->cover) ? 1 : 0);
        $incoming     = $request->file('images');

        if (($currentCount + count($incoming)) > 8) {
            return response()->json([
                'success' => false,
                'message' => 'Maximum 8 shop images allowed. You currently have ' . $currentCount . ' and are trying to add ' . count($incoming) . '.',
                'status'  => 422,
            ], 422);
        }

        // Validate minimum resolution for every file
        foreach ($incoming as $index => $file) {
            $size = @getimagesize($file->getPathname());
            if ($size === false || $size[0] < 800 || $size[1] < 600) {
                return response()->json([
                    'success' => false,
                    'message' => 'Image ' . ($index + 1) . ' does not meet the minimum resolution of 800×600 px.',
                    'status'  => 422,
                ], 422);
            }
        }

        Artisan::call('storage:link', []);
        $folder       = 'salon_images/' . $salon->id;
        $coverIndex   = (int) ($request->set_cover_index ?? 0);
        $uploadedPaths = [];

        foreach ($incoming as $i => $file) {
            $ext      = strtolower($file->getClientOriginalExtension());
            $hash     = substr(md5(uniqid($i, true)), 0, 8);
            $filename = time() . '_' . $hash . '.' . $ext;
            $file->storeAs($folder, $filename, 'public');
            $uploadedPaths[] = $folder . '/' . $filename;
        }

        // First upload with no prior cover → the designated index becomes cover
        // Subsequent uploads → append to gallery; cover stays unless set_cover_index is passed
        $newCover  = $salon->cover;
        $newImages = $existingImages;

        if (empty($newCover)) {
            // No existing cover — set cover from the designated index
            $newCover = $uploadedPaths[$coverIndex] ?? $uploadedPaths[0];
            foreach ($uploadedPaths as $idx => $path) {
                if ($idx !== $coverIndex) {
                    $newImages[] = $path;
                }
            }
        } else {
            // Cover already set — check if caller wants to promote a new image
            if ($request->has('set_cover_index') && isset($uploadedPaths[$coverIndex])) {
                // Push old cover back into gallery and set new one
                $newImages[] = $newCover;
                $newCover    = $uploadedPaths[$coverIndex];
                foreach ($uploadedPaths as $idx => $path) {
                    if ($idx !== $coverIndex) {
                        $newImages[] = $path;
                    }
                }
            } else {
                // Append all uploaded images to gallery
                foreach ($uploadedPaths as $path) {
                    $newImages[] = $path;
                }
            }
        }

        $salon->update([
            'cover'  => $newCover,
            'images' => json_encode(array_values($newImages)),
        ]);

        return response()->json([
            'success' => true,
            'cover'   => $newCover,
            'images'  => $newImages,
            'status'  => 200,
        ], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/deleteShopImage",
     *   tags={"Salon"},
     *   summary="Delete a shop image (US 1.7 AC 3)",
     *   description="Removes an image from the salon gallery. The cover image cannot be deleted unless at least one other image is present; in that case the next gallery image is promoted to cover automatically.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id","image_path"},
     *       @OA\Property(property="salon_id", type="integer", example=1),
     *       @OA\Property(property="image_path", type="string", example="salon_images/1/1712345678_abc123.jpg")
     *     )
     *   ),
     *   @OA\Response(response=200, description="Image deleted",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="cover", type="string"),
     *       @OA\Property(property="images", type="array", @OA\Items(type="string")),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=422, description="Validation / business rule error"),
     *   @OA\Response(response=404, description="Salon or image not found")
     * )
     */
    public function deleteShopImage(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'salon_id'   => 'required|integer',
            'image_path' => 'required|string',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', 'errors' => $validator->errors(), 'status' => 422], 422);
        }

        $salon = Salon::where('uid', $request->salon_id)->orWhere('id', $request->salon_id)->first();
        if (!$salon) {
            return response()->json(['success' => false, 'message' => 'Salon not found.', 'status' => 404], 404);
        }

        $existingImages = [];
        if (!empty($salon->images)) {
            $decoded = json_decode($salon->images, true);
            if (is_array($decoded)) {
                $existingImages = $decoded;
            }
        }

        $targetPath  = $request->image_path;
        $isCover     = ($salon->cover === $targetPath);
        $inGallery   = in_array($targetPath, $existingImages, true);

        if (!$isCover && !$inGallery) {
            return response()->json(['success' => false, 'message' => 'Image not found in this salon gallery.', 'status' => 404], 404);
        }

        $newCover  = $salon->cover;
        $newImages = $existingImages;

        if ($isCover) {
            if (empty($existingImages)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Cannot delete the cover photo when there are no other images. Upload another image first.',
                    'status'  => 422,
                ], 422);
            }
            // Promote first gallery image to cover
            $newCover  = array_shift($newImages);
        } else {
            // Remove from gallery
            $newImages = array_values(array_filter($newImages, fn($p) => $p !== $targetPath));
        }

        // Delete the physical file from storage
        Storage::disk('public')->delete($targetPath);

        $salon->update([
            'cover'  => $newCover,
            'images' => json_encode(array_values($newImages)),
        ]);

        return response()->json([
            'success' => true,
            'cover'   => $newCover,
            'images'  => $newImages,
            'status'  => 200,
        ], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/salon/reorderShopImages",
     *   tags={"Salon"},
     *   summary="Reorder shop gallery images (US 1.7 AC 3)",
     *   description="Accepts the full desired order as an array of image paths. The first element becomes the new cover. All paths must already belong to this salon.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id","images"},
     *       @OA\Property(property="salon_id", type="integer", example=1),
     *       @OA\Property(property="images", type="array", @OA\Items(type="string"), description="Full ordered list including cover; first element = new cover")
     *     )
     *   ),
     *   @OA\Response(response=200, description="Images reordered",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="cover", type="string"),
     *       @OA\Property(property="images", type="array", @OA\Items(type="string")),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=422, description="Validation / unknown image error"),
     *   @OA\Response(response=404, description="Salon not found")
     * )
     */
    public function reorderShopImages(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'salon_id' => 'required|integer',
            'images'   => 'required|array|min:1|max:8',
            'images.*' => 'required|string',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', 'errors' => $validator->errors(), 'status' => 422], 422);
        }

        $salon = Salon::where('uid', $request->salon_id)->orWhere('id', $request->salon_id)->first();
        if (!$salon) {
            return response()->json(['success' => false, 'message' => 'Salon not found.', 'status' => 404], 404);
        }

        // Build the full known set for this salon (cover + gallery)
        $knownImages = [];
        if (!empty($salon->cover)) {
            $knownImages[] = $salon->cover;
        }
        if (!empty($salon->images)) {
            $decoded = json_decode($salon->images, true);
            if (is_array($decoded)) {
                $knownImages = array_merge($knownImages, $decoded);
            }
        }

        // Validate that every path in the new order belongs to this salon
        $incoming = $request->images;
        $unknown  = array_diff($incoming, $knownImages);
        if (!empty($unknown)) {
            return response()->json([
                'success' => false,
                'message' => 'Unknown image paths detected: ' . implode(', ', array_values($unknown)),
                'status'  => 422,
            ], 422);
        }

        $newCover  = $incoming[0];
        $newImages = array_values(array_slice($incoming, 1));

        $salon->update([
            'cover'  => $newCover,
            'images' => json_encode($newImages),
        ]);

        return response()->json([
            'success' => true,
            'cover'   => $newCover,
            'images'  => $newImages,
            'status'  => 200,
        ], 200);
    }
}
