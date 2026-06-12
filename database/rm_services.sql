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
-- Table structure for table `rm_services`
--

CREATE TABLE IF NOT EXISTS `rm_services` (
  `srvid` int(11) NOT NULL,
  `srvname` varchar(50) NOT NULL,
  `descr` varchar(255) NOT NULL,
  `downrate` int(11) NOT NULL,
  `uprate` int(11) NOT NULL,
  `limitdl` tinyint(1) NOT NULL,
  `limitul` tinyint(1) NOT NULL,
  `limitcomb` tinyint(1) NOT NULL,
  `limitexpiration` tinyint(1) NOT NULL,
  `limituptime` tinyint(1) NOT NULL,
  `poolname` varchar(50) NOT NULL,
  `unitprice` decimal(25,6) NOT NULL,
  `unitpriceadd` decimal(25,6) NOT NULL,
  `timebaseexp` tinyint(1) NOT NULL,
  `timebaseonline` tinyint(1) NOT NULL,
  `timeunitexp` int(11) NOT NULL,
  `timeunitonline` int(11) NOT NULL,
  `trafficunitdl` int(11) NOT NULL,
  `trafficunitul` int(11) NOT NULL,
  `trafficunitcomb` int(11) NOT NULL,
  `inittimeexp` int(11) NOT NULL,
  `inittimeonline` int(11) NOT NULL,
  `initdl` int(11) NOT NULL,
  `initul` int(11) NOT NULL,
  `inittotal` int(11) NOT NULL,
  `srvtype` tinyint(1) NOT NULL,
  `timeaddmodeexp` tinyint(1) NOT NULL,
  `timeaddmodeonline` tinyint(1) NOT NULL,
  `trafficaddmode` tinyint(1) NOT NULL,
  `monthly` tinyint(1) NOT NULL,
  `enaddcredits` tinyint(1) NOT NULL,
  `minamount` int(20) NOT NULL,
  `minamountadd` int(20) NOT NULL,
  `resetcounters` tinyint(1) NOT NULL,
  `pricecalcdownload` tinyint(1) NOT NULL,
  `pricecalcupload` tinyint(1) NOT NULL,
  `pricecalcuptime` tinyint(1) NOT NULL,
  `unitpricetax` decimal(25,6) NOT NULL,
  `unitpriceaddtax` decimal(25,6) NOT NULL,
  `enableburst` tinyint(1) NOT NULL,
  `dlburstlimit` int(11) NOT NULL,
  `ulburstlimit` int(11) NOT NULL,
  `dlburstthreshold` int(11) NOT NULL,
  `ulburstthreshold` int(11) NOT NULL,
  `dlbursttime` int(11) NOT NULL,
  `ulbursttime` int(11) NOT NULL,
  `enableservice` int(11) NOT NULL,
  `dlquota` bigint(20) NOT NULL,
  `ulquota` bigint(20) NOT NULL,
  `combquota` bigint(20) NOT NULL,
  `timequota` bigint(20) NOT NULL,
  `priority` smallint(6) NOT NULL,
  `nextsrvid` int(11) NOT NULL,
  `dailynextsrvid` int(11) NOT NULL,
  `disnextsrvid` int(11) NOT NULL,
  `availucp` tinyint(1) NOT NULL,
  `renew` tinyint(1) NOT NULL,
  `carryover` tinyint(1) NOT NULL,
  `policymapdl` varchar(50) NOT NULL,
  `policymapul` varchar(50) NOT NULL,
  `custattr` varchar(255) NOT NULL,
  `gentftp` tinyint(1) NOT NULL,
  `cmcfg` varchar(10240) NOT NULL,
  `advcmcfg` tinyint(1) NOT NULL,
  `addamount` int(11) NOT NULL,
  `ignstatip` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

--
-- Dumping data for table `rm_services`
--

INSERT INTO `rm_services` (`srvid`, `srvname`, `descr`, `downrate`, `uprate`, `limitdl`, `limitul`, `limitcomb`, `limitexpiration`, `limituptime`, `poolname`, `unitprice`, `unitpriceadd`, `timebaseexp`, `timebaseonline`, `timeunitexp`, `timeunitonline`, `trafficunitdl`, `trafficunitul`, `trafficunitcomb`, `inittimeexp`, `inittimeonline`, `initdl`, `initul`, `inittotal`, `srvtype`, `timeaddmodeexp`, `timeaddmodeonline`, `trafficaddmode`, `monthly`, `enaddcredits`, `minamount`, `minamountadd`, `resetcounters`, `pricecalcdownload`, `pricecalcupload`, `pricecalcuptime`, `unitpricetax`, `unitpriceaddtax`, `enableburst`, `dlburstlimit`, `ulburstlimit`, `dlburstthreshold`, `ulburstthreshold`, `dlbursttime`, `ulbursttime`, `enableservice`, `dlquota`, `ulquota`, `combquota`, `timequota`, `priority`, `nextsrvid`, `dailynextsrvid`, `disnextsrvid`, `availucp`, `renew`, `carryover`, `policymapdl`, `policymapul`, `custattr`, `gentftp`, `cmcfg`, `advcmcfg`, `addamount`, `ignstatip`) VALUES
(0, 'Default service', '', 0, 0, 0, 0, 0, 0, 0, '', 1.000000, 0.000000, 2, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 1048576, 1048576, 1048576, 1048576, 10, 10, 0, 0, 0, 0, 0, 4, -1, -1, -1, 0, 0, 0, '512', '128', '', 0, '', 0, 1, 1),
(1, 'Access list - Mikrotik', '', 0, 0, 0, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(2, 'Card download limit 128 k', '500 MB download traffic', 131072, 131072, 1, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '0', 0, 1, 1),
(8, 'Postpaid online time', '', 1048576, 786432, 0, 0, 0, 0, 0, '', 0.991597, 0.000000, 2, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 1, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(10, 'Postpaid monthly flat + quotas', '', 1048576, 786432, 0, 0, 0, 0, 0, '', 15.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 1, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 104857600, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(11, 'Expired', '', 12288, 12288, 0, 0, 0, 0, 0, 'Expired', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(12, 'Access list - StarOS', '', 0, 0, 0, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(13, 'IAS expiration limit', '', 1048576, 786432, 0, 0, 0, 1, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(14, 'IAS uptime limit', '', 1048576, 786432, 0, 0, 0, 0, 1, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(15, 'IAS download limit', '', 1048576, 786432, 1, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(17, 'Prepaid expiration &amp; online time', '', 1048576, 131072, 0, 0, 0, 1, 1, '', 10.000000, 0.000000, 3, 0, 1, 30, 0, 0, 0, 1, 30, 0, 0, 0, 0, 2, 0, 0, 1, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 1, 1, 0, '', '', '', 0, '', 0, 1, 0),
(18, 'Email', '', 0, 0, 0, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(19, 'Prepaid monthly', '', 262144, 131072, 0, 0, 0, 1, 0, '', 10.000000, 0.100000, 3, 1, 1, 0, 500, 0, 0, 1, 0, 1000, 0, 0, 0, 0, 0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 11, -1, -1, 1, 1, 0, '', '', '', 0, '', 0, 1, 0),
(20, 'Card expiration + download limit', '', 524288, 131072, 1, 0, 0, 1, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(22, 'Card online time limit', '', 524288, 131072, 0, 0, 0, 0, 1, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(23, 'Card expiration limit', '1 hour card', 524288, 131072, 0, 0, 0, 1, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(25, 'Postpaid monthly 1 GB + overquotas', '', 524288, 131072, 1, 0, 0, 0, 0, '', 20.168067, 0.840336, 3, 1, 1, 0, 1024, 0, 0, 1, 0, 1024, 0, 0, 2, 0, 0, 0, 1, 1, 1, 1, 0, 1, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 1, 0, '', '', '', 0, '', 0, 1, 0),
(28, 'Cable postpaid 1024/768', '', 1048576, 786432, 0, 0, 0, 0, 0, '', 12.605042, 0.000000, 3, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 1, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 1, 'Main {\r\n  NetworkAccess 1;\r\n  MaxCPE 2;\r\n\r\n  ClassOfService  {\r\n    ClassID 1;\r\n    MaxRateDown 1024000;\r\n    MaxRateUp 1024000;\r\n    PrivacyEnable 0;\r\n  }\r\n}', 0, 1, 0),
(29, 'Cable prepaid 512/256', '', 524288, 262144, 0, 0, 0, 1, 0, '', 8.403361, 0.000000, 3, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 2, 0, 0, 1, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 1, 0, '', '', '', 1, '', 0, 1, 0),
(31, 'Disabled', '', 131072, 131072, 0, 0, 0, 0, 0, 'Expired', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(32, 'Exceeded quota', '', 131072, 131072, 0, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(48, 'SLN75-1YR', '75Mbps/Yearly', 76800000, 40960000, 0, 0, 0, 1, 0, 'pppoe', 10000.000000, 0.000000, 3, 1, 12, 8640, 0, 0, 0, 12, 8640, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0.000000, 0.000000, 0, 27852800, 27852800, 10485760, 20971520, 0, 0, 1, 0, 0, 0, 0, 8, 11, -1, 31, 1, 0, 0, '', '', '', 0, '', 0, 1, 0),
(50, 'SLN125-1YR', '100Mbps/yearly ', 102400000, 102400000, 0, 0, 0, 1, 0, 'nt.pppoe', 12000.000000, 0.000000, 3, 1, 12, 8640, 0, 0, 0, 12, 8640, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 8, 11, -1, 31, 1, 0, 0, '', '', '', 0, '', 0, 1, 0),
(51, 'Dhcp', '', 15974400, 31232000, 0, 0, 0, 1, 0, 'dhcp', 0.000000, 0.000000, 3, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(52, 'Home', '', 30720000, 30720000, 0, 0, 0, 0, 0, 'MTK', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 1, 0, 0, '', '', '', 0, '', 0, 1, 0),
(53, 'DC-1705', 'Darchula DHCP', 51200000, 51200000, 0, 0, 0, 1, 0, 'dhcp-darchula', 0.000000, 0.000000, 3, 0, 12, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 11, -1, 11, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(54, 'DC-1704', 'Darchula PPPoE', 51200000, 51200000, 0, 0, 0, 1, 0, 'pppoe-darchula', 150.000000, 0.000000, 3, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 11, -1, 11, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(55, 'SLN125-1MONTH', 'Monthly', 102400000, 102400000, 0, 0, 0, 1, 0, 'nt.pppoe', 1200.000000, 0.000000, 3, 1, 1, 720, 0, 0, 0, 1, 720, 0, 0, 0, 0, 2, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, 31, 1, 0, 0, '', '', '', 0, '', 0, 1, 0),
(56, 'SLN75-1MONTH', '1-Months', 76800000, 40960000, 0, 0, 0, 1, 0, 'SN1.pppoe', 1000.000000, 0.000000, 3, 1, 1, 720, 0, 0, 0, 1, 720, 0, 0, 0, 0, 2, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, 31, 1, 0, 0, '', '', '', 0, '', 0, 1, 0),
(57, 'SN75-1MONTH', '', 76800000, 76800000, 0, 0, 0, 1, 0, 'SN.pppoe', 1000.000000, 0.000000, 2, 1, 30, 720, 0, 0, 0, 30, 0, 0, 0, 0, 0, 2, 0, 0, 1, 0, 1, 1, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(58, 'SN75-3MONTHs', '', 76800000, 76800000, 0, 0, 0, 1, 0, 'SN.pppoe', 2800.000000, 0.000000, 3, 1, 3, 23, 0, 0, 0, 3, 23, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(59, 'SN75-6MONTHs', '', 76800000, 76800000, 0, 0, 0, 1, 0, 'SN.pppoe', 5500.000000, 0.000000, 3, 0, 6, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0),
(60, 'SN75-12MONTHs', '', 76800000, 76800000, 0, 0, 0, 1, 0, 'SN.pppoe', 10000.000000, 0.000000, 3, 0, 12, 23, 0, 0, 0, 12, 23, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', 0, 1, 0);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `rm_services`
--
ALTER TABLE `rm_services`
  ADD PRIMARY KEY (`srvid`),
  ADD KEY `srvname` (`srvname`);

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
