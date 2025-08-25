<?php
// Migration untuk menambahkan kolom kode_transaksi ke tabel transaksi
// File: add_kode_transaksi_to_transaksi_table.php

$host = 'localhost';
$dbname = 'web_putri';
$username = 'root';
$password = '';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname", $username, $password);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    echo "Connecting to database...\n";
    
    // Cek apakah kolom kode_transaksi sudah ada
    $checkColumn = $pdo->query("SHOW COLUMNS FROM transaksi LIKE 'kode_transaksi'");
    if ($checkColumn->rowCount() > 0) {
        echo "Column kode_transaksi already exists!\n";
        exit;
    }
    
    // Tambahkan kolom kode_transaksi
    $sql = "ALTER TABLE transaksi ADD COLUMN kode_transaksi VARCHAR(20) UNIQUE AFTER id";
    $pdo->exec($sql);
    echo "Added kode_transaksi column to transaksi table\n";
    
    // Generate kode_transaksi untuk data yang sudah ada
    $existingTransaksi = $pdo->query("SELECT id, created_at FROM transaksi WHERE kode_transaksi IS NULL ORDER BY id");
    
    $updateStmt = $pdo->prepare("UPDATE transaksi SET kode_transaksi = ? WHERE id = ?");
    
    while ($row = $existingTransaksi->fetch(PDO::FETCH_ASSOC)) {
        // Format: TRX + YYYYMMDD + nomor urut 3 digit
        $date = date('Ymd', strtotime($row['created_at']));
        $kodeTransaksi = 'TRX' . $date . str_pad($row['id'], 3, '0', STR_PAD_LEFT);
        
        $updateStmt->execute([$kodeTransaksi, $row['id']]);
        echo "Updated transaksi ID {$row['id']} with kode_transaksi: $kodeTransaksi\n";
    }
    
    echo "Migration completed successfully!\n";
    
} catch (PDOException $e) {
    echo "Error: " . $e->getMessage() . "\n";
}
?>
