# PO Status API Update - Temporary Solution

## Error yang Ditemukan:
```
Gagal memproses PO: 404
"The route api/kepalabakery/pos/7/proses could not be found."
```

## Solusi Sementara:
Menggunakan endpoint generic `/update-status` dengan parameter JSON untuk mengubah status PO.

### Updated API Calls:

#### 1. Proses PO (Status 0 → 1):
```
POST /api/kepalabakery/pos/{id}/update-status
Body: {"status": 1}
```

#### 2. Tolak PO (Status 0 → 2):
```
POST /api/kepalabakery/pos/{id}/update-status  
Body: {"status": 2}
```

#### 3. Kirim PO (Status 1 → 3):
```
POST /api/kepalabakery/pos/{id}/update-status
Body: {"status": 3}
```

#### 4. Selesai PO (Status 3 → 4):
```
POST /api/kepalatokokios/pos/{id}/update-status
Body: {"status": 4}
```

## Untuk Backend Team:

Silakan buat endpoint baru `/update-status` atau gunakan salah satu dari dua opsi berikut:

### Option 1: Generic Update Status Endpoint
```php
// Route
Route::post('pos/{id}/update-status', [PosController::class, 'updateStatus']);

// Controller Method
public function updateStatus(Request $request, $id)
{
    $request->validate([
        'status' => 'required|integer|in:0,1,2,3,4'
    ]);
    
    $po = PurchaseOrder::findOrFail($id);
    $po->status = $request->status;
    $po->save();
    
    return response()->json(['message' => 'Status updated successfully']);
}
```

### Option 2: Individual Endpoints (Recommended)
```php
// Routes
Route::post('pos/{id}/proses', [PosController::class, 'proses']);
Route::post('pos/{id}/tolak', [PosController::class, 'tolak']);  
Route::post('pos/{id}/kirim', [PosController::class, 'kirim']);

// Controller Methods
public function proses($id) 
{
    $po = PurchaseOrder::findOrFail($id);
    $po->status = 1;
    $po->save();
    return response()->json(['message' => 'PO berhasil diproses']);
}

public function tolak($id)
{
    $po = PurchaseOrder::findOrFail($id);
    $po->status = 2;
    $po->save();
    return response()->json(['message' => 'PO berhasil ditolak']);
}

public function kirim($id)
{
    $po = PurchaseOrder::findOrFail($id);
    $po->status = 3;
    $po->save();
    return response()->json(['message' => 'PO berhasil dikirim']);
}
```

## Status Mapping:
- **0**: Pending (PO baru dari kepala toko kios)
- **1**: Proses (Disetujui kepala bakery, sedang produksi)
- **2**: Ditolak (Ditolak kepala bakery)  
- **3**: Delivery (Siap dikirim)
- **4**: Selesai (Diterima kepala toko kios)

## Files Updated:
- `rotipo_provider.dart` - All methods now use `/update-status` endpoint with JSON body

## Testing:
Setelah backend mengimplementasikan endpoint baru, aplikasi akan langsung bekerja tanpa perlu perubahan code frontend.

## Current Status: ⚠️ Waiting for Backend Implementation
Frontend ready, menunggu backend team untuk menambahkan endpoint yang diperlukan.
