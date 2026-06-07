<?php

namespace App\Http\Controllers\v1;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Appointments;
use App\Models\Commission;
use Validator;
use DB;

/**
 * @OA\Tag(name="Wallet", description="Salon owner wallet — online payments & platform commission (US 3.6)")
 */
class WalletController extends Controller
{
    /**
     * @OA\Post(
     *   path="/api/v1/wallet/getSummary",
     *   tags={"Wallet"},
     *   summary="Wallet balance summary (US 3.6 AC1)",
     *   description="Returns Available Balance, Pending, and Total Earned for the salon owner.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id"},
     *       @OA\Property(property="salon_id", type="integer", example=1),
     *       @OA\Property(property="period", type="string", enum={"today","this_week","this_month","custom"}, example="this_month"),
     *       @OA\Property(property="from_date", type="string", format="date", example="2026-04-01", description="Required when period=custom"),
     *       @OA\Property(property="to_date", type="string", format="date", example="2026-04-06", description="Required when period=custom")
     *     )
     *   ),
     *   @OA\Response(response=200, description="Wallet summary",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="data", type="object",
     *         @OA\Property(property="available_balance", type="number", example=9720.00),
     *         @OA\Property(property="pending", type="number", example=500.00),
     *         @OA\Property(property="total_earned_all_time", type="number", example=25000.00),
     *         @OA\Property(property="period_online_revenue", type="number", example=12000.00),
     *         @OA\Property(property="period_commission_charged", type="number", example=1200.00),
     *         @OA\Property(property="period_net_earnings", type="number", example=10800.00),
     *         @OA\Property(property="commission_rate", type="number", example=10),
     *         @OA\Property(property="bookings_with_commission", type="integer", example=8)
     *       ),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=422, description="Validation error")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/wallet/getSummary",
     *   tags={"Wallet"},
     *   summary="Get Summary",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id", "from_date", "to_date"},
     *       @OA\Property(property="salon_id", type="integer"),
     *       @OA\Property(property="period", type="string", nullable=true),
     *       @OA\Property(property="from_date", type="string", nullable=true),
     *       @OA\Property(property="to_date", type="string", nullable=true),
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
    public function getSummary(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'salon_id'  => 'required|integer',
            'period'    => 'nullable|in:today,this_week,this_month,custom',
            'from_date' => 'required_if:period,custom|nullable|date',
            'to_date'   => 'required_if:period,custom|nullable|date|after_or_equal:from_date',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', 'errors' => $validator->errors(), 'status' => 422], 422);
        }

        [$fromDate, $toDate] = $this->resolveDateRange($request->period ?? 'this_month', $request->from_date, $request->to_date);

        // Period: completed online appointments for this salon
        $periodQuery = Appointments::where('salon_id', $request->salon_id)
            ->where('status', 5)              // completed
            ->whereNotNull('net_owner_credit') // online payment (has commission data)
            ->whereBetween('wallet_credited_at', [$fromDate . ' 00:00:00', $toDate . ' 23:59:59']);

        $periodRevenue    = $periodQuery->sum('grand_total');
        $periodCommission = $periodQuery->sum('commission_amount');
        $periodNet        = $periodQuery->sum('net_owner_credit');
        $bookingsCount    = $periodQuery->count();

        // All-time net credited
        $totalEarned = Appointments::where('salon_id', $request->salon_id)
            ->where('status', 5)
            ->whereNotNull('net_owner_credit')
            ->sum('net_owner_credit');

        // Pending = completed but wallet_credited_at is null (payment captured, not yet settled)
        $pending = Appointments::where('salon_id', $request->salon_id)
            ->where('status', 5)
            ->whereNotNull('commission_amount')
            ->whereNull('wallet_credited_at')
            ->sum('net_owner_credit');

        // Current commission rate for this salon from commission table
        $commissionRecord = Commission::where('uid', $request->salon_id)->orderBy('id', 'desc')->first();
        $commissionRate   = $commissionRecord ? $commissionRecord->rate : 0;

        // Available = total earned (already credited) - pending
        $available = round($totalEarned, 2);

        return response()->json([
            'data' => [
                'available_balance'       => $available,
                'pending'                 => round($pending, 2),
                'total_earned_all_time'   => round($totalEarned, 2),
                'period_online_revenue'   => round($periodRevenue, 2),
                'period_commission_charged' => round($periodCommission, 2),
                'period_net_earnings'     => round($periodNet, 2),
                'commission_rate'         => $commissionRate,
                'bookings_with_commission' => $bookingsCount,
                'period'                  => $request->period ?? 'this_month',
                'from_date'               => $fromDate,
                'to_date'                 => $toDate,
            ],
            'success' => true,
            'status'  => 200,
        ], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/wallet/getTransactions",
     *   tags={"Wallet"},
     *   summary="Paginated transaction list (US 3.6 AC3 & AC4)",
     *   description="Returns chronological wallet events for the salon owner with period filter.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id"},
     *       @OA\Property(property="salon_id", type="integer", example=1),
     *       @OA\Property(property="period", type="string", enum={"today","this_week","this_month","custom"}, example="this_month"),
     *       @OA\Property(property="from_date", type="string", format="date", example="2026-04-01"),
     *       @OA\Property(property="to_date", type="string", format="date", example="2026-04-06"),
     *       @OA\Property(property="page", type="integer", example=1),
     *       @OA\Property(property="per_page", type="integer", example=20)
     *     )
     *   ),
     *   @OA\Response(response=200, description="Transaction list",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="data", type="array", @OA\Items(type="object",
     *         @OA\Property(property="id", type="integer"),
     *         @OA\Property(property="date", type="string"),
     *         @OA\Property(property="customer_name", type="string"),
     *         @OA\Property(property="service_name", type="string"),
     *         @OA\Property(property="gross_amount", type="number"),
     *         @OA\Property(property="commission_deducted", type="number"),
     *         @OA\Property(property="commission_rate", type="number"),
     *         @OA\Property(property="net_credited", type="number"),
     *         @OA\Property(property="pay_method", type="string"),
     *         @OA\Property(property="type", type="string", enum={"online_payment","cash_reference"}),
     *         @OA\Property(property="status_label", type="string")
     *       )),
     *       @OA\Property(property="pagination", type="object"),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   )
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/wallet/getTransactions",
     *   tags={"Wallet"},
     *   summary="Get Transactions",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id", "from_date", "to_date"},
     *       @OA\Property(property="salon_id", type="integer"),
     *       @OA\Property(property="period", type="string", nullable=true),
     *       @OA\Property(property="from_date", type="string", nullable=true),
     *       @OA\Property(property="to_date", type="string", nullable=true),
     *       @OA\Property(property="page", type="integer", minimum=1, nullable=true),
     *       @OA\Property(property="per_page", type="integer", minimum=1, maximum=100, nullable=true),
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
    public function getTransactions(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'salon_id'  => 'required|integer',
            'period'    => 'nullable|in:today,this_week,this_month,custom',
            'from_date' => 'required_if:period,custom|nullable|date',
            'to_date'   => 'required_if:period,custom|nullable|date|after_or_equal:from_date',
            'page'      => 'nullable|integer|min:1',
            'per_page'  => 'nullable|integer|min:1|max:100',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', 'errors' => $validator->errors(), 'status' => 422], 422);
        }

        [$fromDate, $toDate] = $this->resolveDateRange($request->period ?? 'this_month', $request->from_date, $request->to_date);
        $perPage = $request->per_page ?? 20;

        $query = Appointments::with(['user:id,first_name,last_name'])
            ->where('salon_id', $request->salon_id)
            ->whereBetween('save_date', [$fromDate, $toDate])
            ->whereIn('status', [4, 5, 6])  // confirmed, completed, refunded
            ->orderBy('save_date', 'desc');

        $paginated    = $query->paginate($perPage, ['*'], 'page', $request->page ?? 1);
        $transactions = [];

        foreach ($paginated->items() as $appt) {
            $isOnline   = !is_null($appt->commission_amount);
            $statusMap  = [4 => 'Pending', 5 => 'Completed', 6 => 'Refunded'];
            $items      = json_decode($appt->items ?? '[]', true);
            $serviceName = !empty($items) ? ($items[0]['name'] ?? 'Service') : 'Service';

            $customerName = 'Walk-in';
            if ($appt->user) {
                $customerName = trim($appt->user->first_name . ' ' . $appt->user->last_name);
            }

            $transactions[] = [
                'id'                  => $appt->id,
                'date'                => $appt->save_date,
                'wallet_credited_at'  => $appt->wallet_credited_at,
                'customer_name'       => $customerName,
                'service_name'        => $serviceName,
                'gross_amount'        => (float) $appt->grand_total,
                'commission_deducted' => $isOnline ? (float) $appt->commission_amount : 0,
                'commission_rate'     => $isOnline ? (float) $appt->commission_rate_snapshot : 0,
                'net_credited'        => $isOnline ? (float) $appt->net_owner_credit : 0,
                'pay_method'          => $appt->pay_method,
                'type'                => $isOnline ? 'online_payment' : 'cash_reference',
                'type_label'          => $isOnline ? 'Online Booking' : 'Cash — not in wallet',
                'status'              => $appt->status,
                'status_label'        => $statusMap[$appt->status] ?? 'Unknown',
                'appointment_id'      => $appt->id,
            ];
        }

        return response()->json([
            'data'       => $transactions,
            'pagination' => [
                'total'        => $paginated->total(),
                'per_page'     => $paginated->perPage(),
                'current_page' => $paginated->currentPage(),
                'last_page'    => $paginated->lastPage(),
            ],
            'period'     => ['from' => $fromDate, 'to' => $toDate],
            'success'    => true,
            'status'     => 200,
        ], 200);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/wallet/exportCsv",
     *   tags={"Wallet"},
     *   summary="Export transactions as CSV (US 3.6 AC7)",
     *   description="Downloads a CSV of all wallet transactions for the selected period.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id"},
     *       @OA\Property(property="salon_id", type="integer", example=1),
     *       @OA\Property(property="period", type="string", enum={"today","this_week","this_month","custom"}, example="this_month"),
     *       @OA\Property(property="from_date", type="string", format="date"),
     *       @OA\Property(property="to_date", type="string", format="date")
     *     )
     *   ),
     *   @OA\Response(response=200, description="CSV file download", @OA\MediaType(mediaType="text/csv")),
     *   @OA\Response(response=422, description="Validation error")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/wallet/exportCsv",
     *   tags={"Wallet"},
     *   summary="Export Csv",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"salon_id", "from_date", "to_date"},
     *       @OA\Property(property="salon_id", type="integer"),
     *       @OA\Property(property="period", type="string", nullable=true),
     *       @OA\Property(property="from_date", type="string", nullable=true),
     *       @OA\Property(property="to_date", type="string", nullable=true),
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
    public function exportCsv(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'salon_id'  => 'required|integer',
            'period'    => 'nullable|in:today,this_week,this_month,custom',
            'from_date' => 'required_if:period,custom|nullable|date',
            'to_date'   => 'required_if:period,custom|nullable|date|after_or_equal:from_date',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', 'errors' => $validator->errors(), 'status' => 422], 422);
        }

        [$fromDate, $toDate] = $this->resolveDateRange($request->period ?? 'this_month', $request->from_date, $request->to_date);

        $appointments = Appointments::with(['user:id,first_name,last_name'])
            ->where('salon_id', $request->salon_id)
            ->whereBetween('save_date', [$fromDate, $toDate])
            ->whereIn('status', [4, 5, 6])
            ->orderBy('save_date', 'desc')
            ->get();

        $csvRows   = [];
        $csvRows[] = ['Date', 'Customer', 'Service', 'Gross Amount', 'Commission Rate (%)', 'Commission Deducted', 'Net Credited', 'Pay Method', 'Type', 'Status'];

        foreach ($appointments as $appt) {
            $isOnline   = !is_null($appt->commission_amount);
            $statusMap  = [4 => 'Pending', 5 => 'Completed', 6 => 'Refunded'];
            $items      = json_decode($appt->items ?? '[]', true);
            $serviceName = !empty($items) ? ($items[0]['name'] ?? 'Service') : 'Service';
            $customerName = $appt->user ? trim($appt->user->first_name . ' ' . $appt->user->last_name) : 'Walk-in';

            $csvRows[] = [
                $appt->save_date,
                $customerName,
                $serviceName,
                $appt->grand_total,
                $isOnline ? $appt->commission_rate_snapshot : 0,
                $isOnline ? $appt->commission_amount : 0,
                $isOnline ? $appt->net_owner_credit : 0,
                $appt->pay_method,
                $isOnline ? 'Online' : 'Cash',
                $statusMap[$appt->status] ?? 'Unknown',
            ];
        }

        $filename = 'wallet_transactions_' . $fromDate . '_to_' . $toDate . '.csv';
        $handle   = fopen('php://temp', 'r+');
        foreach ($csvRows as $row) {
            fputcsv($handle, $row);
        }
        rewind($handle);
        $csvContent = stream_get_contents($handle);
        fclose($handle);

        return response($csvContent, 200, [
            'Content-Type'        => 'text/csv',
            'Content-Disposition' => 'attachment; filename="' . $filename . '"',
        ]);
    }

    /**
     * @OA\Post(
     *   path="/api/v1/wallet/markCredited",
     *   tags={"Wallet"},
     *   summary="Mark appointment wallet credit as processed (internal)",
     *   description="Called when an online payment is completed. Calculates commission, records net credit.",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"appointment_id","salon_id"},
     *       @OA\Property(property="appointment_id", type="integer", example=42),
     *       @OA\Property(property="salon_id", type="integer", example=1)
     *     )
     *   ),
     *   @OA\Response(response=200, description="Wallet credit recorded",
     *     @OA\JsonContent(
     *       @OA\Property(property="success", type="boolean", example=true),
     *       @OA\Property(property="commission_rate", type="number", example=10),
     *       @OA\Property(property="commission_amount", type="number", example=120.00),
     *       @OA\Property(property="net_owner_credit", type="number", example=1080.00),
     *       @OA\Property(property="status", type="integer", example=200)
     *     )
     *   ),
     *   @OA\Response(response=404, description="Appointment not found")
     * )
     */
    /**
     * @OA\Post(
     *   path="/api/v1/wallet/markCredited",
     *   tags={"Wallet"},
     *   summary="Mark Credited",
     *   security={{"bearerAuth":{}}},
     *   @OA\RequestBody(required=true,
     *     @OA\JsonContent(
     *       required={"appointment_id", "salon_id"},
     *       @OA\Property(property="appointment_id", type="integer"),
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
    public function markCredited(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'appointment_id' => 'required|integer',
            'salon_id'       => 'required|integer',
        ]);
        if ($validator->fails()) {
            return response()->json(['success' => false, 'message' => 'Validation Error.', 'errors' => $validator->errors(), 'status' => 422], 422);
        }

        $appt = Appointments::where('id', $request->appointment_id)
            ->where('salon_id', $request->salon_id)
            ->first();

        if (!$appt) {
            return response()->json(['success' => false, 'message' => 'Appointment not found.', 'status' => 404], 404);
        }

        // Look up current platform commission rate for this salon
        $commissionRecord = Commission::where('uid', $request->salon_id)->orderBy('id', 'desc')->first();
        $rate             = $commissionRecord ? (float) $commissionRecord->rate : 0;

        $grossTotal        = (float) $appt->grand_total;
        $commissionAmount  = round($grossTotal * $rate / 100, 2);
        $netOwnerCredit    = round($grossTotal - $commissionAmount, 2);

        $appt->update([
            'commission_rate_snapshot' => $rate,
            'commission_amount'        => $commissionAmount,
            'net_owner_credit'         => $netOwnerCredit,
            'wallet_credited_at'       => now(),
        ]);

        return response()->json([
            'success'          => true,
            'commission_rate'  => $rate,
            'commission_amount' => $commissionAmount,
            'net_owner_credit' => $netOwnerCredit,
            'transaction_label' => 'Grand Total: ' . $grossTotal . ' − Commission: ' . $commissionAmount . ' = Net: ' . $netOwnerCredit,
            'status'           => 200,
        ], 200);
    }

    // ─────────────────────────────────────────────
    // Helper
    // ─────────────────────────────────────────────

    private function resolveDateRange(string $period, ?string $fromDate, ?string $toDate): array
    {
        switch ($period) {
            case 'today':
                return [now()->toDateString(), now()->toDateString()];
            case 'this_week':
                return [now()->startOfWeek()->toDateString(), now()->endOfWeek()->toDateString()];
            case 'this_month':
                return [now()->startOfMonth()->toDateString(), now()->endOfMonth()->toDateString()];
            case 'custom':
                return [$fromDate, $toDate];
            default:
                return [now()->startOfMonth()->toDateString(), now()->endOfMonth()->toDateString()];
        }
    }
}
