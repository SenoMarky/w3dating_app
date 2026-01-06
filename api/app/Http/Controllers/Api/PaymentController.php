<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Transaction;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Midtrans\Config;
use Midtrans\Snap;
use Midtrans\Transaction as MidtransTransaction;

class PaymentController extends Controller
{
    public function __construct()
    {
        $serverKey = config('services.midtrans.server_key');
        $clientKey = config('services.midtrans.client_key');
        $isProduction = config('services.midtrans.is_production', false);

        if (!$serverKey || !$clientKey) {
            throw new \Exception('Midtrans credentials not configured in .env');
        }

        Config::$serverKey = $serverKey;
        Config::$clientKey = $clientKey;
        Config::$isProduction = $isProduction;
        Config::$isSanitized = true;
        Config::$is3ds = true;
    }

    /**
     * Create payment transaction
     */
    public function createPayment(Request $request)
    {
        try {
            $request->validate([
                'product_type' => 'required|in:plus,gold,platinum',
                'amount' => 'required|integer|min:1000',
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'error' => 'Invalid request data',
                'details' => $e->getMessage(),
            ], 400);
        }

        /** @var User $user */
        $user = Auth::user();
        
        if (!$user) {
            return response()->json(['error' => 'Unauthorized'], 401);
        }

        // Check if user already has active subscription
        if ($user->is_premium && $user->subscription_expires_at && now() < $user->subscription_expires_at) {
            return response()->json([
                'error' => 'You already have an active subscription',
                'subscription_type' => $user->subscription_type,
                'expires_at' => $user->subscription_expires_at,
                'days_remaining' => Carbon::now()->diffInDays($user->subscription_expires_at),
            ], 400);
        }

        // Create transaction record
        $transaction = Transaction::create([
            'user_id' => $user->id,
            'order_id' => 'mid-' . Carbon::now()->getTimestamp() . '-' . $user->id,
            'amount' => $request->amount,
            'product_type' => $request->product_type,
            'status' => 'pending',
            'duration_days' => 30,
        ]);

        try {
            // Create Snap Token
            $firstName = $user->profile?->first_name ?? $user->name ?? 'W3Dating User';
            $phone = $user->phone ?? '081234567890';
            
            $payload = [
                'transaction_details' => [
                    'order_id' => $transaction->order_id,
                    'gross_amount' => $transaction->amount,
                ],
                'customer_details' => [
                    'first_name' => $firstName,
                    'email' => $user->email,
                    'phone' => $phone,
                ],
                'item_details' => [
                    [
                        'id' => $request->product_type,
                        'price' => $transaction->amount,
                        'quantity' => 1,
                        'name' => ucfirst($request->product_type) . ' Subscription - 30 days',
                    ],
                ],
            ];

            $snapToken = Snap::getSnapToken($payload);
            $transaction->update(['snap_token' => $snapToken]);

            return response()->json([
                'success' => true,
                'snap_token' => $snapToken,
                'order_id' => $transaction->order_id,
                'amount' => $transaction->amount,
                'product_type' => $transaction->product_type,
            ], 201);
        } catch (\Exception $e) {
            $transaction->delete();
            Log::error('Payment creation error: ' . $e->getMessage());
            return response()->json([
                'success' => false,
                'error' => 'Failed to create payment: ' . $e->getMessage(),
            ], 400);
        }
    }

    /**
     * Handle Midtrans webhook callback
     */
    public function handleCallback(Request $request)
    {
        $serverKey = config('services.midtrans.server_key');
        
        // Verify signature
        $hashed = hash(
            'sha512',
            $request->order_id . $request->status_code . $request->gross_amount . $serverKey
        );

        if ($hashed !== $request->signature_key) {
            return response()->json(['error' => 'Invalid signature'], 401);
        }

        $transaction = Transaction::where('order_id', $request->order_id)->first();
        if (!$transaction) {
            return response()->json(['error' => 'Transaction not found'], 404);
        }

        // Map Midtrans status to local status
        $statusMap = [
            'capture' => 'settlement',
            'settlement' => 'settlement',
            'pending' => 'pending',
            'deny' => 'deny',
            'cancel' => 'cancel',
            'expire' => 'expire',
        ];

        $newStatus = $statusMap[$request->transaction_status] ?? $request->transaction_status;
        $transaction->update([
            'status' => $newStatus,
            'payment_type' => $request->payment_type ?? null,
            'payment_details' => json_encode($request->all()),
        ]);

        // If settlement, unlock premium features for user
        if ($newStatus === 'settlement') {
            $user = $transaction->user;
            $expireDate = Carbon::now()->addDays($transaction->duration_days);
            
            $user->update([
                'subscription_type' => $transaction->product_type,
                'subscription_expires_at' => $expireDate,
                'is_premium' => true,
            ]);

            // Log untuk audit
            Log::info("Premium activated for user {$user->id}: {$transaction->product_type} until {$expireDate}");
        }

        return response()->json(['status' => 'ok']);
    }

    /**
     * Get transaction status
     */
    public function getTransactionStatus($orderId)
    {
        $transaction = Transaction::where('order_id', $orderId)->first();

        if (!$transaction) {
            return response()->json(['error' => 'Transaction not found'], 404);
        }

        // If still pending, check status di Midtrans
        if ($transaction->status === 'pending') {
            try {
                $status = MidtransTransaction::status($orderId);
                
                $statusMap = [
                    'capture' => 'settlement',
                    'settlement' => 'settlement',
                    'pending' => 'pending',
                    'deny' => 'deny',
                    'cancel' => 'cancel',
                    'expire' => 'expire',
                ];

                $transactionStatus = $status->transaction_status ?? 'pending';
                $newStatus = $statusMap[$transactionStatus] ?? $transactionStatus;
                
                if ($newStatus !== 'pending') {
                    $transaction->update([
                        'status' => $newStatus,
                        'payment_type' => $status->payment_type ?? null,
                    ]);

                    // If settled, update user
                    if ($newStatus === 'settlement') {
                        $user = $transaction->user;
                        $expireDate = Carbon::now()->addDays($transaction->duration_days);
                        $user->update([
                            'subscription_type' => $transaction->product_type,
                            'subscription_expires_at' => $expireDate,
                            'is_premium' => true,
                        ]);
                        
                        Log::info("Premium activated for user {$user->id} from getTransactionStatus: {$transaction->product_type} until {$expireDate}");
                    }
                }
            } catch (\Exception $e) {
                Log::error("Failed to check Midtrans status: {$e->getMessage()}");
            }
        }

        return response()->json([
            'order_id' => $transaction->order_id,
            'status' => $transaction->status,
            'amount' => $transaction->amount,
            'product_type' => $transaction->product_type,
            'payment_type' => $transaction->payment_type,
            'created_at' => $transaction->created_at,
        ]);
    }

    /**
     * Get user's transaction history
     */
    public function getTransactionHistory()
    {
        /** @var User $user */
        $user = Auth::user();
        
        if (!$user) {
            return response()->json(['error' => 'Unauthorized'], 401);
        }
        
        $transactions = Transaction::where('user_id', $user->id)
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'transactions' => $transactions,
        ]);
    }

    /**
     * Cancel pending transaction
     */
    public function cancelTransaction($orderId)
    {
        /** @var User $user */
        $user = Auth::user();
        
        if (!$user) {
            return response()->json(['error' => 'Unauthorized'], 401);
        }
        
        $transaction = Transaction::where('order_id', $orderId)
            ->where('user_id', $user->id)
            ->first();

        if (!$transaction) {
            return response()->json(['error' => 'Transaction not found'], 404);
        }

        if ($transaction->status !== 'pending') {
            return response()->json(['error' => 'Can only cancel pending transactions'], 400);
        }

        try {
            // Try to cancel at Midtrans, but don't fail if it can't
            // (transaction might already be expired or in a state that can't be cancelled)
            try {
                $cancelResult = MidtransTransaction::cancel($orderId);
                Log::info("Transaction cancelled at Midtrans: {$orderId}");
            } catch (\Exception $midtransError) {
                // Log but don't fail - we'll still mark it as cancelled locally
                Log::warning("Could not cancel at Midtrans: {$midtransError->getMessage()}");
            }
            
            // Always cancel locally
            $transaction->update(['status' => 'cancel']);

            return response()->json([
                'success' => true,
                'message' => 'Transaction cancelled',
            ]);
        } catch (\Exception $e) {
            Log::error("Error cancelling transaction {$orderId}: {$e->getMessage()}");
            return response()->json([
                'success' => false,
                'error' => $e->getMessage(),
            ], 400);
        }
    }

    /**
     * Delete transaction from history
     */
    public function deleteTransaction($orderId)
    {
        /** @var User $user */
        $user = Auth::user();
        
        if (!$user) {
            return response()->json(['error' => 'Unauthorized'], 401);
        }
        
        $transaction = Transaction::where('order_id', $orderId)
            ->where('user_id', $user->id)
            ->first();

        if (!$transaction) {
            return response()->json(['error' => 'Transaction not found'], 404);
        }

        try {
            $transaction->delete();

            return response()->json([
                'success' => true,
                'message' => 'Transaction deleted',
            ]);
        } catch (\Exception $e) {
            Log::error("Error deleting transaction {$orderId}: {$e->getMessage()}");
            return response()->json([
                'success' => false,
                'error' => $e->getMessage(),
            ], 400);
        }
    }
}
