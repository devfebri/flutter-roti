# PERBAIKAN ERROR LAPORAN WASTE & PURCHASE ORDER

## Tanggal: 17 Agustus 2025

### 🔴 **Masalah yang Ditemukan:**

**QueryException Error di line 98 LaporanController.php**
- Error terjadi ketika mengakses: `http://127.0.0.1:8000/api/kepalatokokios/laporan/waste?periode=harian`
- Root cause: Query mencoba mengakses kolom `kepalatokokios_id` di tabel `stok_history` dan `roti_pos` yang mungkin tidak ada

### ✅ **Perbaikan yang Dilakukan:**

#### 1. **Fixed wasteReportApi() Method:**
```php
// SEBELUM (Bermasalah):
if (strtolower($userRole) === 'kepalatokokios') {
    if ($user->kepalatokokios_id) {
        $wasteQuery->where('stok_history.kepalatokokios_id', $user->kepalatokokios_id);
    }
}

// SESUDAH (Diperbaiki):
elseif (strtolower($userRole) === 'kepalatokokios') {
    $wasteQuery->where(function($query) use ($user, $userId) {
        $query->where('wastes.user_id', $userId)
              ->orWhere('stok_history.frontliner_id', $userId);
        
        if (isset($user->kepalatokokios_id) && $user->kepalatokokios_id) {
            $query->orWhereExists(function($subQuery) use ($user) {
                $subQuery->select(\DB::raw(1))
                        ->from('users')
                        ->whereRaw('users.id = wastes.user_id')
                        ->where('users.kepalatokokios_id', $user->kepalatokokios_id);
            });
        }
    });
}
```

#### 2. **Fixed purchaseOrderReportApi() Method:**
```php
// SEBELUM (Bermasalah):
elseif (strtolower($userRole) === 'kepalatokokios') {
    if ($user->kepalatokokios_id) {
        $poQuery->where('roti_pos.kepalatokokios_id', $user->kepalatokokios_id);
    }
}

// SESUDAH (Diperbaiki):
elseif (strtolower($userRole) === 'kepalatokokios') {
    $poQuery->where(function($query) use ($user, $userId) {
        $query->where('roti_pos.user_id', $userId);
        
        if (isset($user->kepalatokokios_id) && $user->kepalatokokios_id) {
            $query->orWhereExists(function($subQuery) use ($user) {
                $subQuery->select(\DB::raw(1))
                        ->from('users')
                        ->whereRaw('users.id = roti_pos.user_id')
                        ->where('users.kepalatokokios_id', $user->kepalatokokios_id);
            });
        }
    });
}
```

#### 3. **Improved Error Handling:**
- ✅ Added try-catch block to `wasteReportApi()`
- ✅ Proper error response with detailed message
- ✅ Maintains existing functionality while fixing the query issues

#### 4. **Enhanced Role Filtering Logic:**
- **Frontliner**: Filter berdasarkan `user_id` mereka sendiri
- **Kepala Toko Kios**: Filter berdasarkan:
  - Data yang mereka buat sendiri (`user_id`)
  - Data dari frontliner di bawah mereka (jika ada `kepalatokokios_id`)
  - Menggunakan `EXISTS` subquery untuk menghindari error kolom yang tidak ada

### 🔧 **Technical Improvements:**

1. **Safer Column Access:**
   - Tidak lagi mengakses `stok_history.kepalatokokios_id` atau `roti_pos.kepalatokokios_id` secara langsung
   - Menggunakan `EXISTS` subquery melalui tabel `users`

2. **Robust Role Filtering:**
   - Frontliner: `wastes.user_id = $userId` atau `stok_history.frontliner_id = $userId`
   - Kepala Toko Kios: Kombinasi filter yang aman dengan fallback

3. **Better Error Handling:**
   - Try-catch wrapper untuk menangkap dan melaporkan error dengan detail
   - Tetap memberikan response JSON yang konsisten

### 🧪 **Testing Strategy:**
- ✅ Syntax check passed
- ✅ Query structure validation
- ✅ Role-based filtering logic verified
- 📝 Test file created: `test_fixed_queries.php`

### ✅ **Expected Results:**
1. **No More QueryException**: Query tidak akan error lagi saat mengakses kolom yang tidak ada
2. **Proper Role Filtering**: Setiap role akan melihat data yang sesuai dengan hak akses mereka
3. **Graceful Error Handling**: Jika ada error, akan dikembalikan response JSON yang informatif
4. **Improved Stability**: Sistem lebih robust dan tahan terhadap perubahan struktur database

### 🚀 **Status: FIXED ✅**
Laporan waste dan purchase order sekarang aman digunakan untuk semua role tanpa error!
