-- phpMyAdmin SQL Dump
-- version 4.4.15.10
-- https://www.phpmyadmin.net
--
-- Host: localhost
-- Generation Time: Jun 09, 2026 at 11:48 PM
-- Server version: 5.5.68-MariaDB
-- PHP Version: 5.4.16

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `radius`
--

-- --------------------------------------------------------

--
-- Table structure for table `rm_ippools`
--

CREATE TABLE IF NOT EXISTS `rm_ippools` (
  `id` int(11) NOT NULL,
  `type` tinyint(1) NOT NULL,
  `name` varchar(32) NOT NULL,
  `fromip` varchar(15) NOT NULL,
  `toip` varchar(15) NOT NULL,
  `descr` varchar(200) NOT NULL,
  `nextpoolid` int(11) NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=43 DEFAULT CHARSET=utf8;

--
-- Dumping data for table `rm_ippools`
--

INSERT INTO `rm_ippools` (`id`, `type`, `name`, `fromip`, `toip`, `descr`, `nextpoolid`) VALUES
(25, 1, 'Expired', '10.10.7.2', '10.10.7.254', 'Expired PooL', 0),
(36, 1, 'pppoe', '10.10.8.2', '10.10.15.254', 'PPPoE', -1),
(40, 1, 'nt.pppoe', '100.1.60.2', '100.1.61.254', 'NT PPPoE', 0),
(41, 1, 'SN.pppoe', '100.10.60.2', '100.10.61.254', 'SN', 25),
(42, 1, 'SN1.pppoe', '100.11.60.2', '100.11.61.254', '', 25);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `rm_ippools`
--
ALTER TABLE `rm_ippools`
  ADD PRIMARY KEY (`id`),
  ADD KEY `name` (`name`),
  ADD KEY `nextid` (`nextpoolid`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `rm_ippools`
--
ALTER TABLE `rm_ippools`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT,AUTO_INCREMENT=43;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
