-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Jun 19, 2026 at 07:52 AM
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
-- Database: `bandjounmap`
--

-- --------------------------------------------------------

--
-- Table structure for table `admin`
--

CREATE TABLE `admin` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `admin`
--

INSERT INTO `admin` (`id`, `username`, `password_hash`, `created_at`) VALUES
(1, 'admin', '948d63ea91259c579596c48aa2fddc217682d4de51835bd5d6d2e20c90fed8b8', '2026-05-14 13:15:58');

-- --------------------------------------------------------

--
-- Table structure for table `avis`
--

CREATE TABLE `avis` (
  `id` int(11) NOT NULL,
  `cite_id` int(11) NOT NULL,
  `satisfaction` enum('satisfait','pas_satisfait') NOT NULL,
  `commentaire` text DEFAULT NULL,
  `statut` enum('en_attente','approuve','rejete') DEFAULT 'en_attente',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cites`
--

CREATE TABLE `cites` (
  `id` int(11) NOT NULL,
  `quartier_id` int(11) NOT NULL,
  `nom` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `prix_min` int(11) DEFAULT 0,
  `prix_max` int(11) DEFAULT 0,
  `distance_iut` varchar(50) DEFAULT NULL,
  `type_chambre` enum('simple','double','studio') DEFAULT 'simple',
  `meuble` tinyint(1) DEFAULT 0,
  `disponible` tinyint(1) DEFAULT 1,
  `proprietaire_nom` varchar(100) DEFAULT NULL,
  `proprietaire_whatsapp` varchar(20) DEFAULT NULL,
  `proprietaire_tel` varchar(20) DEFAULT NULL,
  `statut` enum('publie','en_attente','rejete') DEFAULT 'en_attente',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `images_cites`
--

CREATE TABLE `images_cites` (
  `id` int(11) NOT NULL,
  `cite_id` int(11) NOT NULL,
  `url` varchar(255) NOT NULL,
  `ordre` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `quartiers`
--

CREATE TABLE `quartiers` (
  `id` int(11) NOT NULL,
  `nom` varchar(100) NOT NULL,
  `zone` varchar(50) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `verifie` tinyint(1) DEFAULT 0,
  `est_vedette` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `quartiers`
--

INSERT INTO `quartiers` (`id`, `nom`, `zone`, `description`, `image_url`, `verifie`, `est_vedette`, `created_at`) VALUES
(1, 'Kouog', 'Zone IUT-FV', NULL, NULL, 1, 1, '2026-05-14 13:15:52'),
(2, 'Teggae', 'Zone Nord', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(3, 'Tella', 'Zone Centre', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(4, 'Hialla', 'Zone Est', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(5, 'Soung', 'Zone Centre', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(6, 'Dja', 'Zone Sud', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(7, 'Semto', 'Zone Nord', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(8, 'Mbo', 'Zone Ouest', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(9, 'Hag', 'Zone Nord', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(10, 'Tiemki', 'Zone Est', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(11, 'Houa', 'Zone Sud', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(12, 'Kamdjoun', 'Zone Centre', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(13, 'Demthe', 'Zone Ouest', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(14, 'Tobe', 'Zone Sud', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(15, 'Dengbem', 'Zone Nord', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(16, 'Djiogue', 'Zone Est', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(17, 'Tsesso', 'Zone Ouest', NULL, NULL, 1, 0, '2026-05-14 13:15:52'),
(18, 'Mbouo', 'Zone Centre', NULL, NULL, 1, 0, '2026-05-14 13:15:52');

-- --------------------------------------------------------

--
-- Table structure for table `soumissions`
--

CREATE TABLE `soumissions` (
  `id` int(11) NOT NULL,
  `type` enum('cite','quartier') DEFAULT 'cite',
  `nom` varchar(150) NOT NULL,
  `zone` varchar(100) DEFAULT NULL,
  `prix` int(11) DEFAULT NULL,
  `contact_whatsapp` varchar(20) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `statut` enum('en_attente','valide','rejete') DEFAULT 'en_attente',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin`
--
ALTER TABLE `admin`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Indexes for table `avis`
--
ALTER TABLE `avis`
  ADD PRIMARY KEY (`id`),
  ADD KEY `cite_id` (`cite_id`);

--
-- Indexes for table `cites`
--
ALTER TABLE `cites`
  ADD PRIMARY KEY (`id`),
  ADD KEY `quartier_id` (`quartier_id`);

--
-- Indexes for table `images_cites`
--
ALTER TABLE `images_cites`
  ADD PRIMARY KEY (`id`),
  ADD KEY `cite_id` (`cite_id`);

--
-- Indexes for table `quartiers`
--
ALTER TABLE `quartiers`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `soumissions`
--
ALTER TABLE `soumissions`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admin`
--
ALTER TABLE `admin`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `avis`
--
ALTER TABLE `avis`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `cites`
--
ALTER TABLE `cites`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `images_cites`
--
ALTER TABLE `images_cites`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `quartiers`
--
ALTER TABLE `quartiers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `soumissions`
--
ALTER TABLE `soumissions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `avis`
--
ALTER TABLE `avis`
  ADD CONSTRAINT `avis_ibfk_1` FOREIGN KEY (`cite_id`) REFERENCES `cites` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `cites`
--
ALTER TABLE `cites`
  ADD CONSTRAINT `cites_ibfk_1` FOREIGN KEY (`quartier_id`) REFERENCES `quartiers` (`id`);

--
-- Constraints for table `images_cites`
--
ALTER TABLE `images_cites`
  ADD CONSTRAINT `images_cites_ibfk_1` FOREIGN KEY (`cite_id`) REFERENCES `cites` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
