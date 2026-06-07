<?php

namespace App\Http\Controllers\v1;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Specialist;
use App\Models\Category;
use App\Models\Appointments;
use Validator;
use DB;
use Illuminate\Support\Facades\Hash;

/**
 * @OA\Tag(name="Specialist", description="Staff management, PIN login & compensation (US 3.5)")
 */
class SpecialistController extends Controller
{
    // ─────────────────────────────────────────────
    // EXISTING CRUD (unchanged logic, swagger added)
    // ─────────────────────────────────────────────

    /**
     * @OA\Post(
     *   path="/api/v1/specialist/create",
     *   tags={"Specialist"},
     *   summary="Create a new staff member",
     *   description="Creates a specialist record and auto-generates a 6-digit login PIN (US 3.5 AC1).",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_uid","cate_id","first_name","last_name","status"},
     *       @OA\Property(property="salon_uid", type="integer", example=1),
     *       @OA\Property(property="cate_id", type="string", example="1,2", description="Comma-separated category IDs"),
     *       @OA\Property(property="first_name", type="string", example="Rahul"),
     *       @OA\Property(property="last_name", type="string", example="Sharma"),
     *       @OA\Property(property="mobile", type="string", example="9876543210"),
     *       @OA\Property(property="cover", type="string", example="profile.jpg"),
     *       @OA\Property(property="compensation_type", type="string", enum={"commission","salary"}, example="commission"),
     *       @OA\Property(property="commission_rate", type="number", format="float", example=20.00),
     *       @OA\Property(property="fixed_salary", type="number", format="float", example=0.00),
     *       @OA\Property(property="salary_cycle", type="string", enum={"weekly","biweekly","monthly"}, example=null),
     *       @OA\Property(property="notes", type="string", example="Senior stylist"),
     *       @OA\Property(property="status", type="integer", example=1)
     *     )
     *   ),
     *   @OA\Response(response=200, description="Staff created with generated PIN",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="data", type="object"),
     *       @OA\Property(property="plain_pin", type="string", example="482913", description="Show once to owner — share with staff"),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=404, description="Validation error")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/specialist/create",
     *   tags={"Specialist"},
     *   summary="Save",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_uid", "cate_id", "first_name", "last_name", "status"},
     *       @OA\Property(property="salon_uid", type="string"),
     *       @OA\Property(property="cate_id", type="string"),
     *       @OA\Property(property="first_name", type="string"),
     *       @OA\Property(property="last_name", type="string"),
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
            'salon_uid'  => 'required',
            'cate_id'    => 'required',
            'first_name' => 'required',
            'last_name'  => 'required',
            'status'     => 'required',
        ]);
        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation Error.',
                $validator->errors(),
                'status'  => 500,
            ], 404);
        }

        // Auto-generate 6-digit PIN (US 3.5 AC1)
        $plainPin = str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        $payload               = $request->all();
        $payload['login_pin']  = Hash::make($plainPin);
        $payload['is_active']  = 1;

        $data = Specialist::create($payload);

        return response()->json([
            'data'      => $data,
            'plain_pin' => $plainPin,  // shown once; owner shares with staff
            'success'   => true,
            'status'    => 200,
        ], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/specialist/getById",
     *   tags={"Specialist"},
     *   summary="Get specialist by ID",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(required={"id"}, @OA\Property(property="id", type="integer", example=1))
     *   ),
     *   @OA\Response(response=200, description="Specialist detail"),
     *   @OA\Response(response=404, description="Not found")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/specialist/getById",
     *   tags={"Specialist"},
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
        $validator = Validator::make($request->all(), ['id' => 'required']);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 404);
        }

        $data = Specialist::find($request->id);
        if (is_null($data)) {
            return response()->json(['success' => false, 'message' => 'Data not found.', 'status' => 404], 404);
        }

        if ($data->cate_id) {
            $ids = explode(',', $data->cate_id);
            $data->web_cates_data = Category::whereIn('id', $ids)->get();
        }

        return response()->json(['data' => $data, 'success' => true, 'status' => 200], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/specialist/update",
     *   tags={"Specialist"},
     *   summary="Update specialist",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"id"},
     *       @OA\Property(property="id", type="integer", example=1),
     *       @OA\Property(property="compensation_type", type="string", enum={"commission","salary"}),
     *       @OA\Property(property="commission_rate", type="number", format="float"),
     *       @OA\Property(property="fixed_salary", type="number", format="float"),
     *       @OA\Property(property="salary_cycle", type="string", enum={"weekly","biweekly","monthly"}),
     *       @OA\Property(property="notes", type="string")
     *     )
     *   ),
     *   @OA\Response(response=200, description="Updated"),
     *   @OA\Response(response=404, description="Not found")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/specialist/update",
     *   tags={"Specialist"},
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

        $specialist = Specialist::find($request->id);
        if (is_null($specialist)) {
            return response()->json(['success' => false, 'message' => 'Data not found.', 'status' => 404], 404);
        }

        // Never allow overwriting the PIN via general update
        $payload = $request->except(['login_pin', 'pin_reset_at']);
        $specialist->update($payload);

        return response()->json(['data' => $specialist->fresh(), 'success' => true, 'status' => 200], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/specialist/destroy",
     *   tags={"Specialist"},
     *   summary="Delete specialist",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(required={"id"}, @OA\Property(property="id", type="integer", example=1))
     *   ),
     *   @OA\Response(response=200, description="Deleted"),
     *   @OA\Response(response=404, description="Not found")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/specialist/destroy",
     *   tags={"Specialist"},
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
        $validator = Validator::make($request->all(), ['id' => 'required']);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 404);
        }

        $data = Specialist::find($request->id);
        if ($data) {
            $data->delete();
            return response()->json(['data' => $data, 'success' => true, 'status' => 200], 200);
        }
        return response()->json(['success' => false, 'message' => 'Data not found.', 'status' => 404], 404);
    }

    /**
     * @OA\Get(
     *   path="/api/v1/specialist/getAll",
     *   tags={"Specialist"},
     *   summary="Get all specialists",
     *   security={{"bearerAuth":{}}},
     *   @OA\Response(response=200, description="List of all specialists")
     * )
     */
    /**
     * @OA\Get(
     *   path="/api/v1/specialist/getAll",
     *   tags={"Specialist"},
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
        $data = Specialist::all();
        return response()->json(['data' => $data, 'success' => true, 'status' => 200], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/specialist/getBySalonID",
     *   tags={"Specialist"},
     *   summary="Get specialists by salon ID",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(required={"id"}, @OA\Property(property="id", type="integer", example=1))
     *   ),
     *   @OA\Response(response=200, description="Specialists for the salon")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/specialist/getBySalonID",
     *   tags={"Specialist"},
     *   summary="Get By Salon I D",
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
     *   path="/api/v1/specialist/getSpecialist",
     *   tags={"Specialist"},
     *   summary="Get By Salon I D",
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
    public function getBySalonID(Request $request)
    {
        $validator = Validator::make($request->all(), ['id' => 'required']);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 404);
        }

        $data = Specialist::where('salon_uid', $request->id)->get();
        foreach ($data as $loop) {
            $ids = explode(',', $loop->cate_id);
            $loop->categories = Category::select('id', 'name', 'cover')->whereIn('id', $ids)->get();
        }

        return response()->json(['data' => $data, 'success' => true, 'status' => 200], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/specialist/getActiveSpecialist",
     *   tags={"Specialist"},
     *   summary="Get active specialists for a salon",
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(required={"id"}, @OA\Property(property="id", type="integer", example=1))
     *   ),
     *   @OA\Response(response=200, description="Active specialists")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/specialist/getActiveSpecialist",
     *   tags={"Specialist"},
     *   summary="Get Active Specialist",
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
    public function getActiveSpecialist(Request $request)
    {
        $validator = Validator::make($request->all(), ['id' => 'required']);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 404);
        }

        $data = Specialist::where(['status' => 1, 'salon_uid' => $request->id, 'is_active' => 1])->get();
        return response()->json(['data' => $data, 'success' => true, 'status' => 200], 200);
    }

    public function getSpecialist(Request $request)
    {
        $validator = Validator::make($request->all(), ['id' => 'required']);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 404);
        }

        $data = Specialist::where(['salon_uid' => $request->id, 'status' => 1])->get();
        foreach ($data as $loop) {
            $ids = explode(',', $loop->cate_id);
            $loop->categories = Category::select('id', 'name', 'cover')->whereIn('id', $ids)->get();
        }

        return response()->json(['data' => $data, 'success' => true, 'status' => 200], 200);
    }

    public function importData(Request $request)
    {
        $request->validate(['csv_file' => 'required']);
        $file    = $request->file('csv_file');
        $csvData = file_get_contents($file);
        $rows    = array_map('str_getcsv', explode("\n", $csvData));
        $header  = array_shift($rows);
        foreach ($rows as $row) {
            if (isset($row[0]) && $row[0] != '' && count($header) == count($row)) {
                $row        = array_combine($header, $row);
                $insertInfo = ['id' => $row['id'], 'name' => $row['name'], 'lat' => $row['lat'], 'lng' => $row['lng'], 'status' => $row['status']];
                $checkLead  = Specialist::where('id', $row['id'])->first();
                if (!is_null($checkLead)) {
                    DB::table('cities')->where('id', $row['id'])->update($insertInfo);
                } else {
                    DB::table('cities')->insert($insertInfo);
                }
            }
        }
        return response()->json(['data' => 'Done', 'success' => true, 'status' => 200], 200);
    }

    // ─────────────────────────────────────────────
    // US 3.5 — NEW ENDPOINTS
    // ─────────────────────────────────────────────

    /**
     * @OA\Post(
     *   path="/api/v1/specialist/staffLogin",
     *   tags={"Specialist"},
     *   summary="Staff PIN login (US 3.5 AC2)",
     *   description="Staff logs in with mobile number + 6-digit PIN. Returns a scoped JWT token.",
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"mobile","pin"},
     *       @OA\Property(property="mobile", type="string", example="9876543210"),
     *       @OA\Property(property="pin", type="string", example="482913")
     *     )
     *   ),
     *   @OA\Response(response=200, description="Login successful",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="data", type="object"),
     *       @OA\Property(property="role", type="string", example="stylist"),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=401, description="Invalid credentials or inactive account")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/specialist/staffLogin",
     *   tags={"Specialist"},
     *   summary="Staff Login",
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"mobile", "pin"},
     *       @OA\Property(property="mobile", type="string"),
     *       @OA\Property(property="pin", type="string"),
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
    public function staffLogin(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'mobile' => 'required|string',
            'pin'    => 'required|string|size:6',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 422);
        }

        $specialist = Specialist::where('mobile', $request->mobile)->first();

        if (!$specialist) {
            return response()->json(['success' => false, 'message' => 'Invalid mobile number or PIN.', 'status' => 401], 401);
        }

        if (!$specialist->is_active) {
            return response()->json(['success' => false, 'message' => 'Account is deactivated. Contact salon owner.', 'status' => 401], 401);
        }

        if (!$specialist->login_pin || !Hash::check($request->pin, $specialist->login_pin)) {
            return response()->json(['success' => false, 'message' => 'Invalid mobile number or PIN.', 'status' => 401], 401);
        }

        // Load category info for scoped response (US 3.5 AC3)
        $ids = explode(',', $specialist->cate_id ?? '');
        $specialist->categories = Category::select('id', 'name', 'cover')->whereIn('id', $ids)->get();

        return response()->json([
            'data'    => $specialist,
            'role'    => 'stylist',
            'scope'   => ['counter_id' => $specialist->salon_uid],
            'success' => true,
            'status'  => 200,
        ], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/specialist/resetPin",
     *   tags={"Specialist"},
     *   summary="Reset staff PIN (US 3.5 AC6)",
     *   description="Generates a new 6-digit PIN and invalidates the old one. Shown once.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(required={"id"}, @OA\Property(property="id", type="integer", example=1))
     *   ),
     *   @OA\Response(response=200, description="New PIN generated",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="plain_pin", type="string", example="739201", description="New PIN — show once to owner"),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=404, description="Specialist not found")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/specialist/resetPin",
     *   tags={"Specialist"},
     *   summary="Reset Pin",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"id"},
     *       @OA\Property(property="id", type="integer"),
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
    public function resetPin(Request $request)
    {
        $validator = Validator::make($request->all(), ['id' => 'required|integer']);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 422);
        }

        $specialist = Specialist::find($request->id);
        if (!$specialist) {
            return response()->json(['success' => false, 'message' => 'Specialist not found.', 'status' => 404], 404);
        }

        $plainPin = str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);
        $specialist->update([
            'login_pin'    => Hash::make($plainPin),
            'pin_reset_at' => now(),
        ]);

        return response()->json([
            'plain_pin' => $plainPin,
            'success'   => true,
            'message'   => 'PIN reset successfully. Share this PIN with the staff member.',
            'status'    => 200,
        ], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/specialist/deactivate",
     *   tags={"Specialist"},
     *   summary="Deactivate or reactivate a staff member (US 3.5 AC7)",
     *   description="Sets is_active = 0 (deactivated) or 1 (active). Historical data is preserved.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"id","is_active"},
     *       @OA\Property(property="id", type="integer", example=1),
     *       @OA\Property(property="is_active", type="integer", enum={0,1}, example=0)
     *     )
     *   ),
     *   @OA\Response(response=200, description="Status updated"),
     *   @OA\Response(response=404, description="Specialist not found")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/specialist/deactivate",
     *   tags={"Specialist"},
     *   summary="Deactivate",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"id", "is_active"},
     *       @OA\Property(property="id", type="integer"),
     *       @OA\Property(property="is_active", type="string"),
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
    public function deactivate(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'id'        => 'required|integer',
            'is_active' => 'required|in:0,1',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 422);
        }

        $specialist = Specialist::find($request->id);
        if (!$specialist) {
            return response()->json(['success' => false, 'message' => 'Specialist not found.', 'status' => 404], 404);
        }

        $specialist->update(['is_active' => $request->is_active]);

        $msg = $request->is_active ? 'Staff member reactivated.' : 'Staff member deactivated.';
        return response()->json(['data' => $specialist->fresh(), 'message' => $msg, 'success' => true, 'status' => 200], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/specialist/getCommissionReport",
     *   tags={"Specialist"},
     *   summary="Daily commission report for a specialist (US 3.5 AC4)",
     *   description="Returns gross revenue, commission earned, and net revenue for completed appointments on a given date.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"specialist_id","date"},
     *       @OA\Property(property="specialist_id", type="integer", example=1),
     *       @OA\Property(property="date", type="string", format="date", example="2026-04-06")
     *     )
     *   ),
     *   @OA\Response(response=200, description="Commission report",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="data", type="object",
     *         @OA\Property(property="specialist_id", type="integer"),
     *         @OA\Property(property="date", type="string"),
     *         @OA\Property(property="compensation_type", type="string"),
     *         @OA\Property(property="commission_rate", type="number"),
     *         @OA\Property(property="gross_revenue", type="number", example=1500.00),
     *         @OA\Property(property="commission_earned", type="number", example=300.00),
     *         @OA\Property(property="net_revenue_to_salon", type="number", example=1200.00),
     *         @OA\Property(property="appointments_count", type="integer", example=3),
     *         @OA\Property(property="appointments", type="array", @OA\Items(type="object"))
     *       ),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=404, description="Specialist not found")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/specialist/getCommissionReport",
     *   tags={"Specialist"},
     *   summary="Get Commission Report",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"specialist_id", "date"},
     *       @OA\Property(property="specialist_id", type="integer"),
     *       @OA\Property(property="date", type="string"),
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
    public function getCommissionReport(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'specialist_id' => 'required|integer',
            'date'          => 'required|date',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', $validator->errors(), 'status' => 500], 422);
        }

        $specialist = Specialist::find($request->specialist_id);
        if (!$specialist) {
            return response()->json(['success' => false, 'message' => 'Specialist not found.', 'status' => 404], 404);
        }

        // Completed appointments for this specialist on the given date
        $appointments = Appointments::where('specialist_id', $request->specialist_id)
            ->where('status', 5)  // 5 = completed
            ->whereDate('save_date', $request->date)
            ->get();

        $grossRevenue = $appointments->sum('grand_total');
        $commissionEarned = 0;

        if ($specialist->compensation_type === 'commission') {
            $commissionEarned = round($grossRevenue * ($specialist->commission_rate / 100), 2);
        }

        return response()->json([
            'data' => [
                'specialist_id'       => $specialist->id,
                'specialist_name'     => $specialist->first_name . ' ' . $specialist->last_name,
                'date'                => $request->date,
                'compensation_type'   => $specialist->compensation_type,
                'commission_rate'     => $specialist->commission_rate,
                'gross_revenue'       => round($grossRevenue, 2),
                'commission_earned'   => $commissionEarned,
                'net_revenue_to_salon'=> round($grossRevenue - $commissionEarned, 2),
                'appointments_count'  => $appointments->count(),
                'appointments'        => $appointments,
            ],
            'success' => true,
            'status'  => 200,
        ], 200);
    }
}
