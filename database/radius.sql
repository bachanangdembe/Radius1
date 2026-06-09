-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jun 09, 2026 at 03:47 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `radius`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `radius_cleanup_stale_users` ()   BEGIN
                DELETE rc FROM radcheck rc
                LEFT JOIN rm_users u ON rc.username = u.username
                WHERE u.username IS NULL;

                DELETE rr FROM radreply rr
                LEFT JOIN rm_users u ON rr.username = u.username
                WHERE u.username IS NULL;

                DELETE rug FROM radusergroup rug
                LEFT JOIN rm_users u ON rug.username = u.username
                WHERE u.username IS NULL;
            END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `bank_settings`
--

CREATE TABLE `bank_settings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `bank_name` varchar(128) DEFAULT NULL,
  `account_name` varchar(128) DEFAULT NULL,
  `account_number` varchar(64) DEFAULT NULL,
  `branch` varchar(128) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `bank_settings`
--

INSERT INTO `bank_settings` (`id`, `bank_name`, `account_name`, `account_number`, `branch`, `created_at`, `updated_at`) VALUES
(1, 'NIBL ACE Bank', 'Sudur Link Network Pvt Ltd', '123235546576', 'Mahendranagar', '2026-06-06 10:24:10', '2026-06-08 10:54:50');

-- --------------------------------------------------------

--
-- Table structure for table `cts_connections`
--

CREATE TABLE `cts_connections` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `username` varchar(64) DEFAULT NULL,
  `source_ip` varchar(45) DEFAULT NULL,
  `source_port` int(11) DEFAULT NULL,
  `dest_ip` varchar(45) DEFAULT NULL,
  `dest_port` int(11) DEFAULT NULL,
  `protocol` varchar(8) DEFAULT NULL,
  `timestamp` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `manager_transactions`
--

CREATE TABLE `manager_transactions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `managername` varchar(32) DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `payment_method` varchar(32) DEFAULT NULL,
  `status` varchar(16) NOT NULL DEFAULT 'pending',
  `receipt_path` varchar(255) DEFAULT NULL,
  `transaction_date` datetime DEFAULT NULL,
  `processed_date` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `manager_transactions`
--

INSERT INTO `manager_transactions` (`id`, `managername`, `amount`, `payment_method`, `status`, `receipt_path`, `transaction_date`, `processed_date`, `created_at`, `updated_at`) VALUES
(1, 'admin', 1000.00, 'Khalti', 'completed', 'receipts/tt86lDOgl6ZsWi2qyASxh77T5a37d0Ycp1MkePZs.jpg', '2026-06-06 12:44:30', '2026-06-06 16:09:49', '2026-06-06 06:59:30', '2026-06-06 10:24:49'),
(2, 'account', -11.30, NULL, 'rejected', NULL, '2026-06-06 19:13:36', '2026-06-06 20:15:02', '2026-06-06 13:28:36', '2026-06-06 14:30:02'),
(3, 'account', -11.30, NULL, 'rejected', NULL, '2026-06-06 19:17:29', '2026-06-06 20:15:00', '2026-06-06 13:32:29', '2026-06-06 14:30:00'),
(4, 'account', -11.30, NULL, 'rejected', NULL, '2026-06-06 19:20:52', '2026-06-06 20:14:58', '2026-06-06 13:35:52', '2026-06-06 14:29:58'),
(5, 'account', -11.30, NULL, 'rejected', NULL, '2026-06-06 19:48:13', '2026-06-06 20:14:57', '2026-06-06 14:03:13', '2026-06-06 14:29:57'),
(6, 'account', -11.30, NULL, 'rejected', NULL, '2026-06-06 19:54:36', '2026-06-06 20:14:55', '2026-06-06 14:09:36', '2026-06-06 14:29:55'),
(7, 'account', -11.30, NULL, 'rejected', NULL, '2026-06-06 19:55:32', '2026-06-06 20:14:52', '2026-06-06 14:10:32', '2026-06-06 14:29:52'),
(8, 'account', -11.30, NULL, 'rejected', NULL, '2026-06-06 19:58:29', '2026-06-06 20:14:50', '2026-06-06 14:13:29', '2026-06-06 14:29:50'),
(9, 'account', 1000.00, 'Khalti', 'completed', 'receipts/sQeqqlt8DcIxCyBAzYzk568HAYkQHFGo5SrhLnZB.jpg', '2026-06-06 20:05:18', '2026-06-06 20:14:23', '2026-06-06 14:20:18', '2026-06-06 14:29:23'),
(10, 'account', -11.30, NULL, 'rejected', NULL, '2026-06-06 20:24:37', '2026-06-06 20:31:59', '2026-06-06 14:39:37', '2026-06-06 14:46:59'),
(11, 'account', -11.30, NULL, 'pending', NULL, '2026-06-06 20:34:01', NULL, '2026-06-06 14:49:01', '2026-06-06 14:49:01'),
(12, 'account', 150.00, 'Khalti', 'completed', 'receipts/TITQK5IEdINlSocrJtDzWdYOPPwvaFiTSn849Yho.jpg', '2026-06-06 20:35:39', '2026-06-06 20:36:09', '2026-06-06 14:50:39', '2026-06-06 14:51:09'),
(13, 'account', 150.00, 'eSewa', 'completed', 'receipts/luWjwZmCIRJbLawJByAWHhuWmD1tllqgs5lq1ndd.png', '2026-06-06 20:41:45', '2026-06-06 20:42:07', '2026-06-06 14:56:45', '2026-06-06 14:57:07'),
(14, 'reseller1', 1000.00, 'Khalti', 'completed', 'receipts/PQgdo4yjtEKQ8IzKe7A1ObeYB2DM9vnnijc3qOdd.png', '2026-06-06 20:46:52', '2026-06-06 20:47:39', '2026-06-06 15:01:52', '2026-06-06 15:02:39'),
(15, 'reseller1', -39.55, NULL, 'pending', NULL, '2026-06-08 17:48:15', NULL, '2026-06-08 12:03:15', '2026-06-08 12:03:15');

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '2014_10_12_000000_create_users_table', 1),
(2, '2014_10_12_100000_create_password_resets_table', 1),
(3, '2019_08_19_000000_create_failed_jobs_table', 1),
(4, '2019_12_14_000001_create_personal_access_tokens_table', 1),
(5, '2024_01_01_000001_create_rm_managers_table', 1),
(6, '2024_01_01_000010_create_rm_settings_table', 1),
(7, '2024_01_01_000020_create_rm_usergroups_table', 1),
(8, '2024_01_01_000030_create_rm_services_table', 1),
(9, '2024_01_01_000040_create_rm_users_table', 1),
(10, '2024_01_01_000050_create_rm_nas_table', 1),
(11, '2024_01_01_000060_create_rm_ap_table', 1),
(12, '2024_01_01_000070_create_rm_cmts_table', 1),
(13, '2024_01_01_000080_create_rm_ippools_table', 1),
(14, '2024_01_01_000090_create_rm_invoices_table', 1),
(15, '2024_01_01_000100_create_rm_card_series_table', 1),
(16, '2024_01_01_000110_create_rm_refill_cards_table', 1),
(17, '2024_01_01_000120_create_rm_classic_cards_table', 1),
(18, '2024_01_01_000130_create_rm_ias_templates_table', 1),
(19, '2024_01_01_000140_create_rm_syslog_table', 1),
(20, '2024_01_01_000150_create_rm_special_accounting_table', 1),
(21, '2024_01_01_000160_create_rm_dynamic_rates_table', 1),
(22, '2024_01_01_000170_create_rm_services_history_table', 1),
(23, '2024_01_01_000180_create_rm_scheduled_services_table', 1),
(24, '2024_01_01_000190_create_rm_postauth_table', 1),
(25, '2024_01_01_000200_create_radacct_table', 1),
(26, '2024_01_01_000210_create_radcheck_table', 1),
(27, '2024_01_01_000220_create_radreply_table', 1),
(28, '2024_01_01_000230_create_radusergroup_table', 1),
(29, '2024_01_01_000240_create_nas_table', 1),
(30, '2024_01_01_000250_create_manager_transactions_table', 1),
(31, '2024_01_01_000260_create_bank_settings_table', 1),
(32, '2024_01_01_000270_create_cts_connections_table', 1),
(33, '2024_06_01_000001_create_notification_logs_table', 2),
(36, '2024_06_06_000001_create_radius_cleanup_procedure', 3),
(37, '2026_06_06_183509_add_graced_at_to_rm_users_table', 3),
(38, '2026_06_07_000001_add_edit_mac_address_to_rm_managers', 4),
(39, '2026_06_08_180755_add_ucp_permissions_to_rm_users_table', 5),
(40, '2026_06_08_183436_add_wifi_interface_to_rm_nas_table', 6),
(41, '2026_06_09_000001_create_rm_olts_table', 7),
(42, '2026_06_09_000002_add_manage_olts_permission', 7);

-- --------------------------------------------------------

--
-- Table structure for table `nas`
--

CREATE TABLE `nas` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `nasname` varchar(128) DEFAULT NULL,
  `shortname` varchar(32) DEFAULT NULL,
  `type` varchar(30) NOT NULL DEFAULT 'other',
  `ports` int(11) DEFAULT NULL,
  `secret` varchar(60) DEFAULT NULL,
  `server` varchar(64) DEFAULT NULL,
  `community` varchar(64) DEFAULT NULL,
  `description` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `notification_logs`
--

CREATE TABLE `notification_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `type` varchar(32) NOT NULL,
  `recipient` varchar(128) NOT NULL,
  `subject` varchar(255) DEFAULT NULL,
  `message` text NOT NULL,
  `status` varchar(16) NOT NULL DEFAULT 'pending',
  `sent_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `password_resets`
--

CREATE TABLE `password_resets` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `radacct`
--

CREATE TABLE `radacct` (
  `radacctid` bigint(20) UNSIGNED NOT NULL,
  `acctsessionid` varchar(64) DEFAULT NULL,
  `acctuniqueid` varchar(32) DEFAULT NULL,
  `username` varchar(64) DEFAULT NULL,
  `groupname` varchar(64) DEFAULT NULL,
  `realm` varchar(64) DEFAULT NULL,
  `nasipaddress` varchar(45) DEFAULT NULL,
  `nasportid` varchar(32) DEFAULT NULL,
  `nasporttype` varchar(32) DEFAULT NULL,
  `acctstarttime` datetime DEFAULT NULL,
  `acctupdatetime` datetime DEFAULT NULL,
  `acctstoptime` datetime DEFAULT NULL,
  `acctinterval` int(11) DEFAULT NULL,
  `acctsessiontime` int(11) DEFAULT NULL,
  `acctauthentic` varchar(32) DEFAULT NULL,
  `connectinfo_start` varchar(128) DEFAULT NULL,
  `connectinfo_stop` varchar(128) DEFAULT NULL,
  `acctinputoctets` bigint(20) NOT NULL DEFAULT 0,
  `acctoutputoctets` bigint(20) NOT NULL DEFAULT 0,
  `calledstationid` varchar(64) DEFAULT NULL,
  `callingstationid` varchar(64) DEFAULT NULL,
  `acctterminatecause` varchar(32) DEFAULT NULL,
  `servicetype` varchar(32) DEFAULT NULL,
  `framedprotocol` varchar(32) DEFAULT NULL,
  `framedipaddress` varchar(45) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `radcheck`
--

CREATE TABLE `radcheck` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `username` varchar(64) DEFAULT NULL,
  `attribute` varchar(64) DEFAULT NULL,
  `op` varchar(2) NOT NULL DEFAULT ':=',
  `value` varchar(253) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `radcheck`
--

INSERT INTO `radcheck` (`id`, `username`, `attribute`, `op`, `value`) VALUES
(1, 'john', 'Cleartext-Password', ':=', '$2y$10$8WWBGhoTzLYNI9meusJm3e6LTT.iZ0dA6TuL1X0XS870lXvhV6zsa'),
(2, 'john', 'Auth-Type', ':=', 'Accept'),
(3, 'jane', 'Cleartext-Password', ':=', '$2y$10$u6ocp5Dgp0cIiSnUtCIv/enVDRQ1vjGohPEraE8Ul8IaWtl2CGWIC'),
(4, 'jane', 'Auth-Type', ':=', 'Accept'),
(5, 'test', 'Cleartext-Password', ':=', '$2y$10$3knBQDAPpL2GQnaq.UInju8AG/ZR4gV.NA9NipGnwE0QIiIZP5yq6'),
(6, 'test', 'Auth-Type', ':=', 'Accept'),
(7, 'account', 'Cleartext-Password', ':=', '$2y$10$BTo/FuWQs8W.XjhLV7gtLucbS3uBWSYV2/xPM6HqF4c3nd2/bNiK2'),
(8, 'account', 'Auth-Type', ':=', 'Accept'),
(9, 'alice', 'Cleartext-Password', ':=', '$2y$10$8Z6pn/8tXkHDngNSt..7uu2cZpBJSeDTp8n8QIUWm3dpj5eWWKstm'),
(10, 'alice', 'Auth-Type', ':=', 'Accept'),
(11, 'bob', 'Cleartext-Password', ':=', '1235'),
(12, 'bob', 'Auth-Type', ':=', 'Accept'),
(13, 'carol', 'Cleartext-Password', ':=', '$2y$10$4aZsO6XlpZHcTiBJ53fTYuxvqSDRoCOjltDkyC0.lZjTCZ9nbMGni'),
(14, 'carol', 'Auth-Type', ':=', 'Accept'),
(15, 'lal82', 'Cleartext-Password', ':=', '1235'),
(16, 'lal82', 'Auth-Type', ':=', 'Accept'),
(17, 'birendra04', 'Cleartext-Password', ':=', '1235'),
(18, 'birendra04', 'Auth-Type', ':=', 'Accept'),
(19, 'manoj321235', 'Cleartext-Password', ':=', '1235'),
(20, 'manoj321235', 'Auth-Type', ':=', 'Reject');

-- --------------------------------------------------------

--
-- Table structure for table `radreply`
--

CREATE TABLE `radreply` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `username` varchar(64) DEFAULT NULL,
  `attribute` varchar(64) DEFAULT NULL,
  `op` varchar(2) NOT NULL DEFAULT ':=',
  `value` varchar(253) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `radreply`
--

INSERT INTO `radreply` (`id`, `username`, `attribute`, `op`, `value`) VALUES
(34, 'jane', 'Mikrotik-Rate-Limit', ':=', '25M/10M'),
(35, 'jane', 'ChilliSpot-Max-Total-Octets', ':=', '161061273600'),
(60, 'lal82', 'Mikrotik-Rate-Limit', ':=', '10M/5M'),
(61, 'birendra04', 'Mikrotik-Rate-Limit', ':=', '10M/5M'),
(63, 'carol', 'Mikrotik-Rate-Limit', ':=', '10M/5M'),
(76, 'alice', 'Mikrotik-Rate-Limit', ':=', '25M/10M'),
(77, 'alice', 'ChilliSpot-Max-Total-Octets', ':=', '161061273600'),
(79, 'test', 'Mikrotik-Rate-Limit', ':=', '10M/5M'),
(82, 'account', 'Mikrotik-Rate-Limit', ':=', '50M/25M'),
(83, 'account', 'ChilliSpot-Max-Total-Octets', ':=', '536870912000'),
(84, 'bob', 'Mikrotik-Rate-Limit', ':=', '50M/25M'),
(85, 'bob', 'ChilliSpot-Max-Total-Octets', ':=', '536870912000'),
(86, 'manoj321235', 'Mikrotik-Rate-Limit', ':=', '50M/25M'),
(87, 'manoj321235', 'ChilliSpot-Max-Total-Octets', ':=', '536870912000'),
(88, 'manoj321235', 'Framed-Pool', ':=', 'business'),
(99, 'john', 'Mikrotik-Rate-Limit', ':=', '50M/25M'),
(100, 'john', 'ChilliSpot-Max-Total-Octets', ':=', '536870912000');

-- --------------------------------------------------------

--
-- Table structure for table `radusergroup`
--

CREATE TABLE `radusergroup` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `username` varchar(64) DEFAULT NULL,
  `groupname` varchar(64) DEFAULT NULL,
  `priority` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `radusergroup`
--

INSERT INTO `radusergroup` (`id`, `username`, `groupname`, `priority`) VALUES
(21, 'jane', 'standard', 0),
(41, 'lal82', 'basic', 0),
(42, 'birendra04', 'basic', 0),
(44, 'carol', 'basic', 0),
(51, 'alice', 'standard', 0),
(53, 'test', 'basic', 0),
(55, 'account', 'premium', 0),
(56, 'bob', 'basic', 0),
(57, 'manoj321235', 'basic', 0),
(63, 'john', 'premium', 0);

-- --------------------------------------------------------

--
-- Table structure for table `rm_ap`
--

CREATE TABLE `rm_ap` (
  `apname` varchar(128) NOT NULL,
  `apipaddress` varchar(45) DEFAULT NULL,
  `accessmode` varchar(16) NOT NULL DEFAULT 'SNMP',
  `snmp_community` varchar(64) DEFAULT NULL,
  `apiusername` varchar(64) DEFAULT NULL,
  `apipassword` varchar(64) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `enable` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `rm_card_series`
--

CREATE TABLE `rm_card_series` (
  `series` varchar(64) NOT NULL,
  `cardtype` varchar(16) NOT NULL DEFAULT 'refill',
  `quantity` int(11) NOT NULL DEFAULT 0,
  `gross_value` decimal(10,2) NOT NULL DEFAULT 0.00,
  `valid_till` date DEFAULT NULL,
  `generated_on` datetime DEFAULT NULL,
  `servicename` varchar(32) DEFAULT NULL,
  `dl_limit` bigint(20) DEFAULT NULL,
  `ul_limit` bigint(20) DEFAULT NULL,
  `total_limit` bigint(20) DEFAULT NULL,
  `online_time_limit` int(11) DEFAULT NULL,
  `expiration_type` varchar(32) DEFAULT NULL,
  `available_time` int(11) DEFAULT NULL,
  `pin_length` int(11) NOT NULL DEFAULT 6,
  `password_length` int(11) NOT NULL DEFAULT 6,
  `simuse` int(11) NOT NULL DEFAULT 1,
  `prefix` varchar(8) DEFAULT NULL,
  `groupname` varchar(32) DEFAULT NULL,
  `sms_verify` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rm_card_series`
--

INSERT INTO `rm_card_series` (`series`, `cardtype`, `quantity`, `gross_value`, `valid_till`, `generated_on`, `servicename`, `dl_limit`, `ul_limit`, `total_limit`, `online_time_limit`, `expiration_type`, `available_time`, `pin_length`, `password_length`, `simuse`, `prefix`, `groupname`, `sms_verify`, `created_at`, `updated_at`) VALUES
('prepaid', 'refill', 1, 22.60, NULL, NULL, 'silver', NULL, NULL, NULL, NULL, NULL, NULL, 6, 6, 1, NULL, NULL, 0, '2026-06-08 20:08:56', '2026-06-08 20:08:56');

-- --------------------------------------------------------

--
-- Table structure for table `rm_classic_cards`
--

CREATE TABLE `rm_classic_cards` (
  `pin` varchar(64) NOT NULL,
  `password` varchar(64) DEFAULT NULL,
  `status` varchar(16) NOT NULL DEFAULT 'active',
  `gross_value` decimal(10,2) NOT NULL DEFAULT 0.00,
  `generated_on` datetime DEFAULT NULL,
  `activated_by` varchar(32) DEFAULT NULL,
  `activated_on` datetime DEFAULT NULL,
  `valid_till` date DEFAULT NULL,
  `servicename` varchar(32) DEFAULT NULL,
  `dl_limit` bigint(20) DEFAULT NULL,
  `ul_limit` bigint(20) DEFAULT NULL,
  `total_limit` bigint(20) DEFAULT NULL,
  `online_time_limit` int(11) DEFAULT NULL,
  `expiration` date DEFAULT NULL,
  `available_time` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `rm_cmts`
--

CREATE TABLE `rm_cmts` (
  `cmtsname` varchar(128) NOT NULL,
  `cmtsipaddress` varchar(45) DEFAULT NULL,
  `snmp_community` varchar(64) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `rm_dynamic_rates`
--

CREATE TABLE `rm_dynamic_rates` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `day_of_week` tinyint(4) DEFAULT NULL,
  `start_time` time DEFAULT NULL,
  `end_time` time DEFAULT NULL,
  `dl_rate` int(11) DEFAULT NULL,
  `ul_rate` int(11) DEFAULT NULL,
  `burst_dl` int(11) DEFAULT NULL,
  `burst_ul` int(11) DEFAULT NULL,
  `burst_threshold_dl` int(11) DEFAULT NULL,
  `burst_threshold_ul` int(11) DEFAULT NULL,
  `burst_time_dl` int(11) DEFAULT NULL,
  `burst_time_ul` int(11) DEFAULT NULL,
  `priority` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `rm_ias_templates`
--

CREATE TABLE `rm_ias_templates` (
  `iasname` varchar(64) NOT NULL,
  `enable` tinyint(1) NOT NULL DEFAULT 1,
  `price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `servicename` varchar(32) DEFAULT NULL,
  `expiration_date` date DEFAULT NULL,
  `dl_limit` bigint(20) DEFAULT NULL,
  `ul_limit` bigint(20) DEFAULT NULL,
  `total_limit` bigint(20) DEFAULT NULL,
  `online_time_limit` int(11) DEFAULT NULL,
  `expiration_type` varchar(32) DEFAULT NULL,
  `available_time` int(11) DEFAULT NULL,
  `simuse` int(11) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `rm_invoices`
--

CREATE TABLE `rm_invoices` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `inv_number` varchar(64) DEFAULT NULL,
  `inv_date` datetime DEFAULT NULL,
  `username` varchar(32) DEFAULT NULL,
  `managername` varchar(32) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `price_net` decimal(10,2) NOT NULL DEFAULT 0.00,
  `price_gross` decimal(10,2) NOT NULL DEFAULT 0.00,
  `vat` decimal(10,2) NOT NULL DEFAULT 0.00,
  `vat_percent` decimal(5,2) NOT NULL DEFAULT 0.00,
  `paymode` varchar(32) DEFAULT NULL,
  `payment_completed_on` datetime DEFAULT NULL,
  `comment` text DEFAULT NULL,
  `dl_added` bigint(20) DEFAULT NULL,
  `ul_added` bigint(20) DEFAULT NULL,
  `total_added` bigint(20) DEFAULT NULL,
  `time_added` int(11) DEFAULT NULL,
  `days_added` int(11) DEFAULT NULL,
  `new_dl_limit` bigint(20) DEFAULT NULL,
  `new_ul_limit` bigint(20) DEFAULT NULL,
  `new_total_limit` bigint(20) DEFAULT NULL,
  `new_expiration` date DEFAULT NULL,
  `new_online_time` int(11) DEFAULT NULL,
  `balance` decimal(10,2) DEFAULT NULL,
  `gw_transaction_id` varchar(128) DEFAULT NULL,
  `fullname` varchar(128) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `city` varchar(64) DEFAULT NULL,
  `zip` varchar(16) DEFAULT NULL,
  `country` varchar(64) DEFAULT NULL,
  `state` varchar(64) DEFAULT NULL,
  `inv_type` varchar(32) DEFAULT NULL,
  `paid` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rm_invoices`
--

INSERT INTO `rm_invoices` (`id`, `inv_number`, `inv_date`, `username`, `managername`, `description`, `price_net`, `price_gross`, `vat`, `vat_percent`, `paymode`, `payment_completed_on`, `comment`, `dl_added`, `ul_added`, `total_added`, `time_added`, `days_added`, `new_dl_limit`, `new_ul_limit`, `new_total_limit`, `new_expiration`, `new_online_time`, `balance`, `gw_transaction_id`, `fullname`, `address`, `city`, `zip`, `country`, `state`, `inv_type`, `paid`, `created_at`, `updated_at`) VALUES
(1, 'INV-20260606-8673', '2026-06-06 19:54:36', 'lal82', 'account', 'Topup - bronze', 10.00, 11.30, 1.30, 13.00, 'topup', '2026-06-06 19:54:36', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-09-04', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 14:09:36', '2026-06-06 14:09:36'),
(2, 'INV-20260606-8873', '2026-06-06 19:55:32', 'birendra04', 'account', 'Topup - bronze', 10.00, 11.30, 1.30, 13.00, 'topup', '2026-06-06 19:55:32', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-08-05', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 14:10:32', '2026-06-06 14:10:32'),
(3, 'INV-20260606-5821', '2026-06-06 19:58:29', 'lal82', 'account', 'Topup - bronze', 10.00, 11.30, 1.30, 13.00, 'topup', '2026-06-06 19:58:29', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-10-04', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 14:13:29', '2026-06-06 14:13:29'),
(4, 'INV-20260606-6420', '2026-06-06 20:24:37', 'lal82', 'account', 'Topup - bronze', 10.00, 11.30, 1.30, 13.00, 'topup', '2026-06-06 20:24:37', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-11-03', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 14:39:37', '2026-06-06 14:39:37'),
(5, 'INV-20260606-7444', '2026-06-06 20:34:01', 'birendra04', 'account', 'Topup - bronze', 10.00, 11.30, 1.30, 13.00, 'topup', '2026-06-06 20:34:01', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-09-04', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 14:49:01', '2026-06-06 14:49:01'),
(6, 'INV-20260606-4800', '2026-06-06 20:46:52', NULL, 'reseller1', 'Deposit - Khalti', 1000.00, 1000.00, 0.00, 0.00, 'deposit', '2026-06-06 20:47:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '14', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 15:01:52', '2026-06-06 15:02:39'),
(7, 'INV-20260608-3042', '2026-06-08 17:48:15', 'bob', 'reseller1', 'Topup - gold', 35.00, 39.55, 4.55, 13.00, 'topup', '2026-06-08 17:48:15', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-07-08', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-08 12:03:15', '2026-06-08 12:03:15'),
(8, 'INV-20260609-3898', '2026-06-09 01:54:26', 'john', 'UCP', 'Refill Card - prepaid (6YHYCX)', 22.60, 22.60, 0.00, 0.00, 'card', '2026-06-09 01:54:26', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-08 20:09:26', '2026-06-08 20:09:26'),
(9, 'INV-20260609-8538', '2026-06-09 01:59:17', 'john', 'admin', 'Service renewal - gold', 39.55, 39.55, 0.00, 0.00, 'balance', '2026-06-09 01:59:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-08 20:14:17', '2026-06-08 20:14:17');

-- --------------------------------------------------------

--
-- Table structure for table `rm_ippools`
--

CREATE TABLE `rm_ippools` (
  `poolname` varchar(32) NOT NULL,
  `first_ip` varchar(45) DEFAULT NULL,
  `last_ip` varchar(45) DEFAULT NULL,
  `next_pool` varchar(32) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `type` varchar(16) NOT NULL DEFAULT 'RADIUS',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rm_ippools`
--

INSERT INTO `rm_ippools` (`poolname`, `first_ip`, `last_ip`, `next_pool`, `description`, `type`, `created_at`, `updated_at`) VALUES
('business', '10.0.20.10', '10.0.20.100', NULL, 'Business clients pool', 'RADIUS', '2026-06-06 11:31:13', '2026-06-06 11:31:13'),
('home_users', '192.168.10.10', '192.168.10.200', NULL, 'Home users pool', 'RADIUS', '2026-06-06 11:31:13', '2026-06-06 11:31:13');

-- --------------------------------------------------------

--
-- Table structure for table `rm_managers`
--

CREATE TABLE `rm_managers` (
  `managername` varchar(32) NOT NULL,
  `password` varchar(255) NOT NULL,
  `firstname` varchar(64) DEFAULT NULL,
  `lastname` varchar(64) DEFAULT NULL,
  `company` varchar(128) DEFAULT NULL,
  `email` varchar(64) DEFAULT NULL,
  `phone` varchar(32) DEFAULT NULL,
  `mobile` varchar(32) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `city` varchar(64) DEFAULT NULL,
  `zip` varchar(16) DEFAULT NULL,
  `country` varchar(64) DEFAULT NULL,
  `state` varchar(64) DEFAULT NULL,
  `vatid` varchar(32) DEFAULT NULL,
  `balance` decimal(10,2) NOT NULL DEFAULT 0.00,
  `photo` varchar(255) DEFAULT NULL,
  `comment` text DEFAULT NULL,
  `enable` tinyint(1) NOT NULL DEFAULT 1,
  `language` varchar(16) NOT NULL DEFAULT 'English',
  `list_users` tinyint(1) NOT NULL DEFAULT 1,
  `register_users` tinyint(1) NOT NULL DEFAULT 0,
  `edit_users` tinyint(1) NOT NULL DEFAULT 0,
  `delete_users` tinyint(1) NOT NULL DEFAULT 0,
  `access_invoices` tinyint(1) NOT NULL DEFAULT 0,
  `access_all_invoices` tinyint(1) NOT NULL DEFAULT 0,
  `edit_invoices` tinyint(1) NOT NULL DEFAULT 0,
  `allow_negative_balance` tinyint(1) NOT NULL DEFAULT 0,
  `list_managers` tinyint(1) NOT NULL DEFAULT 0,
  `register_managers` tinyint(1) NOT NULL DEFAULT 0,
  `edit_managers` tinyint(1) NOT NULL DEFAULT 0,
  `delete_managers` tinyint(1) NOT NULL DEFAULT 0,
  `list_online_users` tinyint(1) NOT NULL DEFAULT 0,
  `disconnect_users` tinyint(1) NOT NULL DEFAULT 0,
  `billing_functions` tinyint(1) NOT NULL DEFAULT 0,
  `overall_traffic_report` tinyint(1) NOT NULL DEFAULT 0,
  `card_system_ias` tinyint(1) NOT NULL DEFAULT 0,
  `list_services` tinyint(1) NOT NULL DEFAULT 0,
  `register_services` tinyint(1) NOT NULL DEFAULT 0,
  `edit_services` tinyint(1) NOT NULL DEFAULT 0,
  `delete_services` tinyint(1) NOT NULL DEFAULT 0,
  `access_all_users` tinyint(1) NOT NULL DEFAULT 0,
  `allow_discount_prices` tinyint(1) NOT NULL DEFAULT 0,
  `edit_privileged_user_data` tinyint(1) NOT NULL DEFAULT 0,
  `enable_canceling_invoices` tinyint(1) NOT NULL DEFAULT 0,
  `maintain_aps` tinyint(1) NOT NULL DEFAULT 0,
  `connection_report` tinyint(1) NOT NULL DEFAULT 0,
  `accounting_summary` tinyint(1) NOT NULL DEFAULT 0,
  `payment_type` varchar(32) NOT NULL DEFAULT 'cash',
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `edit_mac_address` tinyint(1) NOT NULL DEFAULT 0,
  `manage_olts` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rm_managers`
--

INSERT INTO `rm_managers` (`managername`, `password`, `firstname`, `lastname`, `company`, `email`, `phone`, `mobile`, `address`, `city`, `zip`, `country`, `state`, `vatid`, `balance`, `photo`, `comment`, `enable`, `language`, `list_users`, `register_users`, `edit_users`, `delete_users`, `access_invoices`, `access_all_invoices`, `edit_invoices`, `allow_negative_balance`, `list_managers`, `register_managers`, `edit_managers`, `delete_managers`, `list_online_users`, `disconnect_users`, `billing_functions`, `overall_traffic_report`, `card_system_ias`, `list_services`, `register_services`, `edit_services`, `delete_services`, `access_all_users`, `allow_discount_prices`, `edit_privileged_user_data`, `enable_canceling_invoices`, `maintain_aps`, `connection_report`, `accounting_summary`, `payment_type`, `remember_token`, `created_at`, `updated_at`, `edit_mac_address`, `manage_olts`) VALUES
('account', '$2y$10$jIOp4UwWayU/4fWvTLmkQujP7z5WM7JT5Nsoc/xWQ27juTAX7NFJ.', 'Csu', 'Luv', 'ShikharNet', 'csuluv@gmail.com', '9840057977', NULL, 'Dodhara Chandani', 'Kanchanpur', '10400', 'Nepal', NULL, NULL, 3487.00, NULL, NULL, 1, 'English', 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 'cash', NULL, '2026-06-06 09:48:14', '2026-06-07 10:07:07', 1, 0),
('admin', '$2y$10$47QC/du4Y.3cgmPcCNH04.6/Q1K1WBWsYGx9bt3cc6plUWS.Tapzu', 'Sujit', 'Thapa', 'Sudurlink Networks', 'admin@radius.local', '9840057977', '9840057977', 'Dodhara Chandani', 'Kanchanpur', '10400', 'Nepal', NULL, '600455578', 0.00, NULL, NULL, 1, 'English', 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 'cash', NULL, '2026-06-06 04:23:37', '2026-06-08 21:10:57', 1, 1),
('reseller1', '$2y$10$BrpdrzkCWBfjJ2yyTYtHzeUVmOJSg7xGR2s9CUK8qbpDYX8C3LVc.', 'Reseller', 'One', NULL, 'reseller1@radius.local', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1960.45, NULL, NULL, 1, 'English', 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'cash', NULL, '2026-06-06 11:25:13', '2026-06-08 12:03:15', 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `rm_nas`
--

CREATE TABLE `rm_nas` (
  `nasname` varchar(128) NOT NULL,
  `nasipaddress` varchar(45) DEFAULT NULL,
  `type` varchar(32) NOT NULL DEFAULT 'Mikrotik',
  `secret` varchar(64) DEFAULT NULL,
  `password` varchar(64) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `community` varchar(64) DEFAULT NULL,
  `apiusername` varchar(64) DEFAULT NULL,
  `apipassword` varchar(64) DEFAULT NULL,
  `enable_mtik_api` tinyint(1) NOT NULL DEFAULT 0,
  `wifi_interface` varchar(64) NOT NULL DEFAULT 'wlan1',
  `cisco_bandwidth` varchar(32) NOT NULL DEFAULT 'none',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rm_nas`
--

INSERT INTO `rm_nas` (`nasname`, `nasipaddress`, `type`, `secret`, `password`, `description`, `community`, `apiusername`, `apipassword`, `enable_mtik_api`, `wifi_interface`, `cisco_bandwidth`, `created_at`, `updated_at`) VALUES
('10.0.0.1', '10.0.0.1', 'Mikrotik', 'radius123', NULL, 'Main Mikrotik Router', NULL, NULL, NULL, 0, 'wlan1', 'none', '2026-06-06 11:31:13', '2026-06-06 11:31:13'),
('10.0.0.2', '10.0.0.2', 'Mikrotik', 'radius123', NULL, 'Secondary Mikrotik Router', NULL, NULL, NULL, 0, 'wlan1', 'none', '2026-06-06 11:31:13', '2026-06-06 11:31:13');

-- --------------------------------------------------------

--
-- Table structure for table `rm_olts`
--

CREATE TABLE `rm_olts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(64) NOT NULL,
  `ip` varchar(45) NOT NULL,
  `port` int(11) NOT NULL DEFAULT 161,
  `vendor` enum('vsol','bdcom','hsgq','huawei') NOT NULL,
  `model` varchar(64) DEFAULT NULL,
  `snmp_community` varchar(64) DEFAULT NULL,
  `snmp_version` varchar(8) NOT NULL DEFAULT 'v2c',
  `username` varchar(64) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `ssh_port` int(11) NOT NULL DEFAULT 22,
  `location` varchar(128) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `enable` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `rm_postauth`
--

CREATE TABLE `rm_postauth` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `username` varchar(64) DEFAULT NULL,
  `pass` varchar(64) DEFAULT NULL,
  `reply` varchar(32) DEFAULT NULL,
  `nasipaddress` varchar(45) DEFAULT NULL,
  `authdate` datetime DEFAULT NULL,
  `calledstationid` varchar(64) DEFAULT NULL,
  `callingstationid` varchar(64) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `rm_refill_cards`
--

CREATE TABLE `rm_refill_cards` (
  `pin` varchar(64) NOT NULL,
  `series` varchar(64) DEFAULT NULL,
  `password` varchar(64) DEFAULT NULL,
  `status` varchar(16) NOT NULL DEFAULT 'active',
  `gross_value` decimal(10,2) NOT NULL DEFAULT 0.00,
  `generated_on` datetime DEFAULT NULL,
  `activated_by` varchar(32) DEFAULT NULL,
  `activated_on` datetime DEFAULT NULL,
  `valid_till` date DEFAULT NULL,
  `servicename` varchar(32) DEFAULT NULL,
  `dl_limit` bigint(20) DEFAULT NULL,
  `ul_limit` bigint(20) DEFAULT NULL,
  `total_limit` bigint(20) DEFAULT NULL,
  `online_time_limit` int(11) DEFAULT NULL,
  `expiration` date DEFAULT NULL,
  `available_time` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rm_refill_cards`
--

INSERT INTO `rm_refill_cards` (`pin`, `series`, `password`, `status`, `gross_value`, `generated_on`, `activated_by`, `activated_on`, `valid_till`, `servicename`, `dl_limit`, `ul_limit`, `total_limit`, `online_time_limit`, `expiration`, `available_time`, `created_at`, `updated_at`) VALUES
('6YHYCX', 'prepaid', 'NP6VBZ', 'used', 22.60, '2026-06-09 01:53:56', 'john', '2026-06-09 01:54:26', NULL, 'silver', NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-08 20:08:56', '2026-06-08 20:09:26');

-- --------------------------------------------------------

--
-- Table structure for table `rm_scheduled_services`
--

CREATE TABLE `rm_scheduled_services` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `username` varchar(32) DEFAULT NULL,
  `old_service` varchar(32) DEFAULT NULL,
  `new_service` varchar(32) DEFAULT NULL,
  `requested_on` datetime DEFAULT NULL,
  `requested_by` varchar(32) DEFAULT NULL,
  `scheduled_to` datetime DEFAULT NULL,
  `status` varchar(16) NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rm_scheduled_services`
--

INSERT INTO `rm_scheduled_services` (`id`, `username`, `old_service`, `new_service`, `requested_on`, `requested_by`, `scheduled_to`, `status`, `created_at`, `updated_at`) VALUES
(1, 'bob', 'gold', 'silver', '2026-06-06 19:34:14', 'admin', '2026-06-08 00:00:00', 'approved', '2026-06-06 13:49:14', '2026-06-07 10:10:48');

-- --------------------------------------------------------

--
-- Table structure for table `rm_services`
--

CREATE TABLE `rm_services` (
  `srvname` varchar(32) NOT NULL,
  `enable` tinyint(1) NOT NULL DEFAULT 1,
  `srctype` tinyint(4) NOT NULL DEFAULT 0,
  `price_net` decimal(10,2) NOT NULL,
  `price_gross` decimal(10,2) NOT NULL,
  `vat` decimal(5,2) NOT NULL,
  `dl_limit` bigint(20) DEFAULT NULL,
  `ul_limit` bigint(20) DEFAULT NULL,
  `total_limit` bigint(20) DEFAULT NULL,
  `expiration_limit` int(11) DEFAULT NULL,
  `online_time_limit` int(11) DEFAULT NULL,
  `dl_rate` int(11) DEFAULT NULL,
  `ul_rate` int(11) DEFAULT NULL,
  `burst_dl` int(11) DEFAULT NULL,
  `burst_ul` int(11) DEFAULT NULL,
  `burst_threshold_dl` int(11) DEFAULT NULL,
  `burst_threshold_ul` int(11) DEFAULT NULL,
  `burst_time_dl` int(11) DEFAULT NULL,
  `burst_time_ul` int(11) DEFAULT NULL,
  `priority` int(11) NOT NULL DEFAULT 0,
  `ippool` varchar(32) DEFAULT NULL,
  `add_mode_date` tinyint(1) NOT NULL DEFAULT 0,
  `add_mode_traffic` tinyint(1) NOT NULL DEFAULT 0,
  `add_mode_time` tinyint(1) NOT NULL DEFAULT 0,
  `date_unit` varchar(32) DEFAULT NULL,
  `traffic_unit_dl` bigint(20) DEFAULT NULL,
  `traffic_unit_ul` bigint(20) DEFAULT NULL,
  `traffic_unit_total` bigint(20) DEFAULT NULL,
  `time_unit` int(11) DEFAULT NULL,
  `min_amount` decimal(10,2) DEFAULT NULL,
  `min_additional_amount` decimal(10,2) DEFAULT NULL,
  `additional_price_net` decimal(10,2) DEFAULT NULL,
  `additional_price_gross` decimal(10,2) DEFAULT NULL,
  `reset_ctr` tinyint(1) NOT NULL DEFAULT 0,
  `daily_dl_quota` bigint(20) DEFAULT NULL,
  `daily_ul_quota` bigint(20) DEFAULT NULL,
  `daily_time_quota` int(11) DEFAULT NULL,
  `daily_total_quota` bigint(20) DEFAULT NULL,
  `cisco_policymap_dl` varchar(64) DEFAULT NULL,
  `cisco_policymap_ul` varchar(64) DEFAULT NULL,
  `carry_over_mb` int(11) DEFAULT NULL,
  `ignore_static_ip` tinyint(1) NOT NULL DEFAULT 0,
  `generate_tftp_boot` tinyint(1) NOT NULL DEFAULT 0,
  `advanced_cm_config` tinyint(1) NOT NULL DEFAULT 0,
  `available_ucp` tinyint(1) NOT NULL DEFAULT 1,
  `auto_renew` tinyint(1) NOT NULL DEFAULT 0,
  `next_expired_service` varchar(32) DEFAULT NULL,
  `next_daily_service` varchar(32) DEFAULT NULL,
  `next_disabled_service` varchar(32) DEFAULT NULL,
  `allowed_nasses` text DEFAULT NULL,
  `available_for_managers` text DEFAULT NULL,
  `custom_radius_attrs` text DEFAULT NULL,
  `description` text DEFAULT NULL,
  `access_list_entry` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rm_services`
--

INSERT INTO `rm_services` (`srvname`, `enable`, `srctype`, `price_net`, `price_gross`, `vat`, `dl_limit`, `ul_limit`, `total_limit`, `expiration_limit`, `online_time_limit`, `dl_rate`, `ul_rate`, `burst_dl`, `burst_ul`, `burst_threshold_dl`, `burst_threshold_ul`, `burst_time_dl`, `burst_time_ul`, `priority`, `ippool`, `add_mode_date`, `add_mode_traffic`, `add_mode_time`, `date_unit`, `traffic_unit_dl`, `traffic_unit_ul`, `traffic_unit_total`, `time_unit`, `min_amount`, `min_additional_amount`, `additional_price_net`, `additional_price_gross`, `reset_ctr`, `daily_dl_quota`, `daily_ul_quota`, `daily_time_quota`, `daily_total_quota`, `cisco_policymap_dl`, `cisco_policymap_ul`, `carry_over_mb`, `ignore_static_ip`, `generate_tftp_boot`, `advanced_cm_config`, `available_ucp`, `auto_renew`, `next_expired_service`, `next_daily_service`, `next_disabled_service`, `allowed_nasses`, `available_for_managers`, `custom_radius_attrs`, `description`, `access_list_entry`, `created_at`, `updated_at`) VALUES
('bronze', 1, 0, 10.00, 11.30, 13.00, NULL, NULL, 0, 30, NULL, 10, 5, NULL, NULL, NULL, NULL, NULL, NULL, 0, 'business', 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, 0, 0, 1, 0, NULL, NULL, NULL, '10.0.0.1,10.0.0.2', 'account,admin,reseller1', NULL, 'Bronze plan - 10Mbps/5Mbps, 50GB', NULL, '2026-06-06 11:31:13', '2026-06-06 12:02:43'),
('gold', 1, 0, 35.00, 39.55, 13.00, NULL, NULL, 512000, 30, NULL, 50, 25, NULL, NULL, NULL, NULL, NULL, NULL, 0, 'business', 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 1, 0, NULL, NULL, NULL, '10.0.0.1,10.0.0.2', 'account,admin,reseller1', NULL, 'Gold plan - 50Mbps/25Mbps, 500GB', NULL, '2026-06-06 11:31:13', '2026-06-06 13:12:52'),
('silver', 1, 0, 20.00, 22.60, 13.00, NULL, NULL, 153600, 30, NULL, 25, 10, NULL, NULL, NULL, NULL, NULL, NULL, 0, 'home_users', 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 1, 0, NULL, NULL, NULL, '10.0.0.1,10.0.0.2', 'account,admin,reseller1', NULL, 'Silver plan - 25Mbps/10Mbps, 150GB', NULL, '2026-06-06 11:31:13', '2026-06-06 13:13:08');

-- --------------------------------------------------------

--
-- Table structure for table `rm_services_history`
--

CREATE TABLE `rm_services_history` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `username` varchar(32) DEFAULT NULL,
  `srvname` varchar(32) DEFAULT NULL,
  `from_date` datetime DEFAULT NULL,
  `to_date` datetime DEFAULT NULL,
  `total_dl` bigint(20) NOT NULL DEFAULT 0,
  `total_ul` bigint(20) NOT NULL DEFAULT 0,
  `online_time` int(11) NOT NULL DEFAULT 0,
  `net_price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `vat` decimal(10,2) NOT NULL DEFAULT 0.00,
  `price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `rm_settings`
--

CREATE TABLE `rm_settings` (
  `setting` varchar(64) NOT NULL,
  `value` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rm_settings`
--

INSERT INTO `rm_settings` (`setting`, `value`) VALUES
('bg_color', '#f0f9ff'),
('card_color', '#ffffff'),
('company_name', 'Sudur Link Network'),
('currency', 'NPR'),
('grace_period', '3'),
('language', 'English'),
('mail_encryption', 'tls'),
('mail_from_address', 'csuu1990@gmail.com'),
('mail_from_name', 'Admin'),
('mail_host', 'smtp.gmail.com'),
('mail_mailer', ''),
('mail_password', ''),
('mail_port', '587'),
('mail_username', 'csuu1990@gmail.com'),
('sidebar_color', '#e0f2fe'),
('sms_api_key', ''),
('sms_api_url', ''),
('sms_enabled', '1'),
('sms_sender_id', 'Admin'),
('text_color', '#1e293b'),
('theme_color', '#0ea5e9'),
('vat_percent', '13');

-- --------------------------------------------------------

--
-- Table structure for table `rm_special_accounting`
--

CREATE TABLE `rm_special_accounting` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `day_of_week` tinyint(4) DEFAULT NULL,
  `start_time` time DEFAULT NULL,
  `end_time` time DEFAULT NULL,
  `time_ratio` decimal(5,2) NOT NULL DEFAULT 1.00,
  `dl_ratio` decimal(5,2) NOT NULL DEFAULT 1.00,
  `ul_ratio` decimal(5,2) NOT NULL DEFAULT 1.00,
  `connection_allowed` varchar(8) NOT NULL DEFAULT 'yes',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `rm_syslog`
--

CREATE TABLE `rm_syslog` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `timestamp` datetime DEFAULT NULL,
  `name` varchar(64) DEFAULT NULL,
  `ip` varchar(45) DEFAULT NULL,
  `event_description` text DEFAULT NULL,
  `additional_data` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `rm_usergroups`
--

CREATE TABLE `rm_usergroups` (
  `groupname` varchar(32) NOT NULL,
  `description` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rm_usergroups`
--

INSERT INTO `rm_usergroups` (`groupname`, `description`) VALUES
('basic', 'Basic users - limited speed'),
('premium', 'Premium users - high speed'),
('standard', 'Standard users - normal speed');

-- --------------------------------------------------------

--
-- Table structure for table `rm_users`
--

CREATE TABLE `rm_users` (
  `username` varchar(32) NOT NULL,
  `password` varchar(64) DEFAULT NULL,
  `enableuser` tinyint(1) NOT NULL DEFAULT 1,
  `acctype` tinyint(4) NOT NULL DEFAULT 0,
  `expiration` date DEFAULT NULL,
  `graced_at` timestamp NULL DEFAULT NULL,
  `createdon` datetime DEFAULT NULL,
  `owner` varchar(32) DEFAULT NULL,
  `firstname` varchar(64) DEFAULT NULL,
  `lastname` varchar(64) DEFAULT NULL,
  `company` varchar(128) DEFAULT NULL,
  `email` varchar(64) DEFAULT NULL,
  `phone` varchar(32) DEFAULT NULL,
  `mobile` varchar(32) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `city` varchar(64) DEFAULT NULL,
  `zip` varchar(16) DEFAULT NULL,
  `country` varchar(64) DEFAULT NULL,
  `state` varchar(64) DEFAULT NULL,
  `vatid` varchar(32) DEFAULT NULL,
  `comment` text DEFAULT NULL,
  `static_ip` varchar(45) DEFAULT NULL,
  `mac` varchar(17) DEFAULT NULL,
  `maccm` varchar(17) DEFAULT NULL,
  `simuse` int(11) NOT NULL DEFAULT 0,
  `deposit` decimal(10,2) NOT NULL DEFAULT 0.00,
  `service` varchar(32) DEFAULT NULL,
  `contractid` varchar(64) DEFAULT NULL,
  `contract_valid_till` date DEFAULT NULL,
  `geolocation` varchar(64) DEFAULT NULL,
  `language` varchar(16) NOT NULL DEFAULT 'English',
  `invoice_alert` tinyint(1) NOT NULL DEFAULT 0,
  `email_alert` tinyint(1) NOT NULL DEFAULT 0,
  `sms_alert` tinyint(1) NOT NULL DEFAULT 0,
  `edit_ucp_profile` tinyint(1) NOT NULL DEFAULT 0,
  `edit_ucp_password` tinyint(1) NOT NULL DEFAULT 0,
  `flags` text DEFAULT NULL,
  `groupname` varchar(32) DEFAULT NULL,
  `ippool` varchar(32) DEFAULT NULL,
  `ip_mode` varchar(16) DEFAULT NULL,
  `cm_ip_mode` varchar(16) DEFAULT NULL,
  `verification_code` varchar(64) DEFAULT NULL,
  `verified` tinyint(1) NOT NULL DEFAULT 0,
  `callerid` varchar(32) DEFAULT NULL,
  `cpe_ip` varchar(45) DEFAULT NULL,
  `cm_ip` varchar(45) DEFAULT NULL,
  `cpe_mac` varchar(17) DEFAULT NULL,
  `total_limit` bigint(20) DEFAULT NULL,
  `dl_limit` bigint(20) DEFAULT NULL,
  `ul_limit` bigint(20) DEFAULT NULL,
  `online_time_limit` int(11) DEFAULT NULL,
  `dl_rate` int(11) DEFAULT NULL,
  `ul_rate` int(11) DEFAULT NULL,
  `burst_dl` int(11) DEFAULT NULL,
  `burst_ul` int(11) DEFAULT NULL,
  `burst_threshold_dl` int(11) DEFAULT NULL,
  `burst_threshold_ul` int(11) DEFAULT NULL,
  `burst_time_dl` int(11) DEFAULT NULL,
  `burst_time_ul` int(11) DEFAULT NULL,
  `priority` int(11) NOT NULL DEFAULT 0,
  `custom_radius_attrs` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rm_users`
--

INSERT INTO `rm_users` (`username`, `password`, `enableuser`, `acctype`, `expiration`, `graced_at`, `createdon`, `owner`, `firstname`, `lastname`, `company`, `email`, `phone`, `mobile`, `address`, `city`, `zip`, `country`, `state`, `vatid`, `comment`, `static_ip`, `mac`, `maccm`, `simuse`, `deposit`, `service`, `contractid`, `contract_valid_till`, `geolocation`, `language`, `invoice_alert`, `email_alert`, `sms_alert`, `edit_ucp_profile`, `edit_ucp_password`, `flags`, `groupname`, `ippool`, `ip_mode`, `cm_ip_mode`, `verification_code`, `verified`, `callerid`, `cpe_ip`, `cm_ip`, `cpe_mac`, `total_limit`, `dl_limit`, `ul_limit`, `online_time_limit`, `dl_rate`, `ul_rate`, `burst_dl`, `burst_ul`, `burst_threshold_dl`, `burst_threshold_ul`, `burst_time_dl`, `burst_time_ul`, `priority`, `custom_radius_attrs`, `created_at`, `updated_at`) VALUES
('account', '$2y$10$BTo/FuWQs8W.XjhLV7gtLucbS3uBWSYV2/xPM6HqF4c3nd2/bNiK2', 1, 1, '2026-06-12', '2026-06-08 19:29:23', '2026-06-06 17:08:34', 'admin', 'Account', 'User', 'Finance Ltd', 'account@example.com', '5559876543', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '[Grace] sadsad\n[Grace] grace', NULL, NULL, NULL, 0, 500.00, 'gold', NULL, NULL, NULL, 'English', 0, 0, 0, 0, 0, NULL, 'premium', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-06-06 11:23:34', '2026-06-08 19:29:23'),
('alice', '$2y$10$8Z6pn/8tXkHDngNSt..7uu2cZpBJSeDTp8n8QIUWm3dpj5eWWKstm', 1, 0, '2026-06-12', '2026-06-08 19:27:32', '2026-06-06 17:10:13', 'reseller1', 'Alice', 'Johnson', NULL, 'alice@example.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '[Grace] grace', NULL, NULL, NULL, 0, 75.00, 'silver', NULL, NULL, NULL, 'English', 0, 0, 0, 0, 0, NULL, 'standard', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-06-06 11:25:13', '2026-06-08 19:27:32'),
('birendra04', '1235', 1, 0, '2026-09-04', NULL, NULL, 'account', 'Sujit', 'Thapa', NULL, 'thsujit@gmail.com', NULL, '9813994513', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0.00, 'bronze', NULL, NULL, NULL, 'English', 0, 0, 0, 0, 0, NULL, 'basic', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-06-06 13:17:57', '2026-06-06 14:49:01'),
('bob', '1235', 1, 0, '2026-06-07', NULL, '2026-06-06 17:10:13', 'reseller1', 'Bob', 'Williams', NULL, 'bob@example.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '[Grace] grace', NULL, NULL, NULL, 0, 0.00, 'gold', NULL, NULL, NULL, 'English', 0, 0, 0, 0, 0, NULL, 'basic', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-06-06 11:25:13', '2026-06-08 19:36:07'),
('carol', '$2y$10$4aZsO6XlpZHcTiBJ53fTYuxvqSDRoCOjltDkyC0.lZjTCZ9nbMGni', 1, 0, '2026-06-10', '2026-06-07 10:08:52', '2026-06-06 17:10:13', 'reseller1', 'Carol', 'Brown', NULL, 'carol@example.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '[Grace] grace', NULL, NULL, NULL, 0, 200.00, 'bronze', NULL, NULL, NULL, 'English', 0, 0, 0, 0, 0, NULL, 'basic', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-06-06 11:25:13', '2026-06-07 10:08:52'),
('jane', '$2y$10$u6ocp5Dgp0cIiSnUtCIv/enVDRQ1vjGohPEraE8Ul8IaWtl2CGWIC', 1, 0, '2026-06-09', '2026-06-06 13:00:05', '2026-06-06 17:08:33', 'admin', 'Jane', 'Smith', 'Tech Inc', 'jane@example.com', '9876543210', NULL, '456 Oak Ave', 'Los Angeles', NULL, 'USA', 'CA', NULL, '[Grace] grace', NULL, NULL, NULL, 0, 250.00, 'silver', NULL, NULL, NULL, 'English', 0, 0, 0, 0, 0, NULL, 'standard', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-06-06 11:23:34', '2026-06-06 13:00:05'),
('john', '$2y$10$8WWBGhoTzLYNI9meusJm3e6LTT.iZ0dA6TuL1X0XS870lXvhV6zsa', 1, 0, '2026-07-09', NULL, '2026-06-06 17:08:33', 'admin', 'John', 'Doe', 'Acme Corp', 'john@example.com', '1234567890', '1234567890', '123 Main St', 'New York', NULL, 'USA', 'NY', NULL, NULL, NULL, NULL, NULL, 0, 83.05, 'gold', NULL, NULL, NULL, 'English', 0, 1, 0, 0, 0, NULL, 'premium', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-06-06 11:23:34', '2026-06-08 20:52:20'),
('lal82', '1235', 1, 0, '2026-11-03', NULL, NULL, 'account', 'Support', NULL, NULL, 'rajendra.oli2017@gmail.com', NULL, '9858780365', NULL, NULL, NULL, NULL, NULL, NULL, '[Grace] ggg', NULL, NULL, NULL, 0, 0.00, 'bronze', NULL, NULL, NULL, 'English', 0, 0, 0, 0, 0, NULL, 'basic', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-06-06 13:16:26', '2026-06-06 14:39:37'),
('manoj321235', '1235', 0, 0, NULL, NULL, '2026-06-06 19:05:32', 'admin', 'Sujit', 'Thapa', NULL, 'thsujit@gmail.com', NULL, '9813994513', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0.00, 'gold', NULL, NULL, NULL, 'English', 0, 0, 0, 0, 0, NULL, 'basic', 'business', NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-06-06 13:20:32', '2026-06-08 19:38:43'),
('test', '$2y$10$3knBQDAPpL2GQnaq.UInju8AG/ZR4gV.NA9NipGnwE0QIiIZP5yq6', 1, 0, '2026-06-12', '2026-06-08 19:29:12', '2026-06-06 17:08:34', 'admin', 'Test', 'User', 'Test Co', 'test@example.com', '5551234567', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '[Grace] grace', NULL, NULL, NULL, 0, 50.00, 'bronze', NULL, NULL, NULL, 'English', 0, 0, 0, 0, 0, NULL, 'basic', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, '2026-06-06 11:23:34', '2026-06-08 19:29:12');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `bank_settings`
--
ALTER TABLE `bank_settings`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `cts_connections`
--
ALTER TABLE `cts_connections`
  ADD PRIMARY KEY (`id`),
  ADD KEY `cts_connections_username_index` (`username`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indexes for table `manager_transactions`
--
ALTER TABLE `manager_transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `manager_transactions_managername_index` (`managername`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `nas`
--
ALTER TABLE `nas`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `notification_logs`
--
ALTER TABLE `notification_logs`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `password_resets`
--
ALTER TABLE `password_resets`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`);

--
-- Indexes for table `radacct`
--
ALTER TABLE `radacct`
  ADD PRIMARY KEY (`radacctid`),
  ADD UNIQUE KEY `radacct_acctuniqueid_unique` (`acctuniqueid`),
  ADD KEY `radacct_username_index` (`username`),
  ADD KEY `radacct_nasipaddress_index` (`nasipaddress`),
  ADD KEY `radacct_acctstarttime_index` (`acctstarttime`),
  ADD KEY `radacct_acctstoptime_index` (`acctstoptime`),
  ADD KEY `radacct_callingstationid_index` (`callingstationid`),
  ADD KEY `radacct_framedipaddress_index` (`framedipaddress`);

--
-- Indexes for table `radcheck`
--
ALTER TABLE `radcheck`
  ADD PRIMARY KEY (`id`),
  ADD KEY `radcheck_username_index` (`username`);

--
-- Indexes for table `radreply`
--
ALTER TABLE `radreply`
  ADD PRIMARY KEY (`id`),
  ADD KEY `radreply_username_index` (`username`);

--
-- Indexes for table `radusergroup`
--
ALTER TABLE `radusergroup`
  ADD PRIMARY KEY (`id`),
  ADD KEY `radusergroup_username_index` (`username`);

--
-- Indexes for table `rm_ap`
--
ALTER TABLE `rm_ap`
  ADD PRIMARY KEY (`apname`);

--
-- Indexes for table `rm_card_series`
--
ALTER TABLE `rm_card_series`
  ADD PRIMARY KEY (`series`);

--
-- Indexes for table `rm_classic_cards`
--
ALTER TABLE `rm_classic_cards`
  ADD PRIMARY KEY (`pin`);

--
-- Indexes for table `rm_cmts`
--
ALTER TABLE `rm_cmts`
  ADD PRIMARY KEY (`cmtsname`);

--
-- Indexes for table `rm_dynamic_rates`
--
ALTER TABLE `rm_dynamic_rates`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `rm_ias_templates`
--
ALTER TABLE `rm_ias_templates`
  ADD PRIMARY KEY (`iasname`);

--
-- Indexes for table `rm_invoices`
--
ALTER TABLE `rm_invoices`
  ADD PRIMARY KEY (`id`),
  ADD KEY `rm_invoices_username_index` (`username`),
  ADD KEY `rm_invoices_managername_index` (`managername`);

--
-- Indexes for table `rm_ippools`
--
ALTER TABLE `rm_ippools`
  ADD PRIMARY KEY (`poolname`);

--
-- Indexes for table `rm_managers`
--
ALTER TABLE `rm_managers`
  ADD PRIMARY KEY (`managername`);

--
-- Indexes for table `rm_nas`
--
ALTER TABLE `rm_nas`
  ADD PRIMARY KEY (`nasname`);

--
-- Indexes for table `rm_olts`
--
ALTER TABLE `rm_olts`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `rm_postauth`
--
ALTER TABLE `rm_postauth`
  ADD PRIMARY KEY (`id`),
  ADD KEY `rm_postauth_username_index` (`username`);

--
-- Indexes for table `rm_refill_cards`
--
ALTER TABLE `rm_refill_cards`
  ADD PRIMARY KEY (`pin`),
  ADD KEY `rm_refill_cards_series_index` (`series`);

--
-- Indexes for table `rm_scheduled_services`
--
ALTER TABLE `rm_scheduled_services`
  ADD PRIMARY KEY (`id`),
  ADD KEY `rm_scheduled_services_username_index` (`username`);

--
-- Indexes for table `rm_services`
--
ALTER TABLE `rm_services`
  ADD PRIMARY KEY (`srvname`);

--
-- Indexes for table `rm_services_history`
--
ALTER TABLE `rm_services_history`
  ADD PRIMARY KEY (`id`),
  ADD KEY `rm_services_history_username_index` (`username`);

--
-- Indexes for table `rm_settings`
--
ALTER TABLE `rm_settings`
  ADD PRIMARY KEY (`setting`);

--
-- Indexes for table `rm_special_accounting`
--
ALTER TABLE `rm_special_accounting`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `rm_syslog`
--
ALTER TABLE `rm_syslog`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `rm_usergroups`
--
ALTER TABLE `rm_usergroups`
  ADD PRIMARY KEY (`groupname`);

--
-- Indexes for table `rm_users`
--
ALTER TABLE `rm_users`
  ADD PRIMARY KEY (`username`),
  ADD KEY `rm_users_owner_index` (`owner`),
  ADD KEY `rm_users_service_index` (`service`),
  ADD KEY `rm_users_groupname_index` (`groupname`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bank_settings`
--
ALTER TABLE `bank_settings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `cts_connections`
--
ALTER TABLE `cts_connections`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `manager_transactions`
--
ALTER TABLE `manager_transactions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=43;

--
-- AUTO_INCREMENT for table `nas`
--
ALTER TABLE `nas`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `notification_logs`
--
ALTER TABLE `notification_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `radacct`
--
ALTER TABLE `radacct`
  MODIFY `radacctid` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `radcheck`
--
ALTER TABLE `radcheck`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `radreply`
--
ALTER TABLE `radreply`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=101;

--
-- AUTO_INCREMENT for table `radusergroup`
--
ALTER TABLE `radusergroup`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=64;

--
-- AUTO_INCREMENT for table `rm_dynamic_rates`
--
ALTER TABLE `rm_dynamic_rates`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `rm_invoices`
--
ALTER TABLE `rm_invoices`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `rm_olts`
--
ALTER TABLE `rm_olts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `rm_postauth`
--
ALTER TABLE `rm_postauth`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `rm_scheduled_services`
--
ALTER TABLE `rm_scheduled_services`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `rm_services_history`
--
ALTER TABLE `rm_services_history`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `rm_special_accounting`
--
ALTER TABLE `rm_special_accounting`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `rm_syslog`
--
ALTER TABLE `rm_syslog`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
