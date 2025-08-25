# Backend Implementation Guide - Laporan Penjualan Tertinggi & Terendah

## Overview
Implementasi fitur laporan penjualan tertinggi dan terendah untuk user frontliner pada sistem laporan.

## Frontend Changes (COMPLETED)
✅ Controller: Added support for `penjualan_tertinggi` and `penjualan_terendah` report types
✅ Provider: Added API methods for retrieving and exporting reports
✅ Views: Added UI components for displaying the new report types
✅ Role Access: Frontliner users now have access to 3 report types:
   - `penjualan` (existing)
   - `penjualan_tertinggi` (new)
   - `penjualan_terendah` (new)

## Required Backend Routes

### 1. API Routes for Data Retrieval

#### Penjualan Tertinggi Report
```php
GET /api/frontliner/laporan/penjualan-tertinggi
```

**Query Parameters:**
- `periode`: string (required) - Use "custom" for date range
- `tanggal_mulai`: date (optional) - Start date (YYYY-MM-DD)
- `tanggal_selesai`: date (optional) - End date (YYYY-MM-DD)

**Expected Response Format:**
```json
{
  "success": true,
  "data": {
    "summary": {
      "total_penjualan": 1500000,
      "total_item_terjual": 150,
      "jumlah_transaksi": 25,
      "rata_rata_per_transaksi": 60000
    },
    "penjualan_list": [
      {
        "id": 1,
        "kode_transaksi": "TRX001",
        "nama_customer": "John Doe",
        "total_harga": 75000,
        "tanggal_transaksi": "2025-08-20",
        "user": {
          "name": "Frontliner 1"
        },
        "transaksi_roti": [
          {
            "jumlah": 5,
            "roti": {
              "nama_roti": "Roti Coklat"
            }
          }
        ]
      }
    ]
  }
}
```

#### Penjualan Terendah Report
```php
GET /api/frontliner/laporan/penjualan-terendah
```

**Query Parameters:** Same as above

**Expected Response Format:** Same structure as penjualan tertinggi

### 2. PDF Export Routes

#### Penjualan Tertinggi PDF
```php
GET /api/laporan/penjualan-tertinggi/pdf
```

#### Penjualan Terendah PDF
```php
GET /api/laporan/penjualan-terendah/pdf
```

**Query Parameters for PDF:**
- `periode`: string (required)
- `tanggal_mulai`: date (optional)
- `tanggal_selesai`: date (optional)
- `token`: string (required) - User authentication token

## Backend Implementation Logic

### Penjualan Tertinggi Logic
```php
// Sort transactions by total_harga DESC
// Filter by date range
// Take top N transactions (configurable, e.g., top 10 or top 20%)
// Calculate summary statistics
```

### Penjualan Terendah Logic
```php
// Sort transactions by total_harga ASC
// Filter by date range
// Take bottom N transactions (configurable, e.g., bottom 10 or bottom 20%)
// Calculate summary statistics
```

## Example Laravel Controller Implementation

```php
<?php

namespace App\Http\Controllers\API\Frontliner;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\TransaksiPenjualan;
use Carbon\Carbon;

class LaporanController extends Controller
{
    public function penjualanTertinggi(Request $request)
    {
        $request->validate([
            'periode' => 'required|string',
            'tanggal_mulai' => 'nullable|date',
            'tanggal_selesai' => 'nullable|date',
        ]);

        $query = TransaksiPenjualan::with(['user', 'transaksiRoti.roti'])
            ->when($request->tanggal_mulai && $request->tanggal_selesai, function ($q) use ($request) {
                $q->whereBetween('tanggal_transaksi', [
                    $request->tanggal_mulai,
                    $request->tanggal_selesai
                ]);
            });

        // Get all transactions and sort by total_harga DESC
        $allTransactions = $query->orderBy('total_harga', 'desc')->get();
        
        // Take top 20% or minimum 10 transactions
        $topCount = max(10, ceil($allTransactions->count() * 0.2));
        $penjualanList = $allTransactions->take($topCount);

        $summary = [
            'total_penjualan' => $penjualanList->sum('total_harga'),
            'total_item_terjual' => $penjualanList->sum(function ($transaksi) {
                return $transaksi->transaksiRoti->sum('jumlah');
            }),
            'jumlah_transaksi' => $penjualanList->count(),
            'rata_rata_per_transaksi' => $penjualanList->avg('total_harga'),
        ];

        return response()->json([
            'success' => true,
            'data' => [
                'summary' => $summary,
                'penjualan_list' => $penjualanList
            ]
        ]);
    }

    public function penjualanTerendah(Request $request)
    {
        // Similar implementation but with orderBy('total_harga', 'asc')
        // and take bottom N transactions
    }
}
```

## Routes Registration

Add to `routes/api.php`:

```php
Route::prefix('frontliner')->middleware(['auth:sanctum', 'role:frontliner'])->group(function () {
    Route::get('/laporan/penjualan-tertinggi', [FrontlinerLaporanController::class, 'penjualanTertinggi']);
    Route::get('/laporan/penjualan-terendah', [FrontlinerLaporanController::class, 'penjualanTerendah']);
});

// Public PDF routes (with token validation)
Route::get('/laporan/penjualan-tertinggi/pdf', [LaporanPDFController::class, 'penjualanTertinggiPdf']);
Route::get('/laporan/penjualan-terendah/pdf', [LaporanPDFController::class, 'penjualanTerendahPdf']);
```

## Testing

1. Login as frontliner user
2. Navigate to laporan section
3. Select "Penjualan Tertinggi" from dropdown
4. Set date range and click "Tampilkan Laporan"
5. Verify data displays correctly
6. Test PDF export functionality
7. Repeat for "Penjualan Terendah"

## Notes

- The frontend automatically sets default dates (last 30 days)
- All API calls use the 'custom' periode with specific date ranges
- Error handling is implemented for invalid date ranges
- PDF export uses public routes with token authentication
- The logic for "tertinggi" and "terendah" can be customized based on business requirements
