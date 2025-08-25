# PO Status Update - Summary

## Perubahan Status Purchase Order

### Status Baru:
Sistem PO sekarang memiliki 5 status berbeda:

1. **Status 0 - Pending** (Abu-abu)
   - PO baru dibuat oleh kepala toko kios
   - Menunggu review dari kepala bakery

2. **Status 1 - Proses** (Biru) 
   - PO telah disetujui oleh kepala bakery
   - Sedang dalam proses produksi

3. **Status 2 - Ditolak** (Merah)
   - PO ditolak oleh kepala bakery
   - Status terminal (tidak ada aksi selanjutnya)

4. **Status 3 - Delivery** (Orange)
   - PO telah diproduksi dan siap dikirim
   - Menunggu konfirmasi penerimaan dari kepala toko kios

5. **Status 4 - Selesai** (Hijau)
   - PO telah diterima oleh kepala toko kios
   - Status terminal (proses selesai)

### Workflow PO:

#### Untuk Kepala Toko Kios:
- **Status 0 (Pending)**: Dapat Edit & Hapus PO
- **Status 3 (Delivery)**: Dapat konfirmasi "Selesai"

#### Untuk Kepala Bakery:
- **Status 0 (Pending)**: Dapat "Proses" atau "Tolak" PO
- **Status 1 (Proses)**: Dapat "Kirim" PO ke delivery

### Files yang Dimodifikasi:

#### 1. rotipo_view.dart
- Updated status mapping dari 3 menjadi 5 status
- Redesign button layout untuk kepala bakery
- Improved button styling dan confirmations
- Landscape orientation maintained

#### 2. rotipo_controller.dart  
- Added new methods:
  - `prosesPo(String id)` - untuk approve PO
  - `tolakPo(String id)` - untuk reject PO
  - `kirimPo(String id)` - untuk mark ready untuk delivery

#### 3. rotipo_provider.dart
- Added new API endpoints:
  - `/{id}/proses` - untuk update status ke "Proses"
  - `/{id}/tolak` - untuk update status ke "Ditolak"
  - `/{id}/kirim` - untuk update status ke "Delivery"

### Button Layout:

#### Status 0 (Pending) - Kepala Bakery:
```
[Proses] [Tolak]
```

#### Status 1 (Proses) - Kepala Bakery:
```
[Kirim]
```

#### Status 3 (Delivery) - Kepala Toko Kios:
```
[Selesai]
```

### API Endpoints yang Diperlukan di Backend:

Backend perlu menambahkan endpoint baru:
- `POST /api/kepalabakery/pos/{id}/proses` - Status 0 → 1
- `POST /api/kepalabakery/pos/{id}/tolak` - Status 0 → 2  
- `POST /api/kepalabakery/pos/{id}/kirim` - Status 1 → 3

Endpoint existing yang masih digunakan:
- `POST /api/kepalatokokios/pos/{id}/selesai` - Status 3 → 4

### Landscape Mode:
- rotipo_view.dart tetap menggunakan landscape orientation
- initState() locks landscape, dispose() restores portrait

### Testing:
- Code analyze completed successfully
- No compilation errors
- All new methods properly implemented
- UI responsive dan user-friendly

## Implementasi Selesai ✅

Semua fitur PO dengan 4 button (Proses, Tolak, Kirim, Selesai) telah berhasil diimplementasi dengan status PO yang sesuai.
