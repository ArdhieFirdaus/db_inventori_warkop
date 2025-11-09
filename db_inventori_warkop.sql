-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Nov 09, 2025 at 05:42 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `db_inventori_warkop`
--

-- --------------------------------------------------------

--
-- Table structure for table `barang`
--

CREATE TABLE `barang` (
  `id` int(11) NOT NULL,
  `kode` varchar(50) NOT NULL,
  `nama` varchar(255) NOT NULL,
  `jumlah` int(11) NOT NULL DEFAULT 0,
  `satuan` varchar(50) DEFAULT 'pcs',
  `batas_minimum` int(11) NOT NULL DEFAULT 5,
  `created_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `barang`
--

INSERT INTO `barang` (`id`, `kode`, `nama`, `jumlah`, `satuan`, `batas_minimum`, `created_at`) VALUES
(1, 'B-001', 'Air Mineral', 24, 'Dus', 5, '2025-11-09 23:08:38'),
(2, 'B-002', 'Tepung Terigu', 25, 'Kg', 5, '2025-11-09 23:08:49'),
(3, 'B-003', 'Saus Botol', 15, 'Botol', 5, '2025-11-09 23:08:57'),
(4, 'B-004', 'Gula Pasir', 20, 'Kg', 5, '2025-11-09 23:14:14'),
(5, 'B-005', 'Susu Kental Manis', 12, 'Kaleng', 5, '2025-11-09 23:14:34'),
(6, 'B-006', 'Teh Celup SariWangi', 5, 'Kotak', 5, '2025-11-09 23:14:48'),
(7, 'B-007', 'Mayones', 10, 'Botol', 5, '2025-11-09 23:15:13'),
(8, 'B-008', 'Plastik Cup 14oz', 3, 'Pack', 5, '2025-11-09 23:15:31'),
(9, 'B-009', 'Sedotan', 5, 'Pack', 5, '2025-11-09 23:16:04'),
(10, 'B-010', 'Minyak Goreng', 8, 'Liter', 5, '2025-11-09 23:16:24');

--
-- Triggers `barang`
--
DELIMITER $$
CREATE TRIGGER `trg_barang_after_update` AFTER UPDATE ON `barang` FOR EACH ROW BEGIN
  -- jika sebelumnya di atas batas dan sekarang di bawah atau sama -> buat laporan jika belum ada
  IF OLD.jumlah > OLD.batas_minimum AND NEW.jumlah <= NEW.batas_minimum THEN
    -- hindari duplikat: buat hanya jika belum ada laporan open untuk barang ini
    IF (SELECT COUNT(*) FROM laporan_menipis WHERE barang_id = NEW.id AND status = 'open') = 0 THEN
      INSERT INTO laporan_menipis (barang_id, jumlah, batas_minimum, status, detected_at)
      VALUES (NEW.id, NEW.jumlah, NEW.batas_minimum, 'open', NOW());
    END IF;
  END IF;

  -- jika sebelumnya open atau menipis dan sekarang di atas batas -> tandai resolved
  IF NEW.jumlah > NEW.batas_minimum THEN
    UPDATE laporan_menipis SET status='resolved', resolved_at = NOW() WHERE barang_id = NEW.id AND status = 'open';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `laporan_menipis`
--

CREATE TABLE `laporan_menipis` (
  `id` int(11) NOT NULL,
  `barang_id` int(11) NOT NULL,
  `jumlah` int(11) NOT NULL,
  `batas_minimum` int(11) NOT NULL,
  `status` enum('open','resolved') NOT NULL DEFAULT 'open',
  `detected_at` datetime NOT NULL DEFAULT current_timestamp(),
  `resolved_at` datetime DEFAULT NULL,
  `resolved_by` int(11) DEFAULT NULL,
  `note` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `stok_keluar`
--

CREATE TABLE `stok_keluar` (
  `id` int(11) NOT NULL,
  `barang_id` int(11) NOT NULL,
  `jumlah` int(11) NOT NULL,
  `keterangan` varchar(255) DEFAULT NULL,
  `created_by` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `stok_keluar`
--

INSERT INTO `stok_keluar` (`id`, `barang_id`, `jumlah`, `keterangan`, `created_by`, `created_at`) VALUES
(1, 10, 2, 'Liter', 1, '2025-11-09 23:17:41');

-- --------------------------------------------------------

--
-- Table structure for table `stok_masuk`
--

CREATE TABLE `stok_masuk` (
  `id` int(11) NOT NULL,
  `barang_id` int(11) NOT NULL,
  `jumlah` int(11) NOT NULL,
  `keterangan` varchar(255) DEFAULT NULL,
  `created_by` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `stok_masuk`
--

INSERT INTO `stok_masuk` (`id`, `barang_id`, `jumlah`, `keterangan`, `created_by`, `created_at`) VALUES
(1, 2, 20, 'Kg', 1, '2025-11-09 23:16:56');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('owner','karyawan') NOT NULL DEFAULT 'karyawan'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `password`, `role`) VALUES
(1, 'owner', 'owner123', 'owner'),
(2, 'karyawan', 'karyawan123', 'karyawan');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `barang`
--
ALTER TABLE `barang`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `laporan_menipis`
--
ALTER TABLE `laporan_menipis`
  ADD PRIMARY KEY (`id`),
  ADD KEY `barang_id` (`barang_id`);

--
-- Indexes for table `stok_keluar`
--
ALTER TABLE `stok_keluar`
  ADD PRIMARY KEY (`id`),
  ADD KEY `barang_id` (`barang_id`);

--
-- Indexes for table `stok_masuk`
--
ALTER TABLE `stok_masuk`
  ADD PRIMARY KEY (`id`),
  ADD KEY `barang_id` (`barang_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `barang`
--
ALTER TABLE `barang`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `laporan_menipis`
--
ALTER TABLE `laporan_menipis`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `stok_keluar`
--
ALTER TABLE `stok_keluar`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `stok_masuk`
--
ALTER TABLE `stok_masuk`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `laporan_menipis`
--
ALTER TABLE `laporan_menipis`
  ADD CONSTRAINT `laporan_menipis_ibfk_1` FOREIGN KEY (`barang_id`) REFERENCES `barang` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `stok_keluar`
--
ALTER TABLE `stok_keluar`
  ADD CONSTRAINT `stok_keluar_ibfk_1` FOREIGN KEY (`barang_id`) REFERENCES `barang` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `stok_masuk`
--
ALTER TABLE `stok_masuk`
  ADD CONSTRAINT `stok_masuk_ibfk_1` FOREIGN KEY (`barang_id`) REFERENCES `barang` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
