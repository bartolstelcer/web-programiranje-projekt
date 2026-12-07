-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 07, 2026 at 02:54 PM
-- Server version: 10.11.19-MariaDB
-- PHP Version: 8.5.13

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `prodavaonica_igara`
--

-- --------------------------------------------------------

--
-- Table structure for table `dnevnik`
--

CREATE TABLE `dnevnik` (
  `SIFRA_ZAPISA` int(11) NOT NULL,
  `SIFRA_KORISNIKA` varchar(50) DEFAULT NULL,
  `AKCIJA` varchar(50) NOT NULL,
  `OPIS` varchar(255) DEFAULT NULL,
  `IP_ADRESA` varchar(45) DEFAULT NULL,
  `VRIJEME` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_croatian_ci;

--
-- Dumping data for table `dnevnik`
--

INSERT INTO `dnevnik` (`SIFRA_ZAPISA`, `SIFRA_KORISNIKA`, `AKCIJA`, `OPIS`, `IP_ADRESA`, `VRIJEME`) VALUES
(1, 'K-8a69ebc2a35f', 'REGISTRACIJA', 'Uloga: korisnik', '::1', '2026-12-07 14:42:43'),
(2, 'K-8a69ebc2a35f', 'PRIJAVA', NULL, '::1', '2026-12-07 14:42:56'),
(3, 'K-8a69ebc2a35f', 'ODJAVA', NULL, '::1', '2026-12-07 14:46:59');

-- --------------------------------------------------------

--
-- Table structure for table `igra`
--

CREATE TABLE `igra` (
  `SIFRA_IGRE` varchar(50) NOT NULL,
  `SIFRA_IZDAVACA` varchar(50) NOT NULL,
  `SIFRA_DEVELOPERA` varchar(50) DEFAULT NULL,
  `NAZIV_IGRE` varchar(100) NOT NULL,
  `KATEGORIJA_IGRE` varchar(50) NOT NULL,
  `DATUM_IZLASKA_IGRE` date NOT NULL,
  `CIJENA_IGRE` decimal(10,2) NOT NULL,
  `PROSJECNA_OCJENA_IGRE` decimal(3,2) NOT NULL DEFAULT 0.00,
  `OPIS_IGRE` varchar(500) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_croatian_ci;

--
-- Dumping data for table `igra`
--

INSERT INTO `igra` (`SIFRA_IGRE`, `SIFRA_IZDAVACA`, `SIFRA_DEVELOPERA`, `NAZIV_IGRE`, `KATEGORIJA_IGRE`, `DATUM_IZLASKA_IGRE`, `CIJENA_IGRE`, `PROSJECNA_OCJENA_IGRE`, `OPIS_IGRE`) VALUES
('G001', 'I001', NULL, 'Hades', 'Roguelike', '2020-09-17', 24.50, 4.80, 'Akcijska igra u kojoj bježiš iz podzemlja grčke mitologije.'),
('G002', 'I002', NULL, 'The Witcher 3: Wild Hunt', 'RPG', '2015-05-19', 29.99, 4.90, 'Otvoreni svijet i priča o lovcu na čudovišta Geraltu.'),
('G003', 'I003', NULL, 'Portal 2', 'Logička', '2011-04-19', 9.99, 4.70, 'Rješavanje prostornih zagonetki pomoću portala.'),
('G004', 'I004', NULL, 'The Talos Principle 2', 'Logička', '2023-11-02', 34.99, 4.40, 'Filozofska logička igra hrvatskog studija Croteam.');

-- --------------------------------------------------------

--
-- Table structure for table `izdavac`
--

CREATE TABLE `izdavac` (
  `SIFRA_IZDAVACA` varchar(50) NOT NULL,
  `NAZIV_IZDAVACA` varchar(50) NOT NULL,
  `DRZAVA_IZDAVACA` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_croatian_ci;

--
-- Dumping data for table `izdavac`
--

INSERT INTO `izdavac` (`SIFRA_IZDAVACA`, `NAZIV_IZDAVACA`, `DRZAVA_IZDAVACA`) VALUES
('I001', 'Supergiant Games', 'SAD'),
('I002', 'CD Projekt', 'Poljska'),
('I003', 'Valve', 'SAD'),
('I004', 'Devolver Digital', 'Ujedinjeno Kraljevstvo');

-- --------------------------------------------------------

--
-- Table structure for table `korisnik`
--

CREATE TABLE `korisnik` (
  `SIFRA_KORISNIKA` varchar(50) NOT NULL,
  `IME_KORISNIKA` varchar(50) NOT NULL,
  `PREZIME_KORISNIKA` varchar(50) NOT NULL,
  `EMAIL_KORISNIKA` varchar(100) NOT NULL,
  `ZAPORKA_HASH` varchar(255) NOT NULL,
  `ULOGA` varchar(20) NOT NULL DEFAULT 'korisnik',
  `DATUM_REGISTRACIJE` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Dumping data for table `korisnik`
--

INSERT INTO `korisnik` (`SIFRA_KORISNIKA`, `IME_KORISNIKA`, `PREZIME_KORISNIKA`, `EMAIL_KORISNIKA`, `ZAPORKA_HASH`, `ULOGA`, `DATUM_REGISTRACIJE`) VALUES
('K-8a69ebc2a35f', 'Bartol', 'Štelcer', 'bartol.stelcer@gmail.com', '$2y$12$26Bimh95lZk7RuB1ZfXSg.vwE2ZkD.cjPmRuRrOZsi26KIBdq7Pr.', 'korisnik', '2026-12-07 14:42:43');

-- --------------------------------------------------------

--
-- Table structure for table `narudzba`
--

CREATE TABLE `narudzba` (
  `SIFRA_NARUDZBE` varchar(50) NOT NULL,
  `SIFRA_KORISNIKA` varchar(50) DEFAULT NULL,
  `VRSTA_NARUDZBE` varchar(50) NOT NULL,
  `DATUM_NARUDZBE` datetime NOT NULL,
  `IZNOS_NARUDZBE` decimal(10,2) NOT NULL
) ;

-- --------------------------------------------------------

--
-- Table structure for table `racun`
--

CREATE TABLE `racun` (
  `SIFRA_RACUNA` varchar(50) NOT NULL,
  `SIFRA_NARUDZBE` varchar(50) DEFAULT NULL,
  `VRSTA_PLACANJA` varchar(50) NOT NULL,
  `DATUM_IZDAVANJA_RACUNA` datetime NOT NULL,
  `IZNOS_RACUNA` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_croatian_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sadrzi`
--

CREATE TABLE `sadrzi` (
  `SIFRA_NARUDZBE` varchar(50) NOT NULL,
  `SIFRA_IGRE` varchar(50) NOT NULL,
  `KOLICINA` int(11) NOT NULL CHECK (`KOLICINA` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_croatian_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `dnevnik`
--
ALTER TABLE `dnevnik`
  ADD PRIMARY KEY (`SIFRA_ZAPISA`),
  ADD KEY `FK_DNEVNIK_KORISNIK` (`SIFRA_KORISNIKA`);

--
-- Indexes for table `igra`
--
ALTER TABLE `igra`
  ADD PRIMARY KEY (`SIFRA_IGRE`),
  ADD KEY `FK_IGRA_IZDAVAC` (`SIFRA_IZDAVACA`),
  ADD KEY `FK_IGRA_DEVELOPER` (`SIFRA_DEVELOPERA`);

--
-- Indexes for table `izdavac`
--
ALTER TABLE `izdavac`
  ADD PRIMARY KEY (`SIFRA_IZDAVACA`);

--
-- Indexes for table `korisnik`
--
ALTER TABLE `korisnik`
  ADD PRIMARY KEY (`SIFRA_KORISNIKA`),
  ADD UNIQUE KEY `EMAIL_KORISNIKA` (`EMAIL_KORISNIKA`);

--
-- Indexes for table `narudzba`
--
ALTER TABLE `narudzba`
  ADD PRIMARY KEY (`SIFRA_NARUDZBE`),
  ADD KEY `FK_NARUDZBA_KORISNIK` (`SIFRA_KORISNIKA`);

--
-- Indexes for table `racun`
--
ALTER TABLE `racun`
  ADD PRIMARY KEY (`SIFRA_RACUNA`),
  ADD UNIQUE KEY `UQ_RACUN_NARUDZBA` (`SIFRA_NARUDZBE`);

--
-- Indexes for table `sadrzi`
--
ALTER TABLE `sadrzi`
  ADD PRIMARY KEY (`SIFRA_NARUDZBE`,`SIFRA_IGRE`),
  ADD KEY `FK_SADRZI_IGRA` (`SIFRA_IGRE`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `dnevnik`
--
ALTER TABLE `dnevnik`
  MODIFY `SIFRA_ZAPISA` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `dnevnik`
--
ALTER TABLE `dnevnik`
  ADD CONSTRAINT `FK_DNEVNIK_KORISNIK` FOREIGN KEY (`SIFRA_KORISNIKA`) REFERENCES `korisnik` (`SIFRA_KORISNIKA`) ON DELETE SET NULL;

--
-- Constraints for table `igra`
--
ALTER TABLE `igra`
  ADD CONSTRAINT `FK_IGRA_DEVELOPER` FOREIGN KEY (`SIFRA_DEVELOPERA`) REFERENCES `korisnik` (`SIFRA_KORISNIKA`) ON DELETE SET NULL,
  ADD CONSTRAINT `FK_IGRA_IZDAVAC` FOREIGN KEY (`SIFRA_IZDAVACA`) REFERENCES `izdavac` (`SIFRA_IZDAVACA`);

--
-- Constraints for table `narudzba`
--
ALTER TABLE `narudzba`
  ADD CONSTRAINT `FK_NARUDZBA_KORISNIK` FOREIGN KEY (`SIFRA_KORISNIKA`) REFERENCES `korisnik` (`SIFRA_KORISNIKA`);

--
-- Constraints for table `racun`
--
ALTER TABLE `racun`
  ADD CONSTRAINT `FK_RACUN_NARUDZBA` FOREIGN KEY (`SIFRA_NARUDZBE`) REFERENCES `narudzba` (`SIFRA_NARUDZBE`);

--
-- Constraints for table `sadrzi`
--
ALTER TABLE `sadrzi`
  ADD CONSTRAINT `FK_SADRZI_IGRA` FOREIGN KEY (`SIFRA_IGRE`) REFERENCES `igra` (`SIFRA_IGRE`),
  ADD CONSTRAINT `FK_SADRZI_NARUDZBA` FOREIGN KEY (`SIFRA_NARUDZBE`) REFERENCES `narudzba` (`SIFRA_NARUDZBE`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
