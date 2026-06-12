-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jun 12, 2026 at 12:27 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.31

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
CREATE DEFINER=`radius`@`%` PROCEDURE `radius_check_common_passwords` ()   BEGIN
    SELECT rc.username, rc.value,
           CASE rc.value
               WHEN '25d55ad283aa400af464c76d713c07ad' THEN '12345678'
               WHEN '827ccb0eea8a706c4c34a16891f84e7b' THEN '12345'
               WHEN 'e10adc3949ba59abbe56e057f20f883e' THEN '123456'
               WHEN '9996535e07258a7bbfd8b132435c5962' THEN 'UNKNOWN-COMMON'
               ELSE 'unknown'
           END AS likely_plaintext
    FROM radcheck rc
    WHERE rc.attribute = 'MD5-Password'
      AND rc.value IN (
          '25d55ad283aa400af464c76d713c07ad',
          '827ccb0eea8a706c4c34a16891f84e7b',
          'e10adc3949ba59abbe56e057f20f883e',
          '9996535e07258a7bbfd8b132435c5962'
      )
    ORDER BY rc.value;
END$$

CREATE DEFINER=`radius`@`%` PROCEDURE `radius_cleanup_orphans` ()   BEGIN
    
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

CREATE DEFINER=`radius`@`%` PROCEDURE `radius_cleanup_radacct` (IN `archive_before` DATE)   BEGIN
    
    
    CREATE TABLE IF NOT EXISTS `radacct_archive` LIKE `radacct`;

    INSERT INTO `radacct_archive`
    SELECT * FROM `radacct`
    WHERE `acctstoptime` IS NOT NULL
      AND `acctstoptime` < archive_before;

    DELETE FROM `radacct`
    WHERE `acctstoptime` IS NOT NULL
      AND `acctstoptime` < archive_before;
END$$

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

CREATE DEFINER=`radius`@`%` PROCEDURE `radius_report_weak_passwords` ()   BEGIN
    SELECT rc.value AS password_hash, COUNT(*) AS user_count,
           GROUP_CONCAT(rc.username ORDER BY rc.username) AS usernames
    FROM radcheck rc
    WHERE rc.attribute = 'MD5-Password'
    GROUP BY rc.value
    HAVING COUNT(*) > 1
    ORDER BY user_count DESC;
END$$

CREATE DEFINER=`radius`@`%` PROCEDURE `radius_upgrade_passwords` ()   BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_username VARCHAR(64);
    DECLARE v_value VARCHAR(255);
    DECLARE cur CURSOR FOR
        SELECT username, value FROM radcheck
        WHERE attribute = 'Cleartext-Password'
          AND LENGTH(value) = 32
          AND value REGEXP '^[0-9a-f]{32}$';
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_username, v_value;
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        INSERT INTO radcheck (username, attribute, op, value)
        VALUES (v_username, 'SHA2-Password', ':=', UPPER(SHA2(v_value, 256)))
        ON DUPLICATE KEY UPDATE value = VALUES(value);

        
        DELETE FROM radcheck
        WHERE username = v_username AND attribute = 'Cleartext-Password';
    END LOOP;
    CLOSE cur;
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

--
-- Dumping data for table `nas`
--

INSERT INTO `nas` (`id`, `nasname`, `shortname`, `type`, `ports`, `secret`, `server`, `community`, `description`) VALUES
(1, '10.2.0.7', '10.2.0.7', 'Mikrotik', NULL, '152207', NULL, 'NULL', 'Marma Area'),
(2, '103.134.216.90', '103.134.216.90', 'Mikrotik', NULL, '152207', NULL, 'NULL', 'JOG'),
(3, '192.168.100.100', '192.168.100.100', 'Mikrotik', NULL, '12345', NULL, 'NULL', 'JOG'),
(4, '192.168.1.100', 'Test', 'Mikrotik', NULL, '12345', NULL, NULL, 'Test');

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
(38, 'afilal_jal', 'Auth-Type', ':=', 'Accept'),
(40, 'alital_police', 'Auth-Type', ':=', 'Accept'),
(42, 'ali_bimala', 'Auth-Type', ':=', 'Accept'),
(44, 'ali_dandhami', 'Auth-Type', ':=', 'Accept'),
(46, 'ali_dannepali', 'Auth-Type', ':=', 'Accept'),
(48, 'ali_devmahara', 'Auth-Type', ':=', 'Accept'),
(50, 'ali_dhamiramesh', 'Auth-Type', ':=', 'Accept'),
(52, 'ali_durgass', 'Auth-Type', ':=', 'Accept'),
(54, 'ali_gobinda', 'Auth-Type', ':=', 'Accept'),
(56, 'ali_harijoshi', 'Auth-Type', ':=', 'Accept'),
(58, 'ali_janjyoti', 'Auth-Type', ':=', 'Accept'),
(60, 'ali_lalebudha', 'Auth-Type', ':=', 'Accept'),
(62, 'ali_manmahara', 'Auth-Type', ':=', 'Accept'),
(64, 'ali_mindhami', 'Auth-Type', ':=', 'Accept'),
(66, 'ali_narendra', 'Auth-Type', ':=', 'Accept'),
(68, 'ali_padambohara', 'Auth-Type', ':=', 'Accept'),
(70, 'ali_prajapati', 'Auth-Type', ':=', 'Accept'),
(72, 'ali_prakashdhami', 'Auth-Type', ':=', 'Accept'),
(74, 'ali_rajendramadai', 'Auth-Type', ':=', 'Accept'),
(76, 'ali_ratan', 'Auth-Type', ':=', 'Accept'),
(78, 'ali_roshan', 'Auth-Type', ':=', 'Accept'),
(80, 'ali_sharada', 'Auth-Type', ':=', 'Accept'),
(82, 'ali_tekkunwar', 'Auth-Type', ':=', 'Accept'),
(84, 'ali_tekpandey', 'Auth-Type', ':=', 'Accept'),
(86, 'amar37', 'Auth-Type', ':=', 'Accept'),
(88, 'ambika60', 'Auth-Type', ':=', 'Accept'),
(90, 'ammarbk_tudela', 'Auth-Type', ':=', 'Accept'),
(92, 'aroshi300', 'Auth-Type', ':=', 'Accept'),
(94, 'bhagatpur1', 'Auth-Type', ':=', 'Accept'),
(96, 'bhan39', 'Auth-Type', ':=', 'Accept'),
(98, 'bhanbohara_salun', 'Auth-Type', ':=', 'Accept'),
(100, 'bhim10', 'Auth-Type', ':=', 'Accept'),
(102, 'bhim46', 'Auth-Type', ':=', 'Accept'),
(104, 'binod77', 'Auth-Type', ':=', 'Accept'),
(106, 'binodbohara_gaibd', 'Auth-Type', ':=', 'Accept'),
(108, 'birendra04', 'Auth-Type', ':=', 'Accept'),
(110, 'birendra56', 'Auth-Type', ':=', 'Accept'),
(112, 'birendra92', 'Auth-Type', ':=', 'Accept'),
(114, 'birendra996', 'Auth-Type', ':=', 'Accept'),
(116, 'bisnakhadka_gaibd', 'Auth-Type', ':=', 'Accept'),
(118, 'boharaambika_gaibd', 'Auth-Type', ':=', 'Accept'),
(120, 'boharakaran_salun', 'Auth-Type', ':=', 'Accept'),
(122, 'chetanpujara_ward10', 'Auth-Type', ':=', 'Accept'),
(124, 'chintan78', 'Auth-Type', ':=', 'Accept'),
(126, 'dambar31', 'Auth-Type', ':=', 'Accept'),
(128, 'deepak04', 'Auth-Type', ':=', 'Accept'),
(130, 'devaki_joj', 'Auth-Type', ':=', 'Accept'),
(132, 'dhauli71', 'Auth-Type', ':=', 'Accept'),
(134, 'dilbohara_vtsl', 'Auth-Type', ':=', 'Accept'),
(136, 'diwakar39', 'Auth-Type', ':=', 'Accept'),
(138, 'dola_birhamjali', 'Auth-Type', ':=', 'Accept'),
(140, 'dola_chandrahamjali', 'Auth-Type', ':=', 'Accept'),
(142, 'dola_chandrathapa', 'Auth-Type', ':=', 'Accept'),
(144, 'dola_dharmendra', 'Auth-Type', ':=', 'Accept'),
(146, 'dola_priyamagar', 'Auth-Type', ':=', 'Accept'),
(148, 'dola_tilakmagar', 'Auth-Type', ':=', 'Accept'),
(150, 'durabist_tudela', 'Auth-Type', ':=', 'Accept'),
(152, 'gaibd_asmitakhadka', 'Auth-Type', ':=', 'Accept'),
(154, 'gaibd_dammarbhat', 'Auth-Type', ':=', 'Accept'),
(156, 'gaibd_deepakdhami', 'Auth-Type', ':=', 'Accept'),
(158, 'gaibd_dipendradhami', 'Auth-Type', ':=', 'Accept'),
(160, 'gaibd_dipendrakami', 'Auth-Type', ':=', 'Accept'),
(162, 'gaibd_ganeshthagunna', 'Auth-Type', ':=', 'Accept'),
(164, 'gaibd_gopalbohara', 'Auth-Type', ':=', 'Accept'),
(166, 'gaibd_haribhan', 'Auth-Type', ':=', 'Accept'),
(168, 'gaibd_harkbam', 'Auth-Type', ':=', 'Accept'),
(170, 'gaibd_janjyotimabi', 'Auth-Type', ':=', 'Accept'),
(172, 'gaibd_khadakbohara', 'Auth-Type', ':=', 'Accept'),
(174, 'gaibd_khemrajdangi', 'Auth-Type', ':=', 'Accept'),
(176, 'gaibd_manmatibohara', 'Auth-Type', ':=', 'Accept'),
(178, 'gaibd_minkhadka', 'Auth-Type', ':=', 'Accept'),
(180, 'gaibd_narbahadur', 'Auth-Type', ':=', 'Accept'),
(182, 'gaibd_narbohara', 'Auth-Type', ':=', 'Accept'),
(184, 'gaibd_nareshbohara', 'Auth-Type', ':=', 'Accept'),
(186, 'gaibd_prembohara', 'Auth-Type', ':=', 'Accept'),
(188, 'gaibd_sharadadevi', 'Auth-Type', ':=', 'Accept'),
(190, 'gaibd_sushilabist', 'Auth-Type', ':=', 'Accept'),
(192, 'gaibd_thagunnaminesh', 'Auth-Type', ':=', 'Accept'),
(194, 'gaibd_tulkhadka', 'Auth-Type', ':=', 'Accept'),
(196, 'gaibd_ward9', 'Auth-Type', ':=', 'Accept'),
(198, 'gaira_bhakta_tpmg', 'Auth-Type', ':=', 'Accept'),
(200, 'gaira_bhanu_bhakta', 'Auth-Type', ':=', 'Accept'),
(202, 'gaira_bhoj_malla', 'Auth-Type', ':=', 'Accept'),
(204, 'gaira_ganesh_basnet', 'Auth-Type', ':=', 'Accept'),
(206, 'gaira_gyanu_oli', 'Auth-Type', ':=', 'Accept'),
(208, 'gaira_hament_patali', 'Auth-Type', ':=', 'Accept'),
(210, 'gaira_indrabdr_oli', 'Auth-Type', ':=', 'Accept'),
(212, 'gaira_indra_davi', 'Auth-Type', ':=', 'Accept'),
(214, 'gaira_khagendra_malla', 'Auth-Type', ':=', 'Accept'),
(216, 'gaira_manbdr_thapa', 'Auth-Type', ':=', 'Accept'),
(218, 'gaira_police_post', 'Auth-Type', ':=', 'Accept'),
(220, 'gaira_rohit_bharati', 'Auth-Type', ':=', 'Accept'),
(222, 'gaira_sagar_thapa', 'Auth-Type', ':=', 'Accept'),
(224, 'gaira_sarda_malla', 'Auth-Type', ':=', 'Accept'),
(226, 'gaira_shukbdr_oli', 'Auth-Type', ':=', 'Accept'),
(228, 'gaira_tara_ayer', 'Auth-Type', ':=', 'Accept'),
(230, 'gai_awasthirajendra', 'Auth-Type', ':=', 'Accept'),
(232, 'gai_santoshbohara', 'Auth-Type', ':=', 'Accept'),
(234, 'ganesh520', 'Auth-Type', ':=', 'Accept'),
(236, 'ganesh945', 'Auth-Type', ':=', 'Accept'),
(238, 'ganeshbhatt_joj', 'Auth-Type', ':=', 'Accept'),
(240, 'ganga17', 'Auth-Type', ':=', 'Accept'),
(242, 'gauradevi62', 'Auth-Type', ':=', 'Accept'),
(244, 'gopal24', 'Auth-Type', ':=', 'Accept'),
(246, 'gopal79', 'Auth-Type', ':=', 'Accept'),
(248, 'gorakha664', 'Auth-Type', ':=', 'Accept'),
(250, 'hari14', 'Auth-Type', ':=', 'Accept'),
(252, 'hari77', 'Auth-Type', ':=', 'Accept'),
(254, 'haribohara_salun', 'Auth-Type', ':=', 'Accept'),
(256, 'haridatta688', 'Auth-Type', ':=', 'Accept'),
(258, 'harish10', 'Auth-Type', ':=', 'Accept'),
(260, 'harish28', 'Auth-Type', ':=', 'Accept'),
(262, 'hark39', 'Auth-Type', ':=', 'Accept'),
(264, 'hark48', 'Auth-Type', ':=', 'Accept'),
(266, 'hark58', 'Auth-Type', ':=', 'Accept'),
(268, 'hark88', 'Auth-Type', ':=', 'Accept'),
(270, 'harsachand_joj', 'Auth-Type', ':=', 'Accept'),
(272, 'hikmat17', 'Auth-Type', ':=', 'Accept'),
(274, 'hmtd_ganeshkhadayat', 'Auth-Type', ':=', 'Accept'),
(276, 'hmtd_lokendra', 'Auth-Type', ':=', 'Accept'),
(278, 'jagatbohara_tudela', 'Auth-Type', ':=', 'Accept'),
(280, 'jagdish_salun', 'Auth-Type', ':=', 'Accept'),
(282, 'jalgad_balramdhami', 'Auth-Type', ':=', 'Accept'),
(284, 'jalgad_jashamadhami', 'Auth-Type', ':=', 'Accept'),
(286, 'jalgad_lokendrabohara', 'Auth-Type', ':=', 'Accept'),
(288, 'jalgad_ratibhanbohara', 'Auth-Type', ':=', 'Accept'),
(290, 'janak65', 'Auth-Type', ':=', 'Accept'),
(292, 'janak80', 'Auth-Type', ':=', 'Accept'),
(294, 'jayanand17', 'Auth-Type', ':=', 'Accept'),
(296, 'jog@bhattasuman', 'Auth-Type', ':=', 'Accept'),
(298, 'jog@bhawanatamata', 'Auth-Type', ':=', 'Accept'),
(300, 'jog@birendrabk', 'Auth-Type', ':=', 'Accept'),
(302, 'jog@birendrathapa', 'Auth-Type', ':=', 'Accept'),
(304, 'jog@indradhant', 'Auth-Type', ':=', 'Accept'),
(306, 'jog@narayankami', 'Auth-Type', ':=', 'Accept'),
(308, 'jog@padamdhami', 'Auth-Type', ':=', 'Accept'),
(310, 'jog@prithvibhatta', 'Auth-Type', ':=', 'Accept'),
(312, 'jog@sanjeeb', 'Auth-Type', ':=', 'Accept'),
(314, 'jog@saritajoshi', 'Auth-Type', ':=', 'Accept'),
(316, 'jog@shantidhami', 'Auth-Type', ':=', 'Accept'),
(318, 'jog_sharmabk', 'Auth-Type', ':=', 'Accept'),
(320, 'joj@tarakathayat', 'Auth-Type', ':=', 'Accept'),
(322, 'joj_ganeshchand', 'Auth-Type', ':=', 'Accept'),
(324, 'joj_jaymahara', 'Auth-Type', ':=', 'Accept'),
(326, 'joj_manojbk', 'Auth-Type', ':=', 'Accept'),
(328, 'jo_bashanti_darlami', 'Auth-Type', ':=', 'Accept'),
(330, 'jo_bhim_madai', 'Auth-Type', ':=', 'Accept'),
(332, 'jo_bhim_thapa', 'Auth-Type', ':=', 'Accept'),
(334, 'jo_bikram_thapa', 'Auth-Type', ':=', 'Accept'),
(336, 'jo_binod_madai', 'Auth-Type', ':=', 'Accept'),
(338, 'jo_dan_madal', 'Auth-Type', ':=', 'Accept'),
(340, 'jo_dhiraj', 'Auth-Type', ':=', 'Accept'),
(342, 'jo_dilip', 'Auth-Type', ':=', 'Accept'),
(344, 'jo_dinash_khadak', 'Auth-Type', ':=', 'Accept'),
(346, 'jo_dipak_kathayat', 'Auth-Type', ':=', 'Accept'),
(348, 'jo_dipak_raj', 'Auth-Type', ':=', 'Accept'),
(350, 'jo_hark_kathayat', 'Auth-Type', ':=', 'Accept'),
(352, 'jo_indra_shahu', 'Auth-Type', ':=', 'Accept'),
(354, 'jo_jamuna_bohara', 'Auth-Type', ':=', 'Accept'),
(356, 'jo_jorayal_olt', 'Auth-Type', ':=', 'Accept'),
(358, 'jo_lalit_magar', 'Auth-Type', ':=', 'Accept'),
(360, 'jo_lalit_rawal', 'Auth-Type', ':=', 'Accept'),
(362, 'jo_lal_kawar', 'Auth-Type', ':=', 'Accept'),
(364, 'jo_lekhraj', 'Auth-Type', ':=', 'Accept'),
(366, 'jo_marichman_kh', 'Auth-Type', ':=', 'Accept'),
(368, 'jo_maya_soud', 'Auth-Type', ':=', 'Accept'),
(370, 'jo_narendra_malla', 'Auth-Type', ':=', 'Accept'),
(372, 'jo_naumati_bk', 'Auth-Type', ':=', 'Accept'),
(374, 'jo_pawan_shahu', 'Auth-Type', ':=', 'Accept'),
(376, 'jo_police_post', 'Auth-Type', ':=', 'Accept'),
(378, 'jo_prakash_shahu', 'Auth-Type', ':=', 'Accept'),
(380, 'jo_prakash_tpmagar', 'Auth-Type', ':=', 'Accept'),
(382, 'jo_ramesh_malla', 'Auth-Type', ':=', 'Accept'),
(384, 'jo_rb_fancy', 'Auth-Type', ':=', 'Accept'),
(386, 'jo_sharada_chhedal', 'Auth-Type', ':=', 'Accept'),
(388, 'jo_sobhan_khadka', 'Auth-Type', ':=', 'Accept'),
(390, 'jo_surendra_kapadyal', 'Auth-Type', ':=', 'Accept'),
(392, 'jo_swasthya4', 'Auth-Type', ':=', 'Accept'),
(394, 'kalawati693', 'Auth-Type', ':=', 'Accept'),
(396, 'kamala72', 'Auth-Type', ':=', 'Accept'),
(398, 'karan204', 'Auth-Type', ':=', 'Accept'),
(400, 'karan337', 'Auth-Type', ':=', 'Accept'),
(402, 'karan97', 'Auth-Type', ':=', 'Accept'),
(404, 'katal_maheshpandey', 'Auth-Type', ':=', 'Accept'),
(406, 'kdkbahadur76', 'Auth-Type', ':=', 'Accept'),
(408, 'khadak713', 'Auth-Type', ':=', 'Accept'),
(410, 'khajurani_ganeshbist', 'Auth-Type', ':=', 'Accept'),
(412, 'khajurani_keshab', 'Auth-Type', ':=', 'Accept'),
(414, 'khajurani_lalibist', 'Auth-Type', ':=', 'Accept'),
(416, 'khajurani_ram', 'Auth-Type', ':=', 'Accept'),
(418, 'khajurani_sabinbudha', 'Auth-Type', ':=', 'Accept'),
(420, 'kumarharishb_gaibd', 'Auth-Type', ':=', 'Accept'),
(422, 'lal82', 'Auth-Type', ':=', 'Accept'),
(424, 'laxman56', 'Auth-Type', ':=', 'Accept'),
(426, 'laxman83', 'Auth-Type', ':=', 'Accept'),
(428, 'laxmibhat_joj', 'Auth-Type', ':=', 'Accept'),
(430, 'lila95', 'Auth-Type', ':=', 'Accept'),
(432, 'lokbist_joj', 'Auth-Type', ':=', 'Accept'),
(434, 'madhu630', 'Auth-Type', ':=', 'Accept'),
(436, 'mahadev09', 'Auth-Type', ':=', 'Accept'),
(438, 'manbahadur46', 'Auth-Type', ':=', 'Accept'),
(440, 'mangala656', 'Auth-Type', ':=', 'Accept'),
(442, 'manju803', 'Auth-Type', ':=', 'Accept'),
(444, 'manoj32', 'Auth-Type', ':=', 'Accept'),
(446, 'maya09', 'Auth-Type', ':=', 'Accept'),
(448, 'mina602', 'Auth-Type', ':=', 'Accept'),
(450, 'nandkishor10', 'Auth-Type', ':=', 'Accept'),
(452, 'narendra150', 'Auth-Type', ':=', 'Accept'),
(454, 'naresh76', 'Auth-Type', ':=', 'Accept'),
(456, 'nilkantha31', 'Auth-Type', ':=', 'Accept'),
(458, 'nirmala19', 'Auth-Type', ':=', 'Accept'),
(460, 'office@sudurlink.com.np', 'Auth-Type', ':=', 'Accept'),
(462, 'padam15', 'Auth-Type', ':=', 'Accept'),
(464, 'parmanand498', 'Auth-Type', ':=', 'Accept'),
(466, 'pa_ammarbist', 'Auth-Type', ':=', 'Accept'),
(468, 'pa_policeward9', 'Auth-Type', ':=', 'Accept'),
(470, 'pirilal412', 'Auth-Type', ':=', 'Accept'),
(472, 'police18', 'Auth-Type', ':=', 'Accept'),
(474, 'prajapati74', 'Auth-Type', ':=', 'Accept'),
(476, 'prakash12', 'Auth-Type', ':=', 'Accept'),
(478, 'prem43', 'Auth-Type', ':=', 'Accept'),
(480, 'prem77', 'Auth-Type', ':=', 'Accept'),
(482, 'prembhat_jal', 'Auth-Type', ':=', 'Accept'),
(484, 'pujabohara_salun', 'Auth-Type', ':=', 'Accept'),
(486, 'pusparaj598', 'Auth-Type', ':=', 'Accept'),
(488, 'radhika_sal', 'Auth-Type', ':=', 'Accept'),
(490, 'raj77', 'Auth-Type', ':=', 'Accept'),
(492, 'rajbista_tudela', 'Auth-Type', ':=', 'Accept'),
(494, 'ram09', 'Auth-Type', ':=', 'Accept'),
(496, 'ram416', 'Auth-Type', ':=', 'Accept'),
(498, 'ramchandra_jog', 'Auth-Type', ':=', 'Accept'),
(500, 'ramkunjeda_tudela', 'Auth-Type', ':=', 'Accept'),
(502, 'rohit028', 'Auth-Type', ':=', 'Accept'),
(504, 'sagar949', 'Auth-Type', ':=', 'Accept'),
(506, 'salghadi_basanti', 'Auth-Type', ':=', 'Accept'),
(508, 'salghadi_chandrabhusan', 'Auth-Type', ':=', 'Accept'),
(510, 'salghadi_manibist', 'Auth-Type', ':=', 'Accept'),
(512, 'salghadi_prakash', 'Auth-Type', ':=', 'Accept'),
(514, 'salghadi_sherkunwar', 'Auth-Type', ':=', 'Accept'),
(516, 'salghadi_yogesh', 'Auth-Type', ':=', 'Accept'),
(518, 'salun_dankathayet', 'Auth-Type', ':=', 'Accept'),
(520, 'salun_shrijanajoshi', 'Auth-Type', ':=', 'Accept'),
(522, 'santosh982', 'Auth-Type', ':=', 'Accept'),
(524, 'sarada34', 'Auth-Type', ':=', 'Accept'),
(526, 'sbss290', 'Auth-Type', ':=', 'Accept'),
(528, 'shankar977', 'Auth-Type', ':=', 'Accept'),
(530, 'shankar_joj', 'Auth-Type', ':=', 'Accept'),
(532, 'sher25', 'Auth-Type', ':=', 'Accept'),
(534, 'siddanathcoop_pa10', 'Auth-Type', ':=', 'Accept'),
(536, 'slvt_birendra', 'Auth-Type', ':=', 'Accept'),
(538, 'slvt_dharma', 'Auth-Type', ':=', 'Accept'),
(540, 'slvt_dineshdhami', 'Auth-Type', ':=', 'Accept'),
(542, 'slvt_kamalgurung', 'Auth-Type', ':=', 'Accept'),
(544, 'slvt_madhabbohara', 'Auth-Type', ':=', 'Accept'),
(546, 'sudurkhabar', 'Auth-Type', ':=', 'Accept'),
(548, 'sunil049', 'Auth-Type', ':=', 'Accept'),
(550, 'suniltikhangari_gaibd', 'Auth-Type', ':=', 'Accept'),
(552, 'tank96', 'Auth-Type', ':=', 'Accept'),
(554, 'tejkhatri_salun', 'Auth-Type', ':=', 'Accept'),
(556, 'tek317', 'Auth-Type', ':=', 'Accept'),
(558, 'tikaram21', 'Auth-Type', ':=', 'Accept'),
(560, 'tilak73', 'Auth-Type', ':=', 'Accept'),
(562, 'uttam_joj', 'Auth-Type', ':=', 'Accept'),
(564, 'ward10_parshuram', 'Auth-Type', ':=', 'Accept'),
(566, 'ward676', 'Auth-Type', ':=', 'Accept'),
(568, 'ward8_ali', 'Auth-Type', ':=', 'Accept'),
(570, 'yub47', 'Auth-Type', ':=', 'Accept'),
(571, 'gaibd_prembohara', 'Simultaneous-Use', ':=', '1'),
(572, 'office@sudurlink.com.np', 'Simultaneous-Use', ':=', '1'),
(573, 'ward8_ali', 'Simultaneous-Use', ':=', '1'),
(574, 'jalgad_lokendrabohara', 'Simultaneous-Use', ':=', '1'),
(575, 'afilal_jal', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(576, 'afilal_jal', 'Simultaneous-Use', ':=', '1'),
(577, 'ali_bimala', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(578, 'ali_bimala', 'Simultaneous-Use', ':=', '1'),
(579, 'ali_dandhami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(580, 'ali_dandhami', 'Simultaneous-Use', ':=', '1'),
(581, 'ali_dannepali', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(582, 'ali_dannepali', 'Simultaneous-Use', ':=', '1'),
(583, 'ali_devmahara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(584, 'ali_devmahara', 'Simultaneous-Use', ':=', '1'),
(585, 'ali_dhamiramesh', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(586, 'ali_dhamiramesh', 'Simultaneous-Use', ':=', '1'),
(587, 'ali_durgass', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(588, 'ali_durgass', 'Simultaneous-Use', ':=', '1'),
(589, 'ali_gobinda', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(590, 'ali_gobinda', 'Simultaneous-Use', ':=', '1'),
(591, 'ali_harijoshi', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(592, 'ali_harijoshi', 'Simultaneous-Use', ':=', '1'),
(593, 'ali_janjyoti', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(594, 'ali_janjyoti', 'Simultaneous-Use', ':=', '1'),
(595, 'ali_lalebudha', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(596, 'ali_lalebudha', 'Simultaneous-Use', ':=', '1'),
(597, 'ali_manmahara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(598, 'ali_manmahara', 'Simultaneous-Use', ':=', '1'),
(599, 'ali_mindhami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(600, 'ali_mindhami', 'Simultaneous-Use', ':=', '1'),
(601, 'ali_narendra', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(602, 'ali_narendra', 'Simultaneous-Use', ':=', '1'),
(603, 'ali_padambohara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(604, 'ali_padambohara', 'Simultaneous-Use', ':=', '1'),
(605, 'ali_prajapati', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(606, 'ali_prajapati', 'Simultaneous-Use', ':=', '1'),
(607, 'ali_prakashdhami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(608, 'ali_prakashdhami', 'Simultaneous-Use', ':=', '1'),
(609, 'ali_rajendramadai', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(610, 'ali_rajendramadai', 'Simultaneous-Use', ':=', '1'),
(611, 'ali_ratan', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(612, 'ali_ratan', 'Simultaneous-Use', ':=', '1'),
(613, 'ali_roshan', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(614, 'ali_roshan', 'Simultaneous-Use', ':=', '1'),
(615, 'ali_sharada', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(616, 'ali_sharada', 'Simultaneous-Use', ':=', '1'),
(617, 'ali_tekkunwar', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(618, 'ali_tekkunwar', 'Simultaneous-Use', ':=', '1'),
(619, 'ali_tekpandey', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(620, 'ali_tekpandey', 'Simultaneous-Use', ':=', '1'),
(621, 'alital_police', 'MD5-Password', ':=', '827ccb0eea8a706c4c34a16891f84e7b'),
(622, 'alital_police', 'Simultaneous-Use', ':=', '1'),
(623, 'amar37', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(624, 'amar37', 'Simultaneous-Use', ':=', '1'),
(625, 'ambika60', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(626, 'ambika60', 'Simultaneous-Use', ':=', '1'),
(627, 'ammarbk_tudela', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(628, 'ammarbk_tudela', 'Simultaneous-Use', ':=', '1'),
(629, 'aroshi300', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(630, 'aroshi300', 'Simultaneous-Use', ':=', '1'),
(631, 'bhagatpur1', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(632, 'bhagatpur1', 'Simultaneous-Use', ':=', '1'),
(633, 'bhan39', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(634, 'bhan39', 'Simultaneous-Use', ':=', '1'),
(635, 'bhanbohara_salun', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(636, 'bhanbohara_salun', 'Simultaneous-Use', ':=', '1'),
(637, 'bhim10', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(638, 'bhim10', 'Simultaneous-Use', ':=', '1'),
(639, 'bhim46', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(640, 'bhim46', 'Simultaneous-Use', ':=', '1'),
(641, 'binod77', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(642, 'binod77', 'Simultaneous-Use', ':=', '1'),
(643, 'binodbohara_gaibd', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(644, 'binodbohara_gaibd', 'Simultaneous-Use', ':=', '1'),
(645, 'birendra04', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(646, 'birendra04', 'Simultaneous-Use', ':=', '1'),
(647, 'birendra56', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(648, 'birendra56', 'Simultaneous-Use', ':=', '1'),
(649, 'birendra92', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(650, 'birendra92', 'Simultaneous-Use', ':=', '1'),
(651, 'birendra996', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(652, 'birendra996', 'Simultaneous-Use', ':=', '1'),
(653, 'bisnakhadka_gaibd', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(654, 'bisnakhadka_gaibd', 'Simultaneous-Use', ':=', '1'),
(655, 'boharaambika_gaibd', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(656, 'boharaambika_gaibd', 'Simultaneous-Use', ':=', '1'),
(657, 'boharakaran_salun', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(658, 'boharakaran_salun', 'Simultaneous-Use', ':=', '1'),
(659, 'chetanpujara_ward10', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(660, 'chetanpujara_ward10', 'Simultaneous-Use', ':=', '1'),
(661, 'chintan78', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(662, 'chintan78', 'Simultaneous-Use', ':=', '1'),
(663, 'dambar31', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(664, 'dambar31', 'Simultaneous-Use', ':=', '1'),
(665, 'deepak04', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(666, 'deepak04', 'Simultaneous-Use', ':=', '1'),
(667, 'devaki_joj', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(668, 'devaki_joj', 'Simultaneous-Use', ':=', '1'),
(669, 'dhauli71', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(670, 'dhauli71', 'Simultaneous-Use', ':=', '1'),
(671, 'dilbohara_vtsl', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(672, 'dilbohara_vtsl', 'Simultaneous-Use', ':=', '1'),
(673, 'diwakar39', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(674, 'diwakar39', 'Simultaneous-Use', ':=', '1'),
(675, 'dola_birhamjali', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(676, 'dola_birhamjali', 'Simultaneous-Use', ':=', '1'),
(677, 'dola_chandrahamjali', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(678, 'dola_chandrahamjali', 'Simultaneous-Use', ':=', '1'),
(679, 'dola_chandrathapa', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(680, 'dola_chandrathapa', 'Simultaneous-Use', ':=', '1'),
(681, 'dola_dharmendra', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(682, 'dola_dharmendra', 'Simultaneous-Use', ':=', '1'),
(683, 'dola_priyamagar', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(684, 'dola_priyamagar', 'Simultaneous-Use', ':=', '1'),
(685, 'dola_tilakmagar', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(686, 'dola_tilakmagar', 'Simultaneous-Use', ':=', '1'),
(687, 'durabist_tudela', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(688, 'durabist_tudela', 'Simultaneous-Use', ':=', '1'),
(689, 'gai_awasthirajendra', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(690, 'gai_awasthirajendra', 'Simultaneous-Use', ':=', '1'),
(691, 'gai_santoshbohara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(692, 'gai_santoshbohara', 'Simultaneous-Use', ':=', '1'),
(693, 'gaibd_asmitakhadka', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(694, 'gaibd_asmitakhadka', 'Simultaneous-Use', ':=', '1'),
(695, 'gaibd_dammarbhat', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(696, 'gaibd_dammarbhat', 'Simultaneous-Use', ':=', '1'),
(697, 'gaibd_deepakdhami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(698, 'gaibd_deepakdhami', 'Simultaneous-Use', ':=', '1'),
(699, 'gaibd_dipendradhami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(700, 'gaibd_dipendradhami', 'Simultaneous-Use', ':=', '1'),
(701, 'gaibd_dipendrakami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(702, 'gaibd_dipendrakami', 'Simultaneous-Use', ':=', '1'),
(703, 'gaibd_ganeshthagunna', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(704, 'gaibd_ganeshthagunna', 'Simultaneous-Use', ':=', '1'),
(705, 'gaibd_gopalbohara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(706, 'gaibd_gopalbohara', 'Simultaneous-Use', ':=', '1'),
(707, 'gaibd_haribhan', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(708, 'gaibd_haribhan', 'Simultaneous-Use', ':=', '1'),
(709, 'gaibd_harkbam', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(710, 'gaibd_harkbam', 'Simultaneous-Use', ':=', '1'),
(711, 'gaibd_janjyotimabi', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(712, 'gaibd_janjyotimabi', 'Simultaneous-Use', ':=', '1'),
(713, 'gaibd_khadakbohara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(714, 'gaibd_khadakbohara', 'Simultaneous-Use', ':=', '1'),
(715, 'gaibd_khemrajdangi', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(716, 'gaibd_khemrajdangi', 'Simultaneous-Use', ':=', '1'),
(717, 'gaibd_manmatibohara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(718, 'gaibd_manmatibohara', 'Simultaneous-Use', ':=', '1'),
(719, 'gaibd_minkhadka', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(720, 'gaibd_minkhadka', 'Simultaneous-Use', ':=', '1'),
(721, 'gaibd_narbahadur', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(722, 'gaibd_narbahadur', 'Simultaneous-Use', ':=', '1'),
(723, 'gaibd_narbohara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(724, 'gaibd_narbohara', 'Simultaneous-Use', ':=', '1'),
(725, 'gaibd_nareshbohara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(726, 'gaibd_nareshbohara', 'Simultaneous-Use', ':=', '1'),
(727, 'gaibd_prembohara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(728, 'gaibd_sharadadevi', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(729, 'gaibd_sharadadevi', 'Simultaneous-Use', ':=', '1'),
(730, 'gaibd_sushilabist', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(731, 'gaibd_sushilabist', 'Simultaneous-Use', ':=', '1'),
(732, 'gaibd_thagunnaminesh', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(733, 'gaibd_thagunnaminesh', 'Simultaneous-Use', ':=', '1'),
(734, 'gaibd_tulkhadka', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(735, 'gaibd_tulkhadka', 'Simultaneous-Use', ':=', '1'),
(736, 'gaibd_ward9', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(737, 'gaibd_ward9', 'Simultaneous-Use', ':=', '1'),
(738, 'gaira_bhakta_tpmg', 'MD5-Password', ':=', 'ec0e36073b810a23f1dd0dbe790db80b'),
(739, 'gaira_bhakta_tpmg', 'Simultaneous-Use', ':=', '1'),
(740, 'gaira_bhanu_bhakta', 'MD5-Password', ':=', '6ed727c61b007f1ceb3ea042a8f40cc4'),
(741, 'gaira_bhanu_bhakta', 'Simultaneous-Use', ':=', '1'),
(742, 'gaira_bhoj_malla', 'MD5-Password', ':=', 'caeff0f5755ef1caf1c3757b2cd03a1b'),
(743, 'gaira_bhoj_malla', 'Simultaneous-Use', ':=', '1'),
(744, 'gaira_ganesh_basnet', 'MD5-Password', ':=', '8c1809c3f7f35a40c9f6d2e9b930384b'),
(745, 'gaira_ganesh_basnet', 'Simultaneous-Use', ':=', '1'),
(746, 'gaira_gyanu_oli', 'MD5-Password', ':=', 'fac47bf902964429919a3427f9b6f385'),
(747, 'gaira_gyanu_oli', 'Simultaneous-Use', ':=', '1'),
(748, 'gaira_hament_patali', 'MD5-Password', ':=', '827ccb0eea8a706c4c34a16891f84e7b'),
(749, 'gaira_hament_patali', 'Simultaneous-Use', ':=', '1'),
(750, 'gaira_indra_davi', 'MD5-Password', ':=', '37c92633199a76230208291bcea2f164'),
(751, 'gaira_indra_davi', 'Simultaneous-Use', ':=', '1'),
(752, 'gaira_indrabdr_oli', 'MD5-Password', ':=', '90e00e8d29279226aa93c7c1c661555f'),
(753, 'gaira_indrabdr_oli', 'Simultaneous-Use', ':=', '1'),
(754, 'gaira_khagendra_malla', 'MD5-Password', ':=', '827ccb0eea8a706c4c34a16891f84e7b'),
(755, 'gaira_khagendra_malla', 'Simultaneous-Use', ':=', '1'),
(756, 'gaira_manbdr_thapa', 'MD5-Password', ':=', '4a4a58a6724e97bc746897daf2b3fb33'),
(757, 'gaira_manbdr_thapa', 'Simultaneous-Use', ':=', '1'),
(758, 'gaira_police_post', 'MD5-Password', ':=', 'ffbaaa198fe5265ef3b3460e63265a09'),
(759, 'gaira_police_post', 'Simultaneous-Use', ':=', '1'),
(760, 'gaira_rohit_bharati', 'MD5-Password', ':=', '2513c5554db976ac088940fbcb4cf981'),
(761, 'gaira_rohit_bharati', 'Simultaneous-Use', ':=', '1'),
(762, 'gaira_sagar_thapa', 'MD5-Password', ':=', 'a55f553a64be669f7a350d8603cc94ed'),
(763, 'gaira_sagar_thapa', 'Simultaneous-Use', ':=', '1'),
(764, 'gaira_sarda_malla', 'MD5-Password', ':=', '197a5d734ca58bedd19c529cefd49109'),
(765, 'gaira_sarda_malla', 'Simultaneous-Use', ':=', '1'),
(766, 'gaira_shukbdr_oli', 'MD5-Password', ':=', '6925a18509d37917b1b5bb03d20e1dd0'),
(767, 'gaira_shukbdr_oli', 'Simultaneous-Use', ':=', '1'),
(768, 'gaira_tara_ayer', 'MD5-Password', ':=', 'b74e106bd6c2e4b02c97c59f8e6d40a0'),
(769, 'gaira_tara_ayer', 'Simultaneous-Use', ':=', '1'),
(770, 'ganesh520', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(771, 'ganesh520', 'Simultaneous-Use', ':=', '1'),
(772, 'ganesh945', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(773, 'ganesh945', 'Simultaneous-Use', ':=', '1'),
(774, 'ganeshbhatt_joj', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(775, 'ganeshbhatt_joj', 'Simultaneous-Use', ':=', '1'),
(776, 'ganga17', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(777, 'ganga17', 'Simultaneous-Use', ':=', '1'),
(778, 'gauradevi62', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(779, 'gauradevi62', 'Simultaneous-Use', ':=', '1'),
(780, 'gopal24', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(781, 'gopal24', 'Simultaneous-Use', ':=', '1'),
(782, 'gopal79', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(783, 'gopal79', 'Simultaneous-Use', ':=', '1'),
(784, 'gorakha664', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(785, 'gorakha664', 'Simultaneous-Use', ':=', '1'),
(786, 'hari14', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(787, 'hari14', 'Simultaneous-Use', ':=', '1'),
(788, 'hari77', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(789, 'hari77', 'Simultaneous-Use', ':=', '1'),
(790, 'haribohara_salun', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(791, 'haribohara_salun', 'Simultaneous-Use', ':=', '1'),
(792, 'haridatta688', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(793, 'haridatta688', 'Simultaneous-Use', ':=', '1'),
(794, 'harish10', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(795, 'harish10', 'Simultaneous-Use', ':=', '1'),
(796, 'harish28', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(797, 'harish28', 'Simultaneous-Use', ':=', '1'),
(798, 'hark39', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(799, 'hark39', 'Simultaneous-Use', ':=', '1'),
(800, 'hark48', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(801, 'hark48', 'Simultaneous-Use', ':=', '1'),
(802, 'hark58', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(803, 'hark58', 'Simultaneous-Use', ':=', '1'),
(804, 'hark88', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(805, 'hark88', 'Simultaneous-Use', ':=', '1'),
(806, 'harsachand_joj', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(807, 'harsachand_joj', 'Simultaneous-Use', ':=', '1'),
(808, 'hikmat17', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(809, 'hikmat17', 'Simultaneous-Use', ':=', '1'),
(810, 'hmtd_ganeshkhadayat', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(811, 'hmtd_ganeshkhadayat', 'Simultaneous-Use', ':=', '1'),
(812, 'hmtd_lokendra', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(813, 'hmtd_lokendra', 'Simultaneous-Use', ':=', '1'),
(814, 'jagatbohara_tudela', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(815, 'jagatbohara_tudela', 'Simultaneous-Use', ':=', '1'),
(816, 'jagdish_salun', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(817, 'jagdish_salun', 'Simultaneous-Use', ':=', '1'),
(818, 'jalgad_balramdhami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(819, 'jalgad_balramdhami', 'Simultaneous-Use', ':=', '1'),
(820, 'jalgad_jashamadhami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(821, 'jalgad_jashamadhami', 'Simultaneous-Use', ':=', '1'),
(822, 'jalgad_lokendrabohara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(823, 'jalgad_ratibhanbohara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(824, 'jalgad_ratibhanbohara', 'Simultaneous-Use', ':=', '1'),
(825, 'janak65', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(826, 'janak65', 'Simultaneous-Use', ':=', '1'),
(827, 'janak80', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(828, 'janak80', 'Simultaneous-Use', ':=', '1'),
(829, 'jayanand17', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(830, 'jayanand17', 'Simultaneous-Use', ':=', '1'),
(831, 'jo_bashanti_darlami', 'MD5-Password', ':=', '74e607bf3e4d269cdd69de36f71b294f'),
(832, 'jo_bashanti_darlami', 'Simultaneous-Use', ':=', '1'),
(833, 'jo_bhim_madai', 'MD5-Password', ':=', 'c57088fa53a48c59e093f4148ef44af4'),
(834, 'jo_bhim_madai', 'Simultaneous-Use', ':=', '1'),
(835, 'jo_bhim_thapa', 'MD5-Password', ':=', '14b5f1953d07d4e6ee036f216e7e02cf'),
(836, 'jo_bhim_thapa', 'Simultaneous-Use', ':=', '1'),
(837, 'jo_bikram_thapa', 'MD5-Password', ':=', '0f7ac9025e1731371dc4eb14f4cd8b1d'),
(838, 'jo_bikram_thapa', 'Simultaneous-Use', ':=', '1'),
(839, 'jo_binod_madai', 'MD5-Password', ':=', 'e66b2cbd04f9955239352162b6932ff6'),
(840, 'jo_binod_madai', 'Simultaneous-Use', ':=', '1'),
(841, 'jo_dan_madal', 'MD5-Password', ':=', '0127f7c141e8e7f1a263559fe117834e'),
(842, 'jo_dan_madal', 'Simultaneous-Use', ':=', '1'),
(843, 'jo_dhiraj', 'MD5-Password', ':=', 'ccf4fbede398e55c0865878b489039bd'),
(844, 'jo_dhiraj', 'Simultaneous-Use', ':=', '1'),
(845, 'jo_dilip', 'MD5-Password', ':=', '4496e7df950fd787d25f2e36e897314d'),
(846, 'jo_dilip', 'Simultaneous-Use', ':=', '1'),
(847, 'jo_dinash_khadak', 'MD5-Password', ':=', 'e767640be01f948d48efeadd662bb7aa'),
(848, 'jo_dinash_khadak', 'Simultaneous-Use', ':=', '1'),
(849, 'jo_dipak_kathayat', 'MD5-Password', ':=', '5b4162d4392bcee005b2fce32a7100ca'),
(850, 'jo_dipak_kathayat', 'Simultaneous-Use', ':=', '1'),
(851, 'jo_dipak_raj', 'MD5-Password', ':=', '1b41aeb6be60b6f41bd0808d5654da33'),
(852, 'jo_dipak_raj', 'Simultaneous-Use', ':=', '1'),
(853, 'jo_hark_kathayat', 'MD5-Password', ':=', '5bc984d77caa846985106f3e32113573'),
(854, 'jo_hark_kathayat', 'Simultaneous-Use', ':=', '1'),
(855, 'jo_indra_shahu', 'MD5-Password', ':=', '437cd1105cb9f841fc205a921788714d'),
(856, 'jo_indra_shahu', 'Simultaneous-Use', ':=', '1'),
(857, 'jo_jamuna_bohara', 'MD5-Password', ':=', 'be2aab344871598db75faac0fb73c5c9'),
(858, 'jo_jamuna_bohara', 'Simultaneous-Use', ':=', '1'),
(859, 'jo_jorayal_olt', 'MD5-Password', ':=', '69a80b4b869dfa06dafed8e8348b1d50'),
(860, 'jo_jorayal_olt', 'Simultaneous-Use', ':=', '1'),
(861, 'jo_lal_kawar', 'MD5-Password', ':=', '827ccb0eea8a706c4c34a16891f84e7b'),
(862, 'jo_lal_kawar', 'Simultaneous-Use', ':=', '1'),
(863, 'jo_lalit_magar', 'MD5-Password', ':=', '624d784fe7511f53bd0b03d4d098eef7'),
(864, 'jo_lalit_magar', 'Simultaneous-Use', ':=', '1'),
(865, 'jo_lalit_rawal', 'MD5-Password', ':=', '212429eff02350045bbe7dfa4f2fd110'),
(866, 'jo_lalit_rawal', 'Simultaneous-Use', ':=', '1'),
(867, 'jo_lekhraj', 'MD5-Password', ':=', '28a51f2253ae474ed3c965f5a9982416'),
(868, 'jo_lekhraj', 'Simultaneous-Use', ':=', '1'),
(869, 'jo_marichman_kh', 'MD5-Password', ':=', 'f564f2823c5b31a9e828be0ac3646b61'),
(870, 'jo_marichman_kh', 'Simultaneous-Use', ':=', '1'),
(871, 'jo_maya_soud', 'MD5-Password', ':=', '0d5fb16194a6196cdc8c19e703558334'),
(872, 'jo_maya_soud', 'Simultaneous-Use', ':=', '1'),
(873, 'jo_narendra_malla', 'MD5-Password', ':=', 'ac2eb867eac90c16725200e371a30cf8'),
(874, 'jo_narendra_malla', 'Simultaneous-Use', ':=', '1'),
(875, 'jo_naumati_bk', 'MD5-Password', ':=', '5bf2c345e28a27f97b464fee3176a343'),
(876, 'jo_naumati_bk', 'Simultaneous-Use', ':=', '1'),
(877, 'jo_pawan_shahu', 'MD5-Password', ':=', 'd889727a87d3b7407f55aae9038c8e47'),
(878, 'jo_pawan_shahu', 'Simultaneous-Use', ':=', '1'),
(879, 'jo_police_post', 'MD5-Password', ':=', '44b26a4fa38c7fad460c83d65e8e5791'),
(880, 'jo_police_post', 'Simultaneous-Use', ':=', '1'),
(881, 'jo_prakash_shahu', 'MD5-Password', ':=', '9cd93db7b37f96df69836140aff53228'),
(882, 'jo_prakash_shahu', 'Simultaneous-Use', ':=', '1'),
(883, 'jo_prakash_tpmagar', 'MD5-Password', ':=', 'cdf726d68712c3c0cfb1b61b7b0db2d7'),
(884, 'jo_prakash_tpmagar', 'Simultaneous-Use', ':=', '1'),
(885, 'jo_ramesh_malla', 'MD5-Password', ':=', '8f1c95d31a0019e019d114a835b3c8a3'),
(886, 'jo_ramesh_malla', 'Simultaneous-Use', ':=', '1'),
(887, 'jo_rb_fancy', 'MD5-Password', ':=', '9a38ae771488a4d841d55e14ac0fc6e2'),
(888, 'jo_rb_fancy', 'Simultaneous-Use', ':=', '1'),
(889, 'jo_sharada_chhedal', 'MD5-Password', ':=', 'c9de0383f50104a119aacf0c5761f3bb'),
(890, 'jo_sharada_chhedal', 'Simultaneous-Use', ':=', '1'),
(891, 'jo_sobhan_khadka', 'MD5-Password', ':=', '4ab1c20fd9b435f0b117dbd08f0bad8b'),
(892, 'jo_sobhan_khadka', 'Simultaneous-Use', ':=', '1'),
(893, 'jo_surendra_kapadyal', 'MD5-Password', ':=', '2aa1357598dda38e09437054e6b2fc37'),
(894, 'jo_surendra_kapadyal', 'Simultaneous-Use', ':=', '1'),
(895, 'jo_swasthya4', 'MD5-Password', ':=', 'b66085352851afc1b8bfbb6d20523422'),
(896, 'jo_swasthya4', 'Simultaneous-Use', ':=', '1'),
(897, 'jog_sharmabk', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(898, 'jog_sharmabk', 'Simultaneous-Use', ':=', '1'),
(899, 'jog@bhattasuman', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(900, 'jog@bhattasuman', 'Simultaneous-Use', ':=', '1'),
(901, 'jog@bhawanatamata', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(902, 'jog@bhawanatamata', 'Simultaneous-Use', ':=', '1'),
(903, 'jog@birendrabk', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(904, 'jog@birendrabk', 'Simultaneous-Use', ':=', '1'),
(905, 'jog@birendrathapa', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(906, 'jog@birendrathapa', 'Simultaneous-Use', ':=', '1'),
(907, 'jog@indradhant', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(908, 'jog@indradhant', 'Simultaneous-Use', ':=', '1'),
(909, 'jog@narayankami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(910, 'jog@narayankami', 'Simultaneous-Use', ':=', '1'),
(911, 'jog@padamdhami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(912, 'jog@padamdhami', 'Simultaneous-Use', ':=', '1'),
(913, 'jog@prithvibhatta', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(914, 'jog@prithvibhatta', 'Simultaneous-Use', ':=', '1'),
(915, 'jog@sanjeeb', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(916, 'jog@sanjeeb', 'Simultaneous-Use', ':=', '1'),
(917, 'jog@saritajoshi', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(918, 'jog@saritajoshi', 'Simultaneous-Use', ':=', '1'),
(919, 'jog@shantidhami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(920, 'jog@shantidhami', 'Simultaneous-Use', ':=', '1'),
(921, 'joj_ganeshchand', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(922, 'joj_ganeshchand', 'Simultaneous-Use', ':=', '1'),
(923, 'joj_jaymahara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(924, 'joj_jaymahara', 'Simultaneous-Use', ':=', '1'),
(925, 'joj_manojbk', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(926, 'joj_manojbk', 'Simultaneous-Use', ':=', '1'),
(927, 'joj@tarakathayat', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(928, 'joj@tarakathayat', 'Simultaneous-Use', ':=', '1'),
(929, 'kalawati693', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(930, 'kalawati693', 'Simultaneous-Use', ':=', '1'),
(931, 'kamala72', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(932, 'kamala72', 'Simultaneous-Use', ':=', '1'),
(933, 'karan204', 'MD5-Password', ':=', 'e10adc3949ba59abbe56e057f20f883e'),
(934, 'karan204', 'Simultaneous-Use', ':=', '1'),
(935, 'karan337', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(936, 'karan337', 'Simultaneous-Use', ':=', '1'),
(937, 'karan97', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(938, 'karan97', 'Simultaneous-Use', ':=', '1'),
(939, 'katal_maheshpandey', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(940, 'katal_maheshpandey', 'Simultaneous-Use', ':=', '1'),
(941, 'kdkbahadur76', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(942, 'kdkbahadur76', 'Simultaneous-Use', ':=', '1'),
(943, 'khadak713', 'MD5-Password', ':=', 'e10adc3949ba59abbe56e057f20f883e'),
(944, 'khadak713', 'Simultaneous-Use', ':=', '1'),
(945, 'khajurani_ganeshbist', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(946, 'khajurani_ganeshbist', 'Simultaneous-Use', ':=', '1'),
(947, 'khajurani_keshab', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(948, 'khajurani_keshab', 'Simultaneous-Use', ':=', '1'),
(949, 'khajurani_lalibist', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(950, 'khajurani_lalibist', 'Simultaneous-Use', ':=', '1'),
(951, 'khajurani_ram', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(952, 'khajurani_ram', 'Simultaneous-Use', ':=', '1'),
(953, 'khajurani_sabinbudha', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(954, 'khajurani_sabinbudha', 'Simultaneous-Use', ':=', '1'),
(955, 'kumarharishb_gaibd', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(956, 'kumarharishb_gaibd', 'Simultaneous-Use', ':=', '1'),
(957, 'lal82', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(958, 'lal82', 'Simultaneous-Use', ':=', '1'),
(959, 'laxman56', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(960, 'laxman56', 'Simultaneous-Use', ':=', '1'),
(961, 'laxman83', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(962, 'laxman83', 'Simultaneous-Use', ':=', '1'),
(963, 'laxmibhat_joj', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(964, 'laxmibhat_joj', 'Simultaneous-Use', ':=', '1'),
(965, 'lila95', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(966, 'lila95', 'Simultaneous-Use', ':=', '1'),
(967, 'lokbist_joj', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(968, 'lokbist_joj', 'Simultaneous-Use', ':=', '1'),
(969, 'madhu630', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(970, 'madhu630', 'Simultaneous-Use', ':=', '1'),
(971, 'mahadev09', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(972, 'mahadev09', 'Simultaneous-Use', ':=', '1'),
(973, 'manbahadur46', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(974, 'manbahadur46', 'Simultaneous-Use', ':=', '1'),
(975, 'mangala656', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(976, 'mangala656', 'Simultaneous-Use', ':=', '1'),
(977, 'manju803', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(978, 'manju803', 'Simultaneous-Use', ':=', '1'),
(979, 'manoj32', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(980, 'manoj32', 'Simultaneous-Use', ':=', '1'),
(981, 'maya09', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(982, 'maya09', 'Simultaneous-Use', ':=', '1'),
(983, 'mina602', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(984, 'mina602', 'Simultaneous-Use', ':=', '1'),
(985, 'nandkishor10', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(986, 'nandkishor10', 'Simultaneous-Use', ':=', '1'),
(987, 'narendra150', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(988, 'narendra150', 'Simultaneous-Use', ':=', '1'),
(989, 'naresh76', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(990, 'naresh76', 'Simultaneous-Use', ':=', '1'),
(991, 'nilkantha31', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(992, 'nilkantha31', 'Simultaneous-Use', ':=', '1'),
(993, 'nirmala19', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(994, 'nirmala19', 'Simultaneous-Use', ':=', '1'),
(995, 'office@sudurlink.com.np', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(996, 'pa_ammarbist', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(997, 'pa_ammarbist', 'Simultaneous-Use', ':=', '1'),
(998, 'pa_policeward9', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(999, 'pa_policeward9', 'Simultaneous-Use', ':=', '1'),
(1000, 'padam15', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1001, 'padam15', 'Simultaneous-Use', ':=', '1'),
(1002, 'parmanand498', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1003, 'parmanand498', 'Simultaneous-Use', ':=', '1'),
(1004, 'pirilal412', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1005, 'pirilal412', 'Simultaneous-Use', ':=', '1'),
(1006, 'police18', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1007, 'police18', 'Simultaneous-Use', ':=', '1'),
(1008, 'prajapati74', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1009, 'prajapati74', 'Simultaneous-Use', ':=', '1'),
(1010, 'prakash12', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1011, 'prakash12', 'Simultaneous-Use', ':=', '1'),
(1012, 'prem43', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1013, 'prem43', 'Simultaneous-Use', ':=', '1'),
(1014, 'prem77', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1015, 'prem77', 'Simultaneous-Use', ':=', '1'),
(1016, 'prembhat_jal', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1017, 'prembhat_jal', 'Simultaneous-Use', ':=', '1'),
(1018, 'pujabohara_salun', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1019, 'pujabohara_salun', 'Simultaneous-Use', ':=', '1'),
(1020, 'pusparaj598', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1021, 'pusparaj598', 'Simultaneous-Use', ':=', '1'),
(1022, 'radhika_sal', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1023, 'radhika_sal', 'Simultaneous-Use', ':=', '1'),
(1024, 'raj77', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1025, 'raj77', 'Simultaneous-Use', ':=', '1'),
(1026, 'rajbista_tudela', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1027, 'rajbista_tudela', 'Simultaneous-Use', ':=', '1'),
(1028, 'ram09', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1029, 'ram09', 'Simultaneous-Use', ':=', '1'),
(1030, 'ram416', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1031, 'ram416', 'Simultaneous-Use', ':=', '1'),
(1032, 'ramchandra_jog', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1033, 'ramchandra_jog', 'Simultaneous-Use', ':=', '1'),
(1034, 'ramkunjeda_tudela', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1035, 'ramkunjeda_tudela', 'Simultaneous-Use', ':=', '1'),
(1036, 'rohit028', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1037, 'rohit028', 'Simultaneous-Use', ':=', '1'),
(1038, 'sagar949', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1039, 'sagar949', 'Simultaneous-Use', ':=', '1'),
(1040, 'salghadi_basanti', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1041, 'salghadi_basanti', 'Simultaneous-Use', ':=', '1'),
(1042, 'salghadi_chandrabhusan', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1043, 'salghadi_chandrabhusan', 'Simultaneous-Use', ':=', '1'),
(1044, 'salghadi_manibist', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1045, 'salghadi_manibist', 'Simultaneous-Use', ':=', '1'),
(1046, 'salghadi_prakash', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1047, 'salghadi_prakash', 'Simultaneous-Use', ':=', '1'),
(1048, 'salghadi_sherkunwar', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1049, 'salghadi_sherkunwar', 'Simultaneous-Use', ':=', '1'),
(1050, 'salghadi_yogesh', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1051, 'salghadi_yogesh', 'Simultaneous-Use', ':=', '1'),
(1052, 'salun_dankathayet', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1053, 'salun_dankathayet', 'Simultaneous-Use', ':=', '1'),
(1054, 'salun_shrijanajoshi', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1055, 'salun_shrijanajoshi', 'Simultaneous-Use', ':=', '1'),
(1056, 'santosh982', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1057, 'santosh982', 'Simultaneous-Use', ':=', '1'),
(1058, 'sarada34', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1059, 'sarada34', 'Simultaneous-Use', ':=', '1'),
(1060, 'sbss290', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1061, 'sbss290', 'Simultaneous-Use', ':=', '1'),
(1062, 'shankar_joj', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1063, 'shankar_joj', 'Simultaneous-Use', ':=', '1'),
(1064, 'shankar977', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1065, 'shankar977', 'Simultaneous-Use', ':=', '1'),
(1066, 'sher25', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1067, 'sher25', 'Simultaneous-Use', ':=', '1'),
(1068, 'siddanathcoop_pa10', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1069, 'siddanathcoop_pa10', 'Simultaneous-Use', ':=', '1'),
(1070, 'slvt_birendra', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1071, 'slvt_birendra', 'Simultaneous-Use', ':=', '1'),
(1072, 'slvt_dharma', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1073, 'slvt_dharma', 'Simultaneous-Use', ':=', '1'),
(1074, 'slvt_dineshdhami', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1075, 'slvt_dineshdhami', 'Simultaneous-Use', ':=', '1'),
(1076, 'slvt_kamalgurung', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1077, 'slvt_kamalgurung', 'Simultaneous-Use', ':=', '1'),
(1078, 'slvt_madhabbohara', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1079, 'slvt_madhabbohara', 'Simultaneous-Use', ':=', '1'),
(1080, 'sudurkhabar', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1081, 'sudurkhabar', 'Simultaneous-Use', ':=', '1'),
(1082, 'sunil049', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1083, 'sunil049', 'Simultaneous-Use', ':=', '1'),
(1084, 'suniltikhangari_gaibd', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1085, 'suniltikhangari_gaibd', 'Simultaneous-Use', ':=', '1'),
(1086, 'tank96', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1087, 'tank96', 'Simultaneous-Use', ':=', '1'),
(1088, 'tejkhatri_salun', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1089, 'tejkhatri_salun', 'Simultaneous-Use', ':=', '1'),
(1090, 'tek317', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1091, 'tek317', 'Simultaneous-Use', ':=', '1'),
(1092, 'tikaram21', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1093, 'tikaram21', 'Simultaneous-Use', ':=', '1'),
(1094, 'tilak73', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1095, 'tilak73', 'Simultaneous-Use', ':=', '1'),
(1096, 'uttam_joj', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1097, 'uttam_joj', 'Simultaneous-Use', ':=', '1'),
(1098, 'ward10_parshuram', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1099, 'ward10_parshuram', 'Simultaneous-Use', ':=', '1'),
(1100, 'ward676', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1101, 'ward676', 'Simultaneous-Use', ':=', '1'),
(1102, 'ward8_ali', 'MD5-Password', ':=', '9996535e07258a7bbfd8b132435c5962'),
(1103, 'yub47', 'MD5-Password', ':=', '25d55ad283aa400af464c76d713c07ad'),
(1104, 'yub47', 'Simultaneous-Use', ':=', '1');

-- --------------------------------------------------------

--
-- Table structure for table `radpostauth`
--

CREATE TABLE `radpostauth` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `username` varchar(64) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '',
  `pass` varchar(64) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT '',
  `reply` varchar(100) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `authdate` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `nasipaddress` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `mac` text CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
(154, 'afilal_jal', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(155, 'afilal_jal', 'ChilliSpot-Max-Total-Octets', ':=', '183446274048'),
(156, 'afilal_jal', 'ChilliSpot-Max-Down-Octets', ':=', '166163644416'),
(157, 'afilal_jal', 'ChilliSpot-Max-Up-Octets', ':=', '17282629632'),
(158, 'afilal_jal', 'Session-Timeout', ':=', '16754400'),
(159, 'ali_bimala', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(160, 'ali_bimala', 'ChilliSpot-Max-Total-Octets', ':=', '954611007488'),
(161, 'ali_bimala', 'ChilliSpot-Max-Down-Octets', ':=', '871952809984'),
(162, 'ali_bimala', 'ChilliSpot-Max-Up-Octets', ':=', '82659246080'),
(163, 'ali_bimala', 'Session-Timeout', ':=', '6537600'),
(164, 'ali_dandhami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(165, 'ali_dandhami', 'ChilliSpot-Max-Total-Octets', ':=', '43524292608'),
(166, 'ali_dandhami', 'ChilliSpot-Max-Down-Octets', ':=', '33002881024'),
(167, 'ali_dandhami', 'ChilliSpot-Max-Up-Octets', ':=', '10522460160'),
(168, 'ali_dandhami', 'Session-Timeout', ':=', '6087600'),
(169, 'ali_dannepali', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(170, 'ali_dannepali', 'ChilliSpot-Max-Total-Octets', ':=', '17343447040'),
(171, 'ali_dannepali', 'ChilliSpot-Max-Down-Octets', ':=', '15770583040'),
(172, 'ali_dannepali', 'ChilliSpot-Max-Up-Octets', ':=', '1572864000'),
(173, 'ali_dannepali', 'Session-Timeout', ':=', '3243600'),
(174, 'ali_devmahara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(175, 'ali_devmahara', 'ChilliSpot-Max-Total-Octets', ':=', '417333248'),
(176, 'ali_devmahara', 'ChilliSpot-Max-Down-Octets', ':=', '361758720'),
(177, 'ali_devmahara', 'ChilliSpot-Max-Up-Octets', ':=', '56623104'),
(178, 'ali_devmahara', 'Session-Timeout', ':=', '7200'),
(179, 'ali_dhamiramesh', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(180, 'ali_durgass', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(181, 'ali_durgass', 'Session-Timeout', ':=', '2592000'),
(182, 'ali_gobinda', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(183, 'ali_gobinda', 'ChilliSpot-Max-Total-Octets', ':=', '3316645888'),
(184, 'ali_gobinda', 'ChilliSpot-Max-Down-Octets', ':=', '3057647616'),
(185, 'ali_gobinda', 'ChilliSpot-Max-Up-Octets', ':=', '260046848'),
(186, 'ali_gobinda', 'Session-Timeout', ':=', '6076800'),
(187, 'ali_harijoshi', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(188, 'ali_harijoshi', 'ChilliSpot-Max-Total-Octets', ':=', '677261606912'),
(189, 'ali_harijoshi', 'ChilliSpot-Max-Down-Octets', ':=', '622705246208'),
(190, 'ali_harijoshi', 'ChilliSpot-Max-Up-Octets', ':=', '54557409280'),
(191, 'ali_harijoshi', 'Session-Timeout', ':=', '7214400'),
(192, 'ali_janjyoti', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(193, 'ali_janjyoti', 'ChilliSpot-Max-Total-Octets', ':=', '31082938368'),
(194, 'ali_janjyoti', 'ChilliSpot-Max-Down-Octets', ':=', '27599568896'),
(195, 'ali_janjyoti', 'ChilliSpot-Max-Up-Octets', ':=', '3483369472'),
(196, 'ali_janjyoti', 'Session-Timeout', ':=', '162000'),
(197, 'ali_lalebudha', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(198, 'ali_lalebudha', 'ChilliSpot-Max-Total-Octets', ':=', '2179232432128'),
(199, 'ali_lalebudha', 'ChilliSpot-Max-Down-Octets', ':=', '1986799861760'),
(200, 'ali_lalebudha', 'ChilliSpot-Max-Up-Octets', ':=', '192433618944'),
(201, 'ali_lalebudha', 'Session-Timeout', ':=', '7304400'),
(202, 'ali_manmahara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(203, 'ali_mindhami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(204, 'ali_mindhami', 'ChilliSpot-Max-Total-Octets', ':=', '133247795200'),
(205, 'ali_mindhami', 'ChilliSpot-Max-Down-Octets', ':=', '121753305088'),
(206, 'ali_mindhami', 'ChilliSpot-Max-Up-Octets', ':=', '11494490112'),
(207, 'ali_mindhami', 'Session-Timeout', ':=', '6530400'),
(208, 'ali_narendra', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(209, 'ali_narendra', 'ChilliSpot-Max-Total-Octets', ':=', '797382279168'),
(210, 'ali_narendra', 'ChilliSpot-Max-Down-Octets', ':=', '746624909312'),
(211, 'ali_narendra', 'ChilliSpot-Max-Up-Octets', ':=', '50757369856'),
(212, 'ali_narendra', 'Session-Timeout', ':=', '6678000'),
(213, 'ali_padambohara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(214, 'ali_prajapati', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(215, 'ali_prajapati', 'ChilliSpot-Max-Total-Octets', ':=', '1583797501952'),
(216, 'ali_prajapati', 'ChilliSpot-Max-Down-Octets', ':=', '1442244984832'),
(217, 'ali_prajapati', 'ChilliSpot-Max-Up-Octets', ':=', '141552517120'),
(218, 'ali_prajapati', 'Session-Timeout', ':=', '12567600'),
(219, 'ali_prakashdhami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(220, 'ali_prakashdhami', 'Session-Timeout', ':=', '82800'),
(221, 'ali_rajendramadai', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(222, 'ali_ratan', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(223, 'ali_ratan', 'ChilliSpot-Max-Total-Octets', ':=', '4194304'),
(224, 'ali_ratan', 'ChilliSpot-Max-Down-Octets', ':=', '4194304'),
(225, 'ali_roshan', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(226, 'ali_roshan', 'Session-Timeout', ':=', '9295200'),
(227, 'ali_sharada', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(228, 'ali_sharada', 'ChilliSpot-Max-Total-Octets', ':=', '2399698681856'),
(229, 'ali_sharada', 'ChilliSpot-Max-Down-Octets', ':=', '2148236525568'),
(230, 'ali_sharada', 'ChilliSpot-Max-Up-Octets', ':=', '251462156288'),
(231, 'ali_sharada', 'Session-Timeout', ':=', '18118800'),
(232, 'ali_tekkunwar', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(233, 'ali_tekpandey', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(234, 'ali_tekpandey', 'ChilliSpot-Max-Total-Octets', ':=', '656254435328'),
(235, 'ali_tekpandey', 'ChilliSpot-Max-Down-Octets', ':=', '611890233344'),
(236, 'ali_tekpandey', 'ChilliSpot-Max-Up-Octets', ':=', '44364201984'),
(237, 'ali_tekpandey', 'Session-Timeout', ':=', '9349200'),
(238, 'alital_police', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(239, 'alital_police', 'ChilliSpot-Max-Total-Octets', ':=', '786592432128'),
(240, 'alital_police', 'ChilliSpot-Max-Down-Octets', ':=', '697944768512'),
(241, 'alital_police', 'ChilliSpot-Max-Up-Octets', ':=', '88647663616'),
(242, 'alital_police', 'Session-Timeout', ':=', '6062400'),
(243, 'amar37', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(244, 'amar37', 'ChilliSpot-Max-Total-Octets', ':=', '649298182144'),
(245, 'amar37', 'ChilliSpot-Max-Down-Octets', ':=', '591827828736'),
(246, 'amar37', 'ChilliSpot-Max-Up-Octets', ':=', '57470353408'),
(247, 'amar37', 'Session-Timeout', ':=', '5666400'),
(248, 'ambika60', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(249, 'ambika60', 'ChilliSpot-Max-Total-Octets', ':=', '5705302016'),
(250, 'ambika60', 'ChilliSpot-Max-Down-Octets', ':=', '5401214976'),
(251, 'ambika60', 'ChilliSpot-Max-Up-Octets', ':=', '304087040'),
(252, 'ambika60', 'Session-Timeout', ':=', '3103200'),
(253, 'ammarbk_tudela', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(254, 'ammarbk_tudela', 'Session-Timeout', ':=', '385200'),
(255, 'aroshi300', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(256, 'aroshi300', 'ChilliSpot-Max-Total-Octets', ':=', '11487150080'),
(257, 'aroshi300', 'ChilliSpot-Max-Down-Octets', ':=', '10981736448'),
(258, 'aroshi300', 'ChilliSpot-Max-Up-Octets', ':=', '505413632'),
(259, 'aroshi300', 'Session-Timeout', ':=', '31168800'),
(260, 'bhagatpur1', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(261, 'bhagatpur1', 'ChilliSpot-Max-Total-Octets', ':=', '29169287168'),
(262, 'bhagatpur1', 'ChilliSpot-Max-Down-Octets', ':=', '27149729792'),
(263, 'bhagatpur1', 'ChilliSpot-Max-Up-Octets', ':=', '2019557376'),
(264, 'bhagatpur1', 'Session-Timeout', ':=', '3258000'),
(265, 'bhan39', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(266, 'bhan39', 'ChilliSpot-Max-Total-Octets', ':=', '339317096448'),
(267, 'bhan39', 'ChilliSpot-Max-Down-Octets', ':=', '305012932608'),
(268, 'bhan39', 'ChilliSpot-Max-Up-Octets', ':=', '34304163840'),
(269, 'bhan39', 'Session-Timeout', ':=', '4676400'),
(270, 'bhanbohara_salun', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(271, 'bhanbohara_salun', 'Session-Timeout', ':=', '716400'),
(272, 'bhim10', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(273, 'bhim10', 'ChilliSpot-Max-Total-Octets', ':=', '339196510208'),
(274, 'bhim10', 'ChilliSpot-Max-Down-Octets', ':=', '313695141888'),
(275, 'bhim10', 'ChilliSpot-Max-Up-Octets', ':=', '25501368320'),
(276, 'bhim10', 'Session-Timeout', ':=', '5065200'),
(277, 'bhim46', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(278, 'bhim46', 'ChilliSpot-Max-Total-Octets', ':=', '298278977536'),
(279, 'bhim46', 'ChilliSpot-Max-Down-Octets', ':=', '274758369280'),
(280, 'bhim46', 'ChilliSpot-Max-Up-Octets', ':=', '23520608256'),
(281, 'bhim46', 'Session-Timeout', ':=', '5022000'),
(282, 'binod77', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(283, 'binod77', 'ChilliSpot-Max-Total-Octets', ':=', '41179676672'),
(284, 'binod77', 'ChilliSpot-Max-Down-Octets', ':=', '35000418304'),
(285, 'binod77', 'ChilliSpot-Max-Up-Octets', ':=', '6179258368'),
(286, 'binod77', 'Session-Timeout', ':=', '3816000'),
(287, 'binodbohara_gaibd', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(288, 'birendra04', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(289, 'birendra04', 'ChilliSpot-Max-Total-Octets', ':=', '204438765568'),
(290, 'birendra04', 'ChilliSpot-Max-Down-Octets', ':=', '185579077632'),
(291, 'birendra04', 'ChilliSpot-Max-Up-Octets', ':=', '18858639360'),
(292, 'birendra04', 'Session-Timeout', ':=', '4899600'),
(293, 'birendra56', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(294, 'birendra56', 'ChilliSpot-Max-Total-Octets', ':=', '22487760896'),
(295, 'birendra56', 'ChilliSpot-Max-Down-Octets', ':=', '20136853504'),
(296, 'birendra56', 'ChilliSpot-Max-Up-Octets', ':=', '2350907392'),
(297, 'birendra56', 'Session-Timeout', ':=', '3182400'),
(298, 'birendra92', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(299, 'birendra92', 'ChilliSpot-Max-Total-Octets', ':=', '582348701696'),
(300, 'birendra92', 'ChilliSpot-Max-Down-Octets', ':=', '536396955648'),
(301, 'birendra92', 'ChilliSpot-Max-Up-Octets', ':=', '45951746048'),
(302, 'birendra92', 'Session-Timeout', ':=', '7984800'),
(303, 'birendra996', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(304, 'birendra996', 'ChilliSpot-Max-Total-Octets', ':=', '298844160'),
(305, 'birendra996', 'ChilliSpot-Max-Down-Octets', ':=', '285212672'),
(306, 'birendra996', 'ChilliSpot-Max-Up-Octets', ':=', '13631488'),
(307, 'birendra996', 'Session-Timeout', ':=', '2592000'),
(308, 'bisnakhadka_gaibd', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(309, 'bisnakhadka_gaibd', 'ChilliSpot-Max-Total-Octets', ':=', '278185115648'),
(310, 'bisnakhadka_gaibd', 'ChilliSpot-Max-Down-Octets', ':=', '260742053888'),
(311, 'bisnakhadka_gaibd', 'ChilliSpot-Max-Up-Octets', ':=', '17444110336'),
(312, 'bisnakhadka_gaibd', 'Session-Timeout', ':=', '32238000'),
(313, 'boharaambika_gaibd', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(314, 'boharaambika_gaibd', 'ChilliSpot-Max-Total-Octets', ':=', '732837183488'),
(315, 'boharaambika_gaibd', 'ChilliSpot-Max-Down-Octets', ':=', '672325959680'),
(316, 'boharaambika_gaibd', 'ChilliSpot-Max-Up-Octets', ':=', '60511223808'),
(317, 'boharaambika_gaibd', 'Session-Timeout', ':=', '34376400'),
(318, 'boharakaran_salun', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(319, 'boharakaran_salun', 'Session-Timeout', ':=', '583200'),
(320, 'chetanpujara_ward10', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(321, 'chetanpujara_ward10', 'Session-Timeout', ':=', '6879600'),
(322, 'chintan78', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(323, 'chintan78', 'ChilliSpot-Max-Total-Octets', ':=', '41943040'),
(324, 'chintan78', 'ChilliSpot-Max-Down-Octets', ':=', '39845888'),
(325, 'chintan78', 'ChilliSpot-Max-Up-Octets', ':=', '2097152'),
(326, 'chintan78', 'Session-Timeout', ':=', '3898800'),
(327, 'dambar31', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(328, 'dambar31', 'ChilliSpot-Max-Total-Octets', ':=', '727550263296'),
(329, 'dambar31', 'ChilliSpot-Max-Down-Octets', ':=', '677138923520'),
(330, 'dambar31', 'ChilliSpot-Max-Up-Octets', ':=', '50411339776'),
(331, 'dambar31', 'Session-Timeout', ':=', '7005600'),
(332, 'deepak04', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(333, 'deepak04', 'ChilliSpot-Max-Total-Octets', ':=', '690230394880'),
(334, 'deepak04', 'ChilliSpot-Max-Down-Octets', ':=', '630335733760'),
(335, 'deepak04', 'ChilliSpot-Max-Up-Octets', ':=', '59894661120'),
(336, 'deepak04', 'Session-Timeout', ':=', '5878800'),
(337, 'devaki_joj', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(338, 'devaki_joj', 'Session-Timeout', ':=', '1962000'),
(339, 'dhauli71', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(340, 'dhauli71', 'ChilliSpot-Max-Total-Octets', ':=', '534198091776'),
(341, 'dhauli71', 'ChilliSpot-Max-Down-Octets', ':=', '492749979648'),
(342, 'dhauli71', 'ChilliSpot-Max-Up-Octets', ':=', '41448112128'),
(343, 'dhauli71', 'Session-Timeout', ':=', '5637600'),
(344, 'dilbohara_vtsl', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(345, 'dilbohara_vtsl', 'ChilliSpot-Max-Total-Octets', ':=', '62914560'),
(346, 'dilbohara_vtsl', 'ChilliSpot-Max-Down-Octets', ':=', '58720256'),
(347, 'dilbohara_vtsl', 'ChilliSpot-Max-Up-Octets', ':=', '4194304'),
(348, 'dilbohara_vtsl', 'Session-Timeout', ':=', '31104000'),
(349, 'diwakar39', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(350, 'diwakar39', 'ChilliSpot-Max-Total-Octets', ':=', '411093172224'),
(351, 'diwakar39', 'ChilliSpot-Max-Down-Octets', ':=', '380387721216'),
(352, 'diwakar39', 'ChilliSpot-Max-Up-Octets', ':=', '30704402432'),
(353, 'diwakar39', 'Session-Timeout', ':=', '6829200'),
(354, 'dola_birhamjali', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(355, 'dola_birhamjali', 'ChilliSpot-Max-Total-Octets', ':=', '108003328'),
(356, 'dola_birhamjali', 'ChilliSpot-Max-Down-Octets', ':=', '97517568'),
(357, 'dola_birhamjali', 'ChilliSpot-Max-Up-Octets', ':=', '10485760'),
(358, 'dola_chandrahamjali', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(359, 'dola_chandrathapa', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(360, 'dola_dharmendra', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(361, 'dola_priyamagar', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(362, 'dola_priyamagar', 'Session-Timeout', ':=', '3027600'),
(363, 'dola_tilakmagar', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(364, 'dola_tilakmagar', 'ChilliSpot-Max-Total-Octets', ':=', '2829058048'),
(365, 'dola_tilakmagar', 'ChilliSpot-Max-Down-Octets', ':=', '2672820224'),
(366, 'dola_tilakmagar', 'ChilliSpot-Max-Up-Octets', ':=', '156237824'),
(367, 'dola_tilakmagar', 'Session-Timeout', ':=', '31154400'),
(368, 'durabist_tudela', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(369, 'durabist_tudela', 'ChilliSpot-Max-Total-Octets', ':=', '13631488'),
(370, 'durabist_tudela', 'ChilliSpot-Max-Down-Octets', ':=', '12582912'),
(371, 'durabist_tudela', 'Session-Timeout', ':=', '478800'),
(372, 'gai_awasthirajendra', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(373, 'gai_santoshbohara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(374, 'gai_santoshbohara', 'ChilliSpot-Max-Total-Octets', ':=', '1521527816192'),
(375, 'gai_santoshbohara', 'ChilliSpot-Max-Down-Octets', ':=', '1345481342976'),
(376, 'gai_santoshbohara', 'ChilliSpot-Max-Up-Octets', ':=', '176046473216'),
(377, 'gai_santoshbohara', 'Session-Timeout', ':=', '4633200'),
(378, 'gaibd_asmitakhadka', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(379, 'gaibd_asmitakhadka', 'ChilliSpot-Max-Total-Octets', ':=', '27707572224'),
(380, 'gaibd_asmitakhadka', 'ChilliSpot-Max-Down-Octets', ':=', '24984420352'),
(381, 'gaibd_asmitakhadka', 'ChilliSpot-Max-Up-Octets', ':=', '2723151872'),
(382, 'gaibd_asmitakhadka', 'Session-Timeout', ':=', '31240800'),
(383, 'gaibd_dammarbhat', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(384, 'gaibd_deepakdhami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(385, 'gaibd_deepakdhami', 'Session-Timeout', ':=', '31104000'),
(386, 'gaibd_dipendradhami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(387, 'gaibd_dipendrakami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(388, 'gaibd_dipendrakami', 'ChilliSpot-Max-Total-Octets', ':=', '397437566976'),
(389, 'gaibd_dipendrakami', 'ChilliSpot-Max-Down-Octets', ':=', '363591630848'),
(390, 'gaibd_dipendrakami', 'ChilliSpot-Max-Up-Octets', ':=', '33845936128'),
(391, 'gaibd_dipendrakami', 'Session-Timeout', ':=', '3193200'),
(392, 'gaibd_ganeshthagunna', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(393, 'gaibd_ganeshthagunna', 'ChilliSpot-Max-Total-Octets', ':=', '13368295424'),
(394, 'gaibd_ganeshthagunna', 'ChilliSpot-Max-Down-Octets', ':=', '10979639296'),
(395, 'gaibd_ganeshthagunna', 'ChilliSpot-Max-Up-Octets', ':=', '2388656128'),
(396, 'gaibd_ganeshthagunna', 'Session-Timeout', ':=', '31237200'),
(397, 'gaibd_gopalbohara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(398, 'gaibd_gopalbohara', 'Session-Timeout', ':=', '82800'),
(399, 'gaibd_haribhan', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(400, 'gaibd_harkbam', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(401, 'gaibd_janjyotimabi', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(402, 'gaibd_khadakbohara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(403, 'gaibd_khemrajdangi', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(404, 'gaibd_khemrajdangi', 'ChilliSpot-Max-Total-Octets', ':=', '102760448'),
(405, 'gaibd_khemrajdangi', 'ChilliSpot-Max-Down-Octets', ':=', '99614720'),
(406, 'gaibd_khemrajdangi', 'ChilliSpot-Max-Up-Octets', ':=', '3145728'),
(407, 'gaibd_manmatibohara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(408, 'gaibd_manmatibohara', 'ChilliSpot-Max-Total-Octets', ':=', '1054059003904'),
(409, 'gaibd_manmatibohara', 'ChilliSpot-Max-Down-Octets', ':=', '972163121152'),
(410, 'gaibd_manmatibohara', 'ChilliSpot-Max-Up-Octets', ':=', '81895882752'),
(411, 'gaibd_manmatibohara', 'Session-Timeout', ':=', '3150000'),
(412, 'gaibd_minkhadka', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(413, 'gaibd_minkhadka', 'ChilliSpot-Max-Total-Octets', ':=', '926455693312'),
(414, 'gaibd_minkhadka', 'ChilliSpot-Max-Down-Octets', ':=', '823475044352'),
(415, 'gaibd_minkhadka', 'ChilliSpot-Max-Up-Octets', ':=', '102980648960'),
(416, 'gaibd_minkhadka', 'Session-Timeout', ':=', '33796800'),
(417, 'gaibd_narbahadur', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(418, 'gaibd_narbahadur', 'ChilliSpot-Max-Total-Octets', ':=', '1177656754176'),
(419, 'gaibd_narbahadur', 'ChilliSpot-Max-Down-Octets', ':=', '1062613286912'),
(420, 'gaibd_narbahadur', 'ChilliSpot-Max-Up-Octets', ':=', '115044515840'),
(421, 'gaibd_narbahadur', 'Session-Timeout', ':=', '6541200'),
(422, 'gaibd_narbohara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(423, 'gaibd_narbohara', 'ChilliSpot-Max-Total-Octets', ':=', '17896046592'),
(424, 'gaibd_narbohara', 'ChilliSpot-Max-Down-Octets', ':=', '13188988928'),
(425, 'gaibd_narbohara', 'ChilliSpot-Max-Up-Octets', ':=', '4708106240'),
(426, 'gaibd_narbohara', 'Session-Timeout', ':=', '1011600'),
(427, 'gaibd_nareshbohara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(428, 'gaibd_nareshbohara', 'Session-Timeout', ':=', '82800'),
(429, 'gaibd_prembohara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(430, 'gaibd_prembohara', 'Session-Timeout', ':=', '31104000'),
(431, 'gaibd_sharadadevi', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(432, 'gaibd_sushilabist', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(433, 'gaibd_sushilabist', 'Session-Timeout', ':=', '82800'),
(434, 'gaibd_thagunnaminesh', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(435, 'gaibd_thagunnaminesh', 'ChilliSpot-Max-Total-Octets', ':=', '1561135677440'),
(436, 'gaibd_thagunnaminesh', 'ChilliSpot-Max-Down-Octets', ':=', '1378138193920'),
(437, 'gaibd_thagunnaminesh', 'ChilliSpot-Max-Up-Octets', ':=', '182997483520'),
(438, 'gaibd_thagunnaminesh', 'Session-Timeout', ':=', '35510400'),
(439, 'gaibd_tulkhadka', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(440, 'gaibd_tulkhadka', 'ChilliSpot-Max-Total-Octets', ':=', '6523191296'),
(441, 'gaibd_tulkhadka', 'ChilliSpot-Max-Down-Octets', ':=', '5966397440'),
(442, 'gaibd_tulkhadka', 'ChilliSpot-Max-Up-Octets', ':=', '557842432'),
(443, 'gaibd_tulkhadka', 'Session-Timeout', ':=', '31176000'),
(444, 'gaibd_ward9', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(445, 'gaira_bhakta_tpmg', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(446, 'gaira_bhakta_tpmg', 'ChilliSpot-Max-Total-Octets', ':=', '556842090496'),
(447, 'gaira_bhakta_tpmg', 'ChilliSpot-Max-Down-Octets', ':=', '518595280896'),
(448, 'gaira_bhakta_tpmg', 'ChilliSpot-Max-Up-Octets', ':=', '38246809600'),
(449, 'gaira_bhakta_tpmg', 'Session-Timeout', ':=', '5320800'),
(450, 'gaira_bhanu_bhakta', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(451, 'gaira_bhanu_bhakta', 'ChilliSpot-Max-Total-Octets', ':=', '919929356288'),
(452, 'gaira_bhanu_bhakta', 'ChilliSpot-Max-Down-Octets', ':=', '860787572736'),
(453, 'gaira_bhanu_bhakta', 'ChilliSpot-Max-Up-Octets', ':=', '59141783552'),
(454, 'gaira_bhanu_bhakta', 'Session-Timeout', ':=', '6663600'),
(455, 'gaira_bhoj_malla', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(456, 'gaira_bhoj_malla', 'ChilliSpot-Max-Total-Octets', ':=', '778253107200'),
(457, 'gaira_bhoj_malla', 'ChilliSpot-Max-Down-Octets', ':=', '731012661248'),
(458, 'gaira_bhoj_malla', 'ChilliSpot-Max-Up-Octets', ':=', '47241494528'),
(459, 'gaira_bhoj_malla', 'Session-Timeout', ':=', '6940800'),
(460, 'gaira_ganesh_basnet', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(461, 'gaira_ganesh_basnet', 'ChilliSpot-Max-Total-Octets', ':=', '1616068476928'),
(462, 'gaira_ganesh_basnet', 'ChilliSpot-Max-Down-Octets', ':=', '1473934000128'),
(463, 'gaira_ganesh_basnet', 'ChilliSpot-Max-Up-Octets', ':=', '142134476800'),
(464, 'gaira_ganesh_basnet', 'Session-Timeout', ':=', '3787200'),
(465, 'gaira_gyanu_oli', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(466, 'gaira_gyanu_oli', 'ChilliSpot-Max-Total-Octets', ':=', '590533885952'),
(467, 'gaira_gyanu_oli', 'ChilliSpot-Max-Down-Octets', ':=', '551114768384'),
(468, 'gaira_gyanu_oli', 'ChilliSpot-Max-Up-Octets', ':=', '39419117568'),
(469, 'gaira_gyanu_oli', 'Session-Timeout', ':=', '6750000'),
(470, 'gaira_hament_patali', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(471, 'gaira_indra_davi', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(472, 'gaira_indra_davi', 'ChilliSpot-Max-Total-Octets', ':=', '234049503232'),
(473, 'gaira_indra_davi', 'ChilliSpot-Max-Down-Octets', ':=', '210101075968'),
(474, 'gaira_indra_davi', 'ChilliSpot-Max-Up-Octets', ':=', '23948427264'),
(475, 'gaira_indra_davi', 'Session-Timeout', ':=', '5749200'),
(476, 'gaira_indrabdr_oli', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(477, 'gaira_indrabdr_oli', 'ChilliSpot-Max-Total-Octets', ':=', '508514271232'),
(478, 'gaira_indrabdr_oli', 'ChilliSpot-Max-Down-Octets', ':=', '478054187008'),
(479, 'gaira_indrabdr_oli', 'ChilliSpot-Max-Up-Octets', ':=', '30460084224'),
(480, 'gaira_indrabdr_oli', 'Session-Timeout', ':=', '7117200'),
(481, 'gaira_khagendra_malla', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(482, 'gaira_khagendra_malla', 'ChilliSpot-Max-Total-Octets', ':=', '271221522432'),
(483, 'gaira_khagendra_malla', 'ChilliSpot-Max-Down-Octets', ':=', '251950792704'),
(484, 'gaira_khagendra_malla', 'ChilliSpot-Max-Up-Octets', ':=', '19270729728'),
(485, 'gaira_khagendra_malla', 'Session-Timeout', ':=', '6840000'),
(486, 'gaira_manbdr_thapa', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(487, 'gaira_manbdr_thapa', 'ChilliSpot-Max-Total-Octets', ':=', '1850548944896'),
(488, 'gaira_manbdr_thapa', 'ChilliSpot-Max-Down-Octets', ':=', '1639567065088'),
(489, 'gaira_manbdr_thapa', 'ChilliSpot-Max-Up-Octets', ':=', '210980831232'),
(490, 'gaira_manbdr_thapa', 'Session-Timeout', ':=', '8028000'),
(491, 'gaira_police_post', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(492, 'gaira_police_post', 'ChilliSpot-Max-Total-Octets', ':=', '1607244709888'),
(493, 'gaira_police_post', 'ChilliSpot-Max-Down-Octets', ':=', '1404714352640'),
(494, 'gaira_police_post', 'ChilliSpot-Max-Up-Octets', ':=', '202530357248'),
(495, 'gaira_police_post', 'Session-Timeout', ':=', '7884000'),
(496, 'gaira_rohit_bharati', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(497, 'gaira_sagar_thapa', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(498, 'gaira_sagar_thapa', 'ChilliSpot-Max-Total-Octets', ':=', '276395196416'),
(499, 'gaira_sagar_thapa', 'ChilliSpot-Max-Down-Octets', ':=', '248702304256'),
(500, 'gaira_sagar_thapa', 'ChilliSpot-Max-Up-Octets', ':=', '27692892160'),
(501, 'gaira_sagar_thapa', 'Session-Timeout', ':=', '4262400'),
(502, 'gaira_sarda_malla', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(503, 'gaira_sarda_malla', 'ChilliSpot-Max-Total-Octets', ':=', '685829521408'),
(504, 'gaira_sarda_malla', 'ChilliSpot-Max-Down-Octets', ':=', '627856900096'),
(505, 'gaira_sarda_malla', 'ChilliSpot-Max-Up-Octets', ':=', '57972621312'),
(506, 'gaira_sarda_malla', 'Session-Timeout', ':=', '6559200'),
(507, 'gaira_shukbdr_oli', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(508, 'gaira_shukbdr_oli', 'ChilliSpot-Max-Total-Octets', ':=', '929986248704'),
(509, 'gaira_shukbdr_oli', 'ChilliSpot-Max-Down-Octets', ':=', '855386357760'),
(510, 'gaira_shukbdr_oli', 'ChilliSpot-Max-Up-Octets', ':=', '74599890944'),
(511, 'gaira_shukbdr_oli', 'Session-Timeout', ':=', '7729200'),
(512, 'gaira_tara_ayer', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(513, 'gaira_tara_ayer', 'ChilliSpot-Max-Total-Octets', ':=', '437287649280'),
(514, 'gaira_tara_ayer', 'ChilliSpot-Max-Down-Octets', ':=', '399033499648'),
(515, 'gaira_tara_ayer', 'ChilliSpot-Max-Up-Octets', ':=', '38253101056'),
(516, 'gaira_tara_ayer', 'Session-Timeout', ':=', '7290000'),
(517, 'ganesh520', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(518, 'ganesh520', 'ChilliSpot-Max-Total-Octets', ':=', '13740539904'),
(519, 'ganesh520', 'ChilliSpot-Max-Down-Octets', ':=', '12381585408'),
(520, 'ganesh520', 'ChilliSpot-Max-Up-Octets', ':=', '1358954496'),
(521, 'ganesh520', 'Session-Timeout', ':=', '2682000'),
(522, 'ganesh945', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(523, 'ganesh945', 'ChilliSpot-Max-Total-Octets', ':=', '22544384000'),
(524, 'ganesh945', 'ChilliSpot-Max-Down-Octets', ':=', '19998441472'),
(525, 'ganesh945', 'ChilliSpot-Max-Up-Octets', ':=', '2545942528'),
(526, 'ganesh945', 'Session-Timeout', ':=', '442800'),
(527, 'ganeshbhatt_joj', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(528, 'ganeshbhatt_joj', 'Session-Timeout', ':=', '9594000'),
(529, 'ganga17', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(530, 'ganga17', 'ChilliSpot-Max-Total-Octets', ':=', '200908210176'),
(531, 'ganga17', 'ChilliSpot-Max-Down-Octets', ':=', '179388284928'),
(532, 'ganga17', 'ChilliSpot-Max-Up-Octets', ':=', '21518876672'),
(533, 'ganga17', 'Session-Timeout', ':=', '4597200'),
(534, 'gauradevi62', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(535, 'gauradevi62', 'ChilliSpot-Max-Total-Octets', ':=', '64885882880'),
(536, 'gauradevi62', 'ChilliSpot-Max-Down-Octets', ':=', '58216939520'),
(537, 'gauradevi62', 'ChilliSpot-Max-Up-Octets', ':=', '6669991936'),
(538, 'gauradevi62', 'Session-Timeout', ':=', '3196800'),
(539, 'gopal24', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(540, 'gopal24', 'ChilliSpot-Max-Total-Octets', ':=', '379337048064'),
(541, 'gopal24', 'ChilliSpot-Max-Down-Octets', ':=', '322196996096'),
(542, 'gopal24', 'ChilliSpot-Max-Up-Octets', ':=', '57140051968'),
(543, 'gopal24', 'Session-Timeout', ':=', '3628800'),
(544, 'gopal79', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(545, 'gopal79', 'ChilliSpot-Max-Total-Octets', ':=', '85168488448'),
(546, 'gopal79', 'ChilliSpot-Max-Down-Octets', ':=', '77327237120'),
(547, 'gopal79', 'ChilliSpot-Max-Up-Octets', ':=', '7840202752'),
(548, 'gopal79', 'Session-Timeout', ':=', '4071600'),
(549, 'gorakha664', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(550, 'gorakha664', 'ChilliSpot-Max-Total-Octets', ':=', '826744504320'),
(551, 'gorakha664', 'ChilliSpot-Max-Down-Octets', ':=', '786485477376'),
(552, 'gorakha664', 'ChilliSpot-Max-Up-Octets', ':=', '40259026944'),
(553, 'gorakha664', 'Session-Timeout', ':=', '6667200'),
(554, 'hari14', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(555, 'hari14', 'Session-Timeout', ':=', '3859200'),
(556, 'hari77', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(557, 'hari77', 'ChilliSpot-Max-Total-Octets', ':=', '403940835328'),
(558, 'hari77', 'ChilliSpot-Max-Down-Octets', ':=', '373793226752'),
(559, 'hari77', 'ChilliSpot-Max-Up-Octets', ':=', '30148657152'),
(560, 'hari77', 'Session-Timeout', ':=', '5162400'),
(561, 'haribohara_salun', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(562, 'haribohara_salun', 'Session-Timeout', ':=', '414000'),
(563, 'haridatta688', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(564, 'harish10', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(565, 'harish10', 'ChilliSpot-Max-Total-Octets', ':=', '11260657664'),
(566, 'harish10', 'ChilliSpot-Max-Down-Octets', ':=', '10605297664'),
(567, 'harish10', 'ChilliSpot-Max-Up-Octets', ':=', '655360000'),
(568, 'harish10', 'Session-Timeout', ':=', '3034800'),
(569, 'harish28', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(570, 'harish28', 'ChilliSpot-Max-Total-Octets', ':=', '561171660800'),
(571, 'harish28', 'ChilliSpot-Max-Down-Octets', ':=', '521148563456'),
(572, 'harish28', 'ChilliSpot-Max-Up-Octets', ':=', '40023097344'),
(573, 'harish28', 'Session-Timeout', ':=', '6678000'),
(574, 'hark39', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(575, 'hark39', 'ChilliSpot-Max-Total-Octets', ':=', '383808176128'),
(576, 'hark39', 'ChilliSpot-Max-Down-Octets', ':=', '361814294528'),
(577, 'hark39', 'ChilliSpot-Max-Up-Octets', ':=', '21993881600'),
(578, 'hark39', 'Session-Timeout', ':=', '5220000'),
(579, 'hark48', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(580, 'hark48', 'ChilliSpot-Max-Total-Octets', ':=', '747651465216'),
(581, 'hark48', 'ChilliSpot-Max-Down-Octets', ':=', '699147485184'),
(582, 'hark48', 'ChilliSpot-Max-Up-Octets', ':=', '48505028608'),
(583, 'hark48', 'Session-Timeout', ':=', '6840000'),
(584, 'hark58', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(585, 'hark58', 'ChilliSpot-Max-Total-Octets', ':=', '6928990208'),
(586, 'hark58', 'ChilliSpot-Max-Down-Octets', ':=', '6568280064'),
(587, 'hark58', 'ChilliSpot-Max-Up-Octets', ':=', '359661568'),
(588, 'hark58', 'Session-Timeout', ':=', '82800'),
(589, 'hark88', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(590, 'hark88', 'ChilliSpot-Max-Total-Octets', ':=', '31500271616'),
(591, 'hark88', 'ChilliSpot-Max-Down-Octets', ':=', '28933357568'),
(592, 'hark88', 'ChilliSpot-Max-Up-Octets', ':=', '2567962624'),
(593, 'hark88', 'Session-Timeout', ':=', '3024000'),
(594, 'harsachand_joj', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(595, 'harsachand_joj', 'Session-Timeout', ':=', '8517600'),
(596, 'hikmat17', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(597, 'hikmat17', 'ChilliSpot-Max-Total-Octets', ':=', '731355545600'),
(598, 'hikmat17', 'ChilliSpot-Max-Down-Octets', ':=', '627852705792'),
(599, 'hikmat17', 'ChilliSpot-Max-Up-Octets', ':=', '103502839808'),
(600, 'hikmat17', 'Session-Timeout', ':=', '7077600'),
(601, 'hmtd_ganeshkhadayat', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(602, 'hmtd_ganeshkhadayat', 'Session-Timeout', ':=', '82800'),
(603, 'hmtd_lokendra', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(604, 'hmtd_lokendra', 'Session-Timeout', ':=', '82800'),
(605, 'jagatbohara_tudela', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(606, 'jagatbohara_tudela', 'Session-Timeout', ':=', '439200'),
(607, 'jagdish_salun', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(608, 'jagdish_salun', 'ChilliSpot-Max-Total-Octets', ':=', '62914560'),
(609, 'jagdish_salun', 'ChilliSpot-Max-Down-Octets', ':=', '62914560'),
(610, 'jagdish_salun', 'ChilliSpot-Max-Up-Octets', ':=', '1048576'),
(611, 'jagdish_salun', 'Session-Timeout', ':=', '626400'),
(612, 'jalgad_balramdhami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(613, 'jalgad_balramdhami', 'Session-Timeout', ':=', '31104000'),
(614, 'jalgad_jashamadhami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(615, 'jalgad_jashamadhami', 'ChilliSpot-Max-Total-Octets', ':=', '5495586816'),
(616, 'jalgad_jashamadhami', 'ChilliSpot-Max-Down-Octets', ':=', '4940890112'),
(617, 'jalgad_jashamadhami', 'ChilliSpot-Max-Up-Octets', ':=', '554696704'),
(618, 'jalgad_jashamadhami', 'Session-Timeout', ':=', '31122000'),
(619, 'jalgad_lokendrabohara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(620, 'jalgad_lokendrabohara', 'Session-Timeout', ':=', '31104000'),
(621, 'jalgad_ratibhanbohara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(622, 'jalgad_ratibhanbohara', 'ChilliSpot-Max-Total-Octets', ':=', '968884224'),
(623, 'jalgad_ratibhanbohara', 'ChilliSpot-Max-Down-Octets', ':=', '881852416'),
(624, 'jalgad_ratibhanbohara', 'ChilliSpot-Max-Up-Octets', ':=', '85983232'),
(625, 'jalgad_ratibhanbohara', 'Session-Timeout', ':=', '31107600'),
(626, 'janak65', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(627, 'janak65', 'ChilliSpot-Max-Total-Octets', ':=', '34429992960'),
(628, 'janak65', 'ChilliSpot-Max-Down-Octets', ':=', '29736566784'),
(629, 'janak65', 'ChilliSpot-Max-Up-Octets', ':=', '4693426176'),
(630, 'janak65', 'Session-Timeout', ':=', '3409200'),
(631, 'janak80', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(632, 'janak80', 'ChilliSpot-Max-Total-Octets', ':=', '180347731968'),
(633, 'janak80', 'ChilliSpot-Max-Down-Octets', ':=', '170684055552'),
(634, 'janak80', 'ChilliSpot-Max-Up-Octets', ':=', '9663676416'),
(635, 'janak80', 'Session-Timeout', ':=', '5000400'),
(636, 'jayanand17', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(637, 'jayanand17', 'ChilliSpot-Max-Total-Octets', ':=', '290943139840'),
(638, 'jayanand17', 'ChilliSpot-Max-Down-Octets', ':=', '254774607872'),
(639, 'jayanand17', 'ChilliSpot-Max-Up-Octets', ':=', '36169580544'),
(640, 'jayanand17', 'Session-Timeout', ':=', '5097600'),
(641, 'jo_bashanti_darlami', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(642, 'jo_bashanti_darlami', 'ChilliSpot-Max-Total-Octets', ':=', '1713163468800'),
(643, 'jo_bashanti_darlami', 'ChilliSpot-Max-Down-Octets', ':=', '1587691913216'),
(644, 'jo_bashanti_darlami', 'ChilliSpot-Max-Up-Octets', ':=', '125471555584'),
(645, 'jo_bashanti_darlami', 'Session-Timeout', ':=', '7351200'),
(646, 'jo_bhim_madai', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(647, 'jo_bhim_madai', 'ChilliSpot-Max-Total-Octets', ':=', '763526905856'),
(648, 'jo_bhim_madai', 'ChilliSpot-Max-Down-Octets', ':=', '707366223872'),
(649, 'jo_bhim_madai', 'ChilliSpot-Max-Up-Octets', ':=', '56160681984'),
(650, 'jo_bhim_madai', 'Session-Timeout', ':=', '7650000'),
(651, 'jo_bhim_thapa', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(652, 'jo_bhim_thapa', 'ChilliSpot-Max-Total-Octets', ':=', '909869318144'),
(653, 'jo_bhim_thapa', 'ChilliSpot-Max-Down-Octets', ':=', '864256262144'),
(654, 'jo_bhim_thapa', 'ChilliSpot-Max-Up-Octets', ':=', '45614104576'),
(655, 'jo_bhim_thapa', 'Session-Timeout', ':=', '4384800'),
(656, 'jo_bikram_thapa', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(657, 'jo_bikram_thapa', 'ChilliSpot-Max-Total-Octets', ':=', '981217574912'),
(658, 'jo_bikram_thapa', 'ChilliSpot-Max-Down-Octets', ':=', '892379070464'),
(659, 'jo_bikram_thapa', 'ChilliSpot-Max-Up-Octets', ':=', '88838504448'),
(660, 'jo_bikram_thapa', 'Session-Timeout', ':=', '7664400'),
(661, 'jo_binod_madai', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(662, 'jo_binod_madai', 'ChilliSpot-Max-Total-Octets', ':=', '1041468751872'),
(663, 'jo_binod_madai', 'ChilliSpot-Max-Down-Octets', ':=', '972060360704'),
(664, 'jo_binod_madai', 'ChilliSpot-Max-Up-Octets', ':=', '69409439744'),
(665, 'jo_binod_madai', 'Session-Timeout', ':=', '7254000'),
(666, 'jo_dan_madal', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(667, 'jo_dan_madal', 'ChilliSpot-Max-Total-Octets', ':=', '36700160'),
(668, 'jo_dan_madal', 'ChilliSpot-Max-Down-Octets', ':=', '27262976'),
(669, 'jo_dan_madal', 'ChilliSpot-Max-Up-Octets', ':=', '9437184'),
(670, 'jo_dhiraj', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(671, 'jo_dilip', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(672, 'jo_dilip', 'ChilliSpot-Max-Total-Octets', ':=', '499210256384'),
(673, 'jo_dilip', 'ChilliSpot-Max-Down-Octets', ':=', '474991296512'),
(674, 'jo_dilip', 'ChilliSpot-Max-Up-Octets', ':=', '24218959872'),
(675, 'jo_dilip', 'Session-Timeout', ':=', '6836400'),
(676, 'jo_dinash_khadak', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(677, 'jo_dinash_khadak', 'ChilliSpot-Max-Total-Octets', ':=', '1234454970368'),
(678, 'jo_dinash_khadak', 'ChilliSpot-Max-Down-Octets', ':=', '1164965838848'),
(679, 'jo_dinash_khadak', 'ChilliSpot-Max-Up-Octets', ':=', '69489131520'),
(680, 'jo_dinash_khadak', 'Session-Timeout', ':=', '7448400'),
(681, 'jo_dipak_kathayat', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(682, 'jo_dipak_kathayat', 'ChilliSpot-Max-Total-Octets', ':=', '846418935808'),
(683, 'jo_dipak_kathayat', 'ChilliSpot-Max-Down-Octets', ':=', '775196508160'),
(684, 'jo_dipak_kathayat', 'ChilliSpot-Max-Up-Octets', ':=', '71223476224'),
(685, 'jo_dipak_kathayat', 'Session-Timeout', ':=', '7070400'),
(686, 'jo_dipak_raj', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(687, 'jo_dipak_raj', 'ChilliSpot-Max-Total-Octets', ':=', '464289529856'),
(688, 'jo_dipak_raj', 'ChilliSpot-Max-Down-Octets', ':=', '404198785024'),
(689, 'jo_dipak_raj', 'ChilliSpot-Max-Up-Octets', ':=', '60090744832'),
(690, 'jo_dipak_raj', 'Session-Timeout', ':=', '7426800'),
(691, 'jo_hark_kathayat', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(692, 'jo_hark_kathayat', 'ChilliSpot-Max-Total-Octets', ':=', '145105092608'),
(693, 'jo_hark_kathayat', 'ChilliSpot-Max-Down-Octets', ':=', '131237675008'),
(694, 'jo_hark_kathayat', 'ChilliSpot-Max-Up-Octets', ':=', '13867417600'),
(695, 'jo_hark_kathayat', 'Session-Timeout', ':=', '3495600'),
(696, 'jo_indra_shahu', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(697, 'jo_jamuna_bohara', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(698, 'jo_jamuna_bohara', 'ChilliSpot-Max-Total-Octets', ':=', '670127095808'),
(699, 'jo_jamuna_bohara', 'ChilliSpot-Max-Down-Octets', ':=', '597122088960'),
(700, 'jo_jamuna_bohara', 'ChilliSpot-Max-Up-Octets', ':=', '73005006848'),
(701, 'jo_jamuna_bohara', 'Session-Timeout', ':=', '7084800'),
(702, 'jo_jorayal_olt', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(703, 'jo_lal_kawar', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(704, 'jo_lal_kawar', 'ChilliSpot-Max-Total-Octets', ':=', '676058890240'),
(705, 'jo_lal_kawar', 'ChilliSpot-Max-Down-Octets', ':=', '613284839424'),
(706, 'jo_lal_kawar', 'ChilliSpot-Max-Up-Octets', ':=', '62774050816'),
(707, 'jo_lal_kawar', 'Session-Timeout', ':=', '4906800'),
(708, 'jo_lalit_magar', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(709, 'jo_lalit_magar', 'ChilliSpot-Max-Total-Octets', ':=', '1735325122560'),
(710, 'jo_lalit_magar', 'ChilliSpot-Max-Down-Octets', ':=', '1589688401920'),
(711, 'jo_lalit_magar', 'ChilliSpot-Max-Up-Octets', ':=', '145636720640'),
(712, 'jo_lalit_magar', 'Session-Timeout', ':=', '7614000'),
(713, 'jo_lalit_rawal', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(714, 'jo_lalit_rawal', 'ChilliSpot-Max-Total-Octets', ':=', '913960861696'),
(715, 'jo_lalit_rawal', 'ChilliSpot-Max-Down-Octets', ':=', '797406396416'),
(716, 'jo_lalit_rawal', 'ChilliSpot-Max-Up-Octets', ':=', '116554465280'),
(717, 'jo_lalit_rawal', 'Session-Timeout', ':=', '6966000'),
(718, 'jo_lekhraj', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(719, 'jo_lekhraj', 'ChilliSpot-Max-Total-Octets', ':=', '905323741184'),
(720, 'jo_lekhraj', 'ChilliSpot-Max-Down-Octets', ':=', '846143160320'),
(721, 'jo_lekhraj', 'ChilliSpot-Max-Up-Octets', ':=', '59180580864'),
(722, 'jo_lekhraj', 'Session-Timeout', ':=', '6001200'),
(723, 'jo_marichman_kh', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(724, 'jo_marichman_kh', 'ChilliSpot-Max-Total-Octets', ':=', '212330348544'),
(725, 'jo_marichman_kh', 'ChilliSpot-Max-Down-Octets', ':=', '196191715328'),
(726, 'jo_marichman_kh', 'ChilliSpot-Max-Up-Octets', ':=', '16138633216'),
(727, 'jo_marichman_kh', 'Session-Timeout', ':=', '5936400'),
(728, 'jo_maya_soud', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(729, 'jo_maya_soud', 'ChilliSpot-Max-Total-Octets', ':=', '297798729728'),
(730, 'jo_maya_soud', 'ChilliSpot-Max-Down-Octets', ':=', '271368323072'),
(731, 'jo_maya_soud', 'ChilliSpot-Max-Up-Octets', ':=', '26430406656'),
(732, 'jo_maya_soud', 'Session-Timeout', ':=', '4806000'),
(733, 'jo_narendra_malla', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(734, 'jo_narendra_malla', 'ChilliSpot-Max-Total-Octets', ':=', '7960788992'),
(735, 'jo_narendra_malla', 'ChilliSpot-Max-Down-Octets', ':=', '7515144192'),
(736, 'jo_narendra_malla', 'ChilliSpot-Max-Up-Octets', ':=', '445644800'),
(737, 'jo_narendra_malla', 'Session-Timeout', ':=', '2991600'),
(738, 'jo_naumati_bk', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(739, 'jo_naumati_bk', 'ChilliSpot-Max-Total-Octets', ':=', '414695030784'),
(740, 'jo_naumati_bk', 'ChilliSpot-Max-Down-Octets', ':=', '387918594048'),
(741, 'jo_naumati_bk', 'ChilliSpot-Max-Up-Octets', ':=', '26776436736'),
(742, 'jo_naumati_bk', 'Session-Timeout', ':=', '5612400'),
(743, 'jo_pawan_shahu', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(744, 'jo_pawan_shahu', 'ChilliSpot-Max-Total-Octets', ':=', '797201924096'),
(745, 'jo_pawan_shahu', 'ChilliSpot-Max-Down-Octets', ':=', '700806332416'),
(746, 'jo_pawan_shahu', 'ChilliSpot-Max-Up-Octets', ':=', '96396640256'),
(747, 'jo_pawan_shahu', 'Session-Timeout', ':=', '7034400'),
(748, 'jo_police_post', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(749, 'jo_police_post', 'ChilliSpot-Max-Total-Octets', ':=', '1299216072704'),
(750, 'jo_police_post', 'ChilliSpot-Max-Down-Octets', ':=', '1186024390656'),
(751, 'jo_police_post', 'ChilliSpot-Max-Up-Octets', ':=', '113191682048'),
(752, 'jo_police_post', 'Session-Timeout', ':=', '7272000'),
(753, 'jo_prakash_shahu', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(754, 'jo_prakash_shahu', 'ChilliSpot-Max-Total-Octets', ':=', '1500074999808'),
(755, 'jo_prakash_shahu', 'ChilliSpot-Max-Down-Octets', ':=', '1227065655296'),
(756, 'jo_prakash_shahu', 'ChilliSpot-Max-Up-Octets', ':=', '273009344512'),
(757, 'jo_prakash_shahu', 'Session-Timeout', ':=', '7365600'),
(758, 'jo_prakash_tpmagar', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(759, 'jo_prakash_tpmagar', 'ChilliSpot-Max-Total-Octets', ':=', '1408265879552'),
(760, 'jo_prakash_tpmagar', 'ChilliSpot-Max-Down-Octets', ':=', '1331264749568'),
(761, 'jo_prakash_tpmagar', 'ChilliSpot-Max-Up-Octets', ':=', '77001129984'),
(762, 'jo_prakash_tpmagar', 'Session-Timeout', ':=', '6181200'),
(763, 'jo_ramesh_malla', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(764, 'jo_ramesh_malla', 'ChilliSpot-Max-Total-Octets', ':=', '915968884736'),
(765, 'jo_ramesh_malla', 'ChilliSpot-Max-Down-Octets', ':=', '860205613056'),
(766, 'jo_ramesh_malla', 'ChilliSpot-Max-Up-Octets', ':=', '55762223104'),
(767, 'jo_ramesh_malla', 'Session-Timeout', ':=', '6069600'),
(768, 'jo_rb_fancy', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(769, 'jo_rb_fancy', 'ChilliSpot-Max-Total-Octets', ':=', '5787090944'),
(770, 'jo_rb_fancy', 'ChilliSpot-Max-Down-Octets', ':=', '5104467968'),
(771, 'jo_rb_fancy', 'ChilliSpot-Max-Up-Octets', ':=', '682622976'),
(772, 'jo_rb_fancy', 'Session-Timeout', ':=', '2599200'),
(773, 'jo_sharada_chhedal', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(774, 'jo_sharada_chhedal', 'ChilliSpot-Max-Total-Octets', ':=', '1692601942016'),
(775, 'jo_sharada_chhedal', 'ChilliSpot-Max-Down-Octets', ':=', '1538407792640'),
(776, 'jo_sharada_chhedal', 'ChilliSpot-Max-Up-Octets', ':=', '154194149376'),
(777, 'jo_sharada_chhedal', 'Session-Timeout', ':=', '6778800'),
(778, 'jo_sobhan_khadka', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(779, 'jo_sobhan_khadka', 'ChilliSpot-Max-Total-Octets', ':=', '579375988736'),
(780, 'jo_sobhan_khadka', 'ChilliSpot-Max-Down-Octets', ':=', '532278149120'),
(781, 'jo_sobhan_khadka', 'ChilliSpot-Max-Up-Octets', ':=', '47097839616'),
(782, 'jo_sobhan_khadka', 'Session-Timeout', ':=', '7624800'),
(783, 'jo_surendra_kapadyal', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(784, 'jo_surendra_kapadyal', 'ChilliSpot-Max-Total-Octets', ':=', '687920381952'),
(785, 'jo_surendra_kapadyal', 'ChilliSpot-Max-Down-Octets', ':=', '614869237760'),
(786, 'jo_surendra_kapadyal', 'ChilliSpot-Max-Up-Octets', ':=', '73050095616'),
(787, 'jo_surendra_kapadyal', 'Session-Timeout', ':=', '7826400'),
(788, 'jo_swasthya4', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(789, 'jo_swasthya4', 'ChilliSpot-Max-Total-Octets', ':=', '985219989504'),
(790, 'jo_swasthya4', 'ChilliSpot-Max-Down-Octets', ':=', '866183544832'),
(791, 'jo_swasthya4', 'ChilliSpot-Max-Up-Octets', ':=', '119036444672'),
(792, 'jo_swasthya4', 'Session-Timeout', ':=', '7574400'),
(793, 'jog_sharmabk', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(794, 'jog_sharmabk', 'ChilliSpot-Max-Total-Octets', ':=', '50635735040'),
(795, 'jog_sharmabk', 'ChilliSpot-Max-Down-Octets', ':=', '47065333760'),
(796, 'jog_sharmabk', 'ChilliSpot-Max-Up-Octets', ':=', '3571449856'),
(797, 'jog_sharmabk', 'Session-Timeout', ':=', '392400'),
(798, 'jog@bhattasuman', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(799, 'jog@bhattasuman', 'ChilliSpot-Max-Total-Octets', ':=', '73400320'),
(800, 'jog@bhattasuman', 'ChilliSpot-Max-Down-Octets', ':=', '69206016'),
(801, 'jog@bhattasuman', 'ChilliSpot-Max-Up-Octets', ':=', '3145728'),
(802, 'jog@bhawanatamata', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(803, 'jog@birendrabk', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(804, 'jog@birendrabk', 'Session-Timeout', ':=', '31104000'),
(805, 'jog@birendrathapa', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(806, 'jog@birendrathapa', 'ChilliSpot-Max-Total-Octets', ':=', '276078526464'),
(807, 'jog@birendrathapa', 'ChilliSpot-Max-Down-Octets', ':=', '261425725440'),
(808, 'jog@birendrathapa', 'ChilliSpot-Max-Up-Octets', ':=', '14652801024'),
(809, 'jog@birendrathapa', 'Session-Timeout', ':=', '6523200'),
(810, 'jog@indradhant', 'Mikrotik-Rate-Limit', ':=', '76800M/76800M'),
(811, 'jog@indradhant', 'ChilliSpot-Max-Total-Octets', ':=', '12588154880'),
(812, 'jog@indradhant', 'ChilliSpot-Max-Down-Octets', ':=', '9681502208'),
(813, 'jog@indradhant', 'ChilliSpot-Max-Up-Octets', ':=', '2907701248'),
(814, 'jog@indradhant', 'Session-Timeout', ':=', '4060800'),
(815, 'jog@narayankami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(816, 'jog@narayankami', 'ChilliSpot-Max-Total-Octets', ':=', '4710203392'),
(817, 'jog@narayankami', 'ChilliSpot-Max-Down-Octets', ':=', '4347396096'),
(818, 'jog@narayankami', 'ChilliSpot-Max-Up-Octets', ':=', '362807296'),
(819, 'jog@narayankami', 'Session-Timeout', ':=', '31158000'),
(820, 'jog@padamdhami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(821, 'jog@padamdhami', 'Session-Timeout', ':=', '6850800'),
(822, 'jog@prithvibhatta', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(823, 'jog@prithvibhatta', 'ChilliSpot-Max-Total-Octets', ':=', '48407511040'),
(824, 'jog@prithvibhatta', 'ChilliSpot-Max-Down-Octets', ':=', '37953208320'),
(825, 'jog@prithvibhatta', 'ChilliSpot-Max-Up-Octets', ':=', '10454302720'),
(826, 'jog@prithvibhatta', 'Session-Timeout', ':=', '417600'),
(827, 'jog@sanjeeb', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(828, 'jog@saritajoshi', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(829, 'jog@shantidhami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(830, 'jog@shantidhami', 'ChilliSpot-Max-Total-Octets', ':=', '9139388416'),
(831, 'jog@shantidhami', 'ChilliSpot-Max-Down-Octets', ':=', '7303331840'),
(832, 'jog@shantidhami', 'ChilliSpot-Max-Up-Octets', ':=', '1835008000'),
(833, 'jog@shantidhami', 'Session-Timeout', ':=', '31399200'),
(834, 'joj_ganeshchand', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(835, 'joj_ganeshchand', 'ChilliSpot-Max-Total-Octets', ':=', '10525605888'),
(836, 'joj_ganeshchand', 'ChilliSpot-Max-Down-Octets', ':=', '9978249216'),
(837, 'joj_ganeshchand', 'ChilliSpot-Max-Up-Octets', ':=', '547356672'),
(838, 'joj_ganeshchand', 'Session-Timeout', ':=', '295200'),
(839, 'joj_jaymahara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(840, 'joj_jaymahara', 'ChilliSpot-Max-Total-Octets', ':=', '21749563392'),
(841, 'joj_jaymahara', 'ChilliSpot-Max-Down-Octets', ':=', '19279118336'),
(842, 'joj_jaymahara', 'ChilliSpot-Max-Up-Octets', ':=', '2470445056'),
(843, 'joj_jaymahara', 'Session-Timeout', ':=', '298800'),
(844, 'joj_manojbk', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(845, 'joj_manojbk', 'ChilliSpot-Max-Total-Octets', ':=', '94036295680'),
(846, 'joj_manojbk', 'ChilliSpot-Max-Down-Octets', ':=', '85389737984'),
(847, 'joj_manojbk', 'ChilliSpot-Max-Up-Octets', ':=', '8646557696'),
(848, 'joj_manojbk', 'Session-Timeout', ':=', '342000'),
(849, 'joj@tarakathayat', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(850, 'kalawati693', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(851, 'kalawati693', 'ChilliSpot-Max-Total-Octets', ':=', '99160686592'),
(852, 'kalawati693', 'ChilliSpot-Max-Down-Octets', ':=', '92704604160'),
(853, 'kalawati693', 'ChilliSpot-Max-Up-Octets', ':=', '6456082432'),
(854, 'kalawati693', 'Session-Timeout', ':=', '3182400'),
(855, 'kamala72', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(856, 'kamala72', 'ChilliSpot-Max-Total-Octets', ':=', '71252836352'),
(857, 'kamala72', 'ChilliSpot-Max-Down-Octets', ':=', '63538462720'),
(858, 'kamala72', 'ChilliSpot-Max-Up-Octets', ':=', '7714373632'),
(859, 'kamala72', 'Session-Timeout', ':=', '2718000'),
(860, 'karan204', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(861, 'karan204', 'ChilliSpot-Max-Total-Octets', ':=', '1064721973248'),
(862, 'karan204', 'ChilliSpot-Max-Down-Octets', ':=', '978514345984'),
(863, 'karan204', 'ChilliSpot-Max-Up-Octets', ':=', '86208675840'),
(864, 'karan204', 'Session-Timeout', ':=', '7401600'),
(865, 'karan337', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(866, 'karan337', 'ChilliSpot-Max-Total-Octets', ':=', '5110759424'),
(867, 'karan337', 'ChilliSpot-Max-Down-Octets', ':=', '4849664000'),
(868, 'karan337', 'ChilliSpot-Max-Up-Octets', ':=', '260046848'),
(869, 'karan337', 'Session-Timeout', ':=', '31125600'),
(870, 'karan97', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(871, 'karan97', 'ChilliSpot-Max-Total-Octets', ':=', '865823883264'),
(872, 'karan97', 'ChilliSpot-Max-Down-Octets', ':=', '795025080320'),
(873, 'karan97', 'ChilliSpot-Max-Up-Octets', ':=', '70798802944'),
(874, 'karan97', 'Session-Timeout', ':=', '7833600'),
(875, 'katal_maheshpandey', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(876, 'katal_maheshpandey', 'ChilliSpot-Max-Total-Octets', ':=', '6550454272'),
(877, 'katal_maheshpandey', 'ChilliSpot-Max-Down-Octets', ':=', '4086300672'),
(878, 'katal_maheshpandey', 'ChilliSpot-Max-Up-Octets', ':=', '2464153600'),
(879, 'katal_maheshpandey', 'Session-Timeout', ':=', '31244400');
INSERT INTO `radreply` (`id`, `username`, `attribute`, `op`, `value`) VALUES
(880, 'kdkbahadur76', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(881, 'kdkbahadur76', 'ChilliSpot-Max-Total-Octets', ':=', '783935340544'),
(882, 'kdkbahadur76', 'ChilliSpot-Max-Down-Octets', ':=', '726833037312'),
(883, 'kdkbahadur76', 'ChilliSpot-Max-Up-Octets', ':=', '57102303232'),
(884, 'kdkbahadur76', 'Session-Timeout', ':=', '5644800'),
(885, 'khadak713', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(886, 'khadak713', 'ChilliSpot-Max-Total-Octets', ':=', '585028861952'),
(887, 'khadak713', 'ChilliSpot-Max-Down-Octets', ':=', '539001618432'),
(888, 'khadak713', 'ChilliSpot-Max-Up-Octets', ':=', '46026194944'),
(889, 'khadak713', 'Session-Timeout', ':=', '6433200'),
(890, 'khajurani_ganeshbist', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(891, 'khajurani_ganeshbist', 'ChilliSpot-Max-Total-Octets', ':=', '1048576'),
(892, 'khajurani_ganeshbist', 'ChilliSpot-Max-Down-Octets', ':=', '1048576'),
(893, 'khajurani_keshab', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(894, 'khajurani_keshab', 'Session-Timeout', ':=', '14400'),
(895, 'khajurani_lalibist', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(896, 'khajurani_ram', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(897, 'khajurani_ram', 'ChilliSpot-Max-Total-Octets', ':=', '10485760'),
(898, 'khajurani_ram', 'ChilliSpot-Max-Down-Octets', ':=', '10485760'),
(899, 'khajurani_ram', 'ChilliSpot-Max-Up-Octets', ':=', '1048576'),
(900, 'khajurani_ram', 'Session-Timeout', ':=', '169200'),
(901, 'khajurani_sabinbudha', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(902, 'khajurani_sabinbudha', 'ChilliSpot-Max-Total-Octets', ':=', '77594624'),
(903, 'khajurani_sabinbudha', 'ChilliSpot-Max-Down-Octets', ':=', '75497472'),
(904, 'khajurani_sabinbudha', 'ChilliSpot-Max-Up-Octets', ':=', '1048576'),
(905, 'kumarharishb_gaibd', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(906, 'kumarharishb_gaibd', 'ChilliSpot-Max-Total-Octets', ':=', '316784246784'),
(907, 'kumarharishb_gaibd', 'ChilliSpot-Max-Down-Octets', ':=', '275915997184'),
(908, 'kumarharishb_gaibd', 'ChilliSpot-Max-Up-Octets', ':=', '40867201024'),
(909, 'kumarharishb_gaibd', 'Session-Timeout', ':=', '6037200'),
(910, 'lal82', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(911, 'lal82', 'ChilliSpot-Max-Total-Octets', ':=', '895290966016'),
(912, 'lal82', 'ChilliSpot-Max-Down-Octets', ':=', '832009404416'),
(913, 'lal82', 'ChilliSpot-Max-Up-Octets', ':=', '63280513024'),
(914, 'lal82', 'Session-Timeout', ':=', '6804000'),
(915, 'laxman56', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(916, 'laxman56', 'ChilliSpot-Max-Total-Octets', ':=', '991814483968'),
(917, 'laxman56', 'ChilliSpot-Max-Down-Octets', ':=', '900708958208'),
(918, 'laxman56', 'ChilliSpot-Max-Up-Octets', ':=', '91105525760'),
(919, 'laxman56', 'Session-Timeout', ':=', '5446800'),
(920, 'laxman83', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(921, 'laxman83', 'ChilliSpot-Max-Total-Octets', ':=', '745607790592'),
(922, 'laxman83', 'ChilliSpot-Max-Down-Octets', ':=', '668390653952'),
(923, 'laxman83', 'ChilliSpot-Max-Up-Octets', ':=', '77216088064'),
(924, 'laxman83', 'Session-Timeout', ':=', '8132400'),
(925, 'laxmibhat_joj', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(926, 'laxmibhat_joj', 'ChilliSpot-Max-Total-Octets', ':=', '25328353280'),
(927, 'laxmibhat_joj', 'ChilliSpot-Max-Down-Octets', ':=', '20752367616'),
(928, 'laxmibhat_joj', 'ChilliSpot-Max-Up-Octets', ':=', '4575985664'),
(929, 'laxmibhat_joj', 'Session-Timeout', ':=', '9478800'),
(930, 'lila95', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(931, 'lila95', 'Session-Timeout', ':=', '3024000'),
(932, 'lokbist_joj', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(933, 'lokbist_joj', 'Session-Timeout', ':=', '9165600'),
(934, 'madhu630', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(935, 'madhu630', 'ChilliSpot-Max-Total-Octets', ':=', '16780361728'),
(936, 'madhu630', 'ChilliSpot-Max-Down-Octets', ':=', '15774777344'),
(937, 'madhu630', 'ChilliSpot-Max-Up-Octets', ':=', '1004535808'),
(938, 'madhu630', 'Session-Timeout', ':=', '3020400'),
(939, 'mahadev09', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(940, 'mahadev09', 'ChilliSpot-Max-Total-Octets', ':=', '1820629925888'),
(941, 'mahadev09', 'ChilliSpot-Max-Down-Octets', ':=', '1678700969984'),
(942, 'mahadev09', 'ChilliSpot-Max-Up-Octets', ':=', '141928955904'),
(943, 'mahadev09', 'Session-Timeout', ':=', '7761600'),
(944, 'manbahadur46', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(945, 'manbahadur46', 'ChilliSpot-Max-Total-Octets', ':=', '8951693312'),
(946, 'manbahadur46', 'ChilliSpot-Max-Down-Octets', ':=', '8035237888'),
(947, 'manbahadur46', 'ChilliSpot-Max-Up-Octets', ':=', '916455424'),
(948, 'manbahadur46', 'Session-Timeout', ':=', '3042000'),
(949, 'mangala656', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(950, 'mangala656', 'ChilliSpot-Max-Total-Octets', ':=', '90469040128'),
(951, 'mangala656', 'ChilliSpot-Max-Down-Octets', ':=', '82709577728'),
(952, 'mangala656', 'ChilliSpot-Max-Up-Octets', ':=', '7760510976'),
(953, 'mangala656', 'Session-Timeout', ':=', '482400'),
(954, 'manju803', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(955, 'manju803', 'ChilliSpot-Max-Total-Octets', ':=', '247009902592'),
(956, 'manju803', 'ChilliSpot-Max-Down-Octets', ':=', '225450131456'),
(957, 'manju803', 'ChilliSpot-Max-Up-Octets', ':=', '21560819712'),
(958, 'manju803', 'Session-Timeout', ':=', '4320000'),
(959, 'manoj32', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(960, 'manoj32', 'ChilliSpot-Max-Total-Octets', ':=', '656028991488'),
(961, 'manoj32', 'ChilliSpot-Max-Down-Octets', ':=', '607462096896'),
(962, 'manoj32', 'ChilliSpot-Max-Up-Octets', ':=', '48566894592'),
(963, 'manoj32', 'Session-Timeout', ':=', '5922000'),
(964, 'maya09', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(965, 'maya09', 'ChilliSpot-Max-Total-Octets', ':=', '1012971601920'),
(966, 'maya09', 'ChilliSpot-Max-Down-Octets', ':=', '933152948224'),
(967, 'maya09', 'ChilliSpot-Max-Up-Octets', ':=', '79818653696'),
(968, 'maya09', 'Session-Timeout', ':=', '8218800'),
(969, 'mina602', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(970, 'mina602', 'ChilliSpot-Max-Total-Octets', ':=', '38376833024'),
(971, 'mina602', 'ChilliSpot-Max-Down-Octets', ':=', '36250320896'),
(972, 'mina602', 'ChilliSpot-Max-Up-Octets', ':=', '2126512128'),
(973, 'mina602', 'Session-Timeout', ':=', '3117600'),
(974, 'nandkishor10', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(975, 'nandkishor10', 'Session-Timeout', ':=', '4219200'),
(976, 'narendra150', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(977, 'narendra150', 'ChilliSpot-Max-Total-Octets', ':=', '30432821248'),
(978, 'narendra150', 'ChilliSpot-Max-Down-Octets', ':=', '29348593664'),
(979, 'narendra150', 'ChilliSpot-Max-Up-Octets', ':=', '1085276160'),
(980, 'narendra150', 'Session-Timeout', ':=', '2772000'),
(981, 'naresh76', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(982, 'naresh76', 'ChilliSpot-Max-Total-Octets', ':=', '847783133184'),
(983, 'naresh76', 'ChilliSpot-Max-Down-Octets', ':=', '779508252672'),
(984, 'naresh76', 'ChilliSpot-Max-Up-Octets', ':=', '68274880512'),
(985, 'naresh76', 'Session-Timeout', ':=', '6886800'),
(986, 'nilkantha31', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(987, 'nilkantha31', 'ChilliSpot-Max-Total-Octets', ':=', '7989100544'),
(988, 'nilkantha31', 'ChilliSpot-Max-Down-Octets', ':=', '6985613312'),
(989, 'nilkantha31', 'ChilliSpot-Max-Up-Octets', ':=', '1002438656'),
(990, 'nilkantha31', 'Session-Timeout', ':=', '3027600'),
(991, 'nirmala19', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(992, 'nirmala19', 'ChilliSpot-Max-Total-Octets', ':=', '599585193984'),
(993, 'nirmala19', 'ChilliSpot-Max-Down-Octets', ':=', '521489350656'),
(994, 'nirmala19', 'ChilliSpot-Max-Up-Octets', ':=', '78095843328'),
(995, 'nirmala19', 'Session-Timeout', ':=', '5083200'),
(996, 'office@sudurlink.com.np', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(997, 'office@sudurlink.com.np', 'ChilliSpot-Max-Total-Octets', ':=', '4194304'),
(998, 'office@sudurlink.com.np', 'ChilliSpot-Max-Down-Octets', ':=', '3145728'),
(999, 'office@sudurlink.com.np', 'ChilliSpot-Max-Up-Octets', ':=', '1048576'),
(1000, 'office@sudurlink.com.np', 'Session-Timeout', ':=', '12362400'),
(1001, 'pa_ammarbist', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1002, 'pa_ammarbist', 'ChilliSpot-Max-Total-Octets', ':=', '12098469888'),
(1003, 'pa_ammarbist', 'ChilliSpot-Max-Down-Octets', ':=', '10832838656'),
(1004, 'pa_ammarbist', 'ChilliSpot-Max-Up-Octets', ':=', '1266679808'),
(1005, 'pa_ammarbist', 'Session-Timeout', ':=', '446400'),
(1006, 'pa_policeward9', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1007, 'pa_policeward9', 'ChilliSpot-Max-Total-Octets', ':=', '56623104'),
(1008, 'pa_policeward9', 'ChilliSpot-Max-Down-Octets', ':=', '54525952'),
(1009, 'pa_policeward9', 'ChilliSpot-Max-Up-Octets', ':=', '2097152'),
(1010, 'padam15', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1011, 'padam15', 'ChilliSpot-Max-Total-Octets', ':=', '2119172096'),
(1012, 'padam15', 'ChilliSpot-Max-Down-Octets', ':=', '1880096768'),
(1013, 'padam15', 'ChilliSpot-Max-Up-Octets', ':=', '239075328'),
(1014, 'padam15', 'Session-Timeout', ':=', '4608000'),
(1015, 'parmanand498', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1016, 'parmanand498', 'ChilliSpot-Max-Total-Octets', ':=', '13504610304'),
(1017, 'parmanand498', 'ChilliSpot-Max-Down-Octets', ':=', '12338593792'),
(1018, 'parmanand498', 'ChilliSpot-Max-Up-Octets', ':=', '1166016512'),
(1019, 'parmanand498', 'Session-Timeout', ':=', '31266000'),
(1020, 'pirilal412', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1021, 'pirilal412', 'ChilliSpot-Max-Total-Octets', ':=', '77594624'),
(1022, 'pirilal412', 'ChilliSpot-Max-Down-Octets', ':=', '75497472'),
(1023, 'pirilal412', 'ChilliSpot-Max-Up-Octets', ':=', '2097152'),
(1024, 'police18', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1025, 'police18', 'ChilliSpot-Max-Total-Octets', ':=', '1334425157632'),
(1026, 'police18', 'ChilliSpot-Max-Down-Octets', ':=', '1156839374848'),
(1027, 'police18', 'ChilliSpot-Max-Up-Octets', ':=', '177585782784'),
(1028, 'police18', 'Session-Timeout', ':=', '7383600'),
(1029, 'prajapati74', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1030, 'prajapati74', 'ChilliSpot-Max-Total-Octets', ':=', '668335079424'),
(1031, 'prajapati74', 'ChilliSpot-Max-Down-Octets', ':=', '595791446016'),
(1032, 'prajapati74', 'ChilliSpot-Max-Up-Octets', ':=', '72543633408'),
(1033, 'prajapati74', 'Session-Timeout', ':=', '6991200'),
(1034, 'prakash12', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1035, 'prakash12', 'ChilliSpot-Max-Total-Octets', ':=', '1144346640384'),
(1036, 'prakash12', 'ChilliSpot-Max-Down-Octets', ':=', '1045395668992'),
(1037, 'prakash12', 'ChilliSpot-Max-Up-Octets', ':=', '98950971392'),
(1038, 'prakash12', 'Session-Timeout', ':=', '5446800'),
(1039, 'prem43', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1040, 'prem43', 'ChilliSpot-Max-Total-Octets', ':=', '13080985600'),
(1041, 'prem43', 'ChilliSpot-Max-Down-Octets', ':=', '12323913728'),
(1042, 'prem43', 'ChilliSpot-Max-Up-Octets', ':=', '757071872'),
(1043, 'prem43', 'Session-Timeout', ':=', '82800'),
(1044, 'prem77', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1045, 'prem77', 'ChilliSpot-Max-Total-Octets', ':=', '540865986560'),
(1046, 'prem77', 'ChilliSpot-Max-Down-Octets', ':=', '511928434688'),
(1047, 'prem77', 'ChilliSpot-Max-Up-Octets', ':=', '28937551872'),
(1048, 'prem77', 'Session-Timeout', ':=', '7045200'),
(1049, 'prembhat_jal', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1050, 'prembhat_jal', 'ChilliSpot-Max-Total-Octets', ':=', '3207830962176'),
(1051, 'prembhat_jal', 'ChilliSpot-Max-Down-Octets', ':=', '2709336883200'),
(1052, 'prembhat_jal', 'ChilliSpot-Max-Up-Octets', ':=', '498493030400'),
(1053, 'prembhat_jal', 'Session-Timeout', ':=', '46173600'),
(1054, 'pujabohara_salun', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1055, 'pusparaj598', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1056, 'pusparaj598', 'ChilliSpot-Max-Total-Octets', ':=', '54410608640'),
(1057, 'pusparaj598', 'ChilliSpot-Max-Down-Octets', ':=', '49908023296'),
(1058, 'pusparaj598', 'ChilliSpot-Max-Up-Octets', ':=', '4502585344'),
(1059, 'pusparaj598', 'Session-Timeout', ':=', '31219200'),
(1060, 'radhika_sal', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1061, 'radhika_sal', 'Session-Timeout', ':=', '583200'),
(1062, 'raj77', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1063, 'raj77', 'ChilliSpot-Max-Total-Octets', ':=', '1065892184064'),
(1064, 'raj77', 'ChilliSpot-Max-Down-Octets', ':=', '989905027072'),
(1065, 'raj77', 'ChilliSpot-Max-Up-Octets', ':=', '75987156992'),
(1066, 'raj77', 'Session-Timeout', ':=', '6681600'),
(1067, 'rajbista_tudela', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1068, 'rajbista_tudela', 'Session-Timeout', ':=', '349200'),
(1069, 'ram09', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1070, 'ram09', 'ChilliSpot-Max-Total-Octets', ':=', '480478494720'),
(1071, 'ram09', 'ChilliSpot-Max-Down-Octets', ':=', '447935938560'),
(1072, 'ram09', 'ChilliSpot-Max-Up-Octets', ':=', '32542556160'),
(1073, 'ram09', 'Session-Timeout', ':=', '5227200'),
(1074, 'ram416', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1075, 'ram416', 'ChilliSpot-Max-Total-Octets', ':=', '42561699840'),
(1076, 'ram416', 'ChilliSpot-Max-Down-Octets', ':=', '37847302144'),
(1077, 'ram416', 'ChilliSpot-Max-Up-Octets', ':=', '4714397696'),
(1078, 'ram416', 'Session-Timeout', ':=', '82800'),
(1079, 'ramchandra_jog', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1080, 'ramkunjeda_tudela', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1081, 'ramkunjeda_tudela', 'ChilliSpot-Max-Total-Octets', ':=', '1048576'),
(1082, 'ramkunjeda_tudela', 'ChilliSpot-Max-Down-Octets', ':=', '184549376'),
(1083, 'ramkunjeda_tudela', 'ChilliSpot-Max-Up-Octets', ':=', '1048576'),
(1084, 'ramkunjeda_tudela', 'Session-Timeout', ':=', '471600'),
(1085, 'rohit028', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1086, 'rohit028', 'ChilliSpot-Max-Total-Octets', ':=', '1300233191424'),
(1087, 'rohit028', 'ChilliSpot-Max-Down-Octets', ':=', '1194703454208'),
(1088, 'rohit028', 'ChilliSpot-Max-Up-Octets', ':=', '105528688640'),
(1089, 'rohit028', 'Session-Timeout', ':=', '7239600'),
(1090, 'sagar949', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1091, 'sagar949', 'ChilliSpot-Max-Total-Octets', ':=', '563483770880'),
(1092, 'sagar949', 'ChilliSpot-Max-Down-Octets', ':=', '510726766592'),
(1093, 'sagar949', 'ChilliSpot-Max-Up-Octets', ':=', '52757004288'),
(1094, 'sagar949', 'Session-Timeout', ':=', '5054400'),
(1095, 'salghadi_basanti', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1096, 'salghadi_basanti', 'ChilliSpot-Max-Total-Octets', ':=', '1048576'),
(1097, 'salghadi_basanti', 'ChilliSpot-Max-Up-Octets', ':=', '1048576'),
(1098, 'salghadi_chandrabhusan', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1099, 'salghadi_manibist', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1100, 'salghadi_manibist', 'Session-Timeout', ':=', '31104000'),
(1101, 'salghadi_prakash', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1102, 'salghadi_sherkunwar', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1103, 'salghadi_sherkunwar', 'Session-Timeout', ':=', '82800'),
(1104, 'salghadi_yogesh', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1105, 'salun_dankathayet', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1106, 'salun_shrijanajoshi', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1107, 'salun_shrijanajoshi', 'Session-Timeout', ':=', '248400'),
(1108, 'santosh982', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1109, 'santosh982', 'ChilliSpot-Max-Total-Octets', ':=', '639797035008'),
(1110, 'santosh982', 'ChilliSpot-Max-Down-Octets', ':=', '584553857024'),
(1111, 'santosh982', 'ChilliSpot-Max-Up-Octets', ':=', '55242129408'),
(1112, 'santosh982', 'Session-Timeout', ':=', '6573600'),
(1113, 'sarada34', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1114, 'sarada34', 'ChilliSpot-Max-Total-Octets', ':=', '153082658816'),
(1115, 'sarada34', 'ChilliSpot-Max-Down-Octets', ':=', '140252282880'),
(1116, 'sarada34', 'ChilliSpot-Max-Up-Octets', ':=', '12830375936'),
(1117, 'sarada34', 'Session-Timeout', ':=', '4096800'),
(1118, 'sbss290', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1119, 'shankar_joj', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1120, 'shankar_joj', 'ChilliSpot-Max-Total-Octets', ':=', '3193962496'),
(1121, 'shankar_joj', 'ChilliSpot-Max-Down-Octets', ':=', '2774532096'),
(1122, 'shankar_joj', 'ChilliSpot-Max-Up-Octets', ':=', '419430400'),
(1123, 'shankar_joj', 'Session-Timeout', ':=', '6822000'),
(1124, 'shankar977', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1125, 'shankar977', 'ChilliSpot-Max-Total-Octets', ':=', '30689722368'),
(1126, 'shankar977', 'ChilliSpot-Max-Down-Octets', ':=', '25508708352'),
(1127, 'shankar977', 'ChilliSpot-Max-Up-Octets', ':=', '5181014016'),
(1128, 'shankar977', 'Session-Timeout', ':=', '2822400'),
(1129, 'sher25', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1130, 'sher25', 'ChilliSpot-Max-Total-Octets', ':=', '968394539008'),
(1131, 'sher25', 'ChilliSpot-Max-Down-Octets', ':=', '888296964096'),
(1132, 'sher25', 'ChilliSpot-Max-Up-Octets', ':=', '80096526336'),
(1133, 'sher25', 'Session-Timeout', ':=', '6912000'),
(1134, 'siddanathcoop_pa10', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1135, 'siddanathcoop_pa10', 'ChilliSpot-Max-Total-Octets', ':=', '979369984'),
(1136, 'siddanathcoop_pa10', 'ChilliSpot-Max-Down-Octets', ':=', '831520768'),
(1137, 'siddanathcoop_pa10', 'ChilliSpot-Max-Up-Octets', ':=', '146800640'),
(1138, 'siddanathcoop_pa10', 'Session-Timeout', ':=', '6566400'),
(1139, 'slvt_birendra', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1140, 'slvt_birendra', 'Session-Timeout', ':=', '31104000'),
(1141, 'slvt_dharma', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1142, 'slvt_dharma', 'Session-Timeout', ':=', '31104000'),
(1143, 'slvt_dineshdhami', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1144, 'slvt_dineshdhami', 'ChilliSpot-Max-Total-Octets', ':=', '13320060928'),
(1145, 'slvt_dineshdhami', 'ChilliSpot-Max-Down-Octets', ':=', '12657360896'),
(1146, 'slvt_dineshdhami', 'ChilliSpot-Max-Up-Octets', ':=', '662700032'),
(1147, 'slvt_dineshdhami', 'Session-Timeout', ':=', '31262400'),
(1148, 'slvt_kamalgurung', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1149, 'slvt_kamalgurung', 'ChilliSpot-Max-Total-Octets', ':=', '7841251328'),
(1150, 'slvt_kamalgurung', 'ChilliSpot-Max-Down-Octets', ':=', '6868172800'),
(1151, 'slvt_kamalgurung', 'ChilliSpot-Max-Up-Octets', ':=', '973078528'),
(1152, 'slvt_kamalgurung', 'Session-Timeout', ':=', '31240800'),
(1153, 'slvt_madhabbohara', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1154, 'slvt_madhabbohara', 'Session-Timeout', ':=', '31104000'),
(1155, 'sudurkhabar', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1156, 'sunil049', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1157, 'suniltikhangari_gaibd', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1158, 'tank96', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1159, 'tank96', 'ChilliSpot-Max-Total-Octets', ':=', '456521678848'),
(1160, 'tank96', 'ChilliSpot-Max-Down-Octets', ':=', '425995534336'),
(1161, 'tank96', 'ChilliSpot-Max-Up-Octets', ':=', '30526144512'),
(1162, 'tank96', 'Session-Timeout', ':=', '6746400'),
(1163, 'tejkhatri_salun', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1164, 'tejkhatri_salun', 'Session-Timeout', ':=', '450000'),
(1165, 'tek317', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1166, 'tek317', 'ChilliSpot-Max-Total-Octets', ':=', '400999579648'),
(1167, 'tek317', 'ChilliSpot-Max-Down-Octets', ':=', '364428394496'),
(1168, 'tek317', 'ChilliSpot-Max-Up-Octets', ':=', '36571185152'),
(1169, 'tek317', 'Session-Timeout', ':=', '3027600'),
(1170, 'tikaram21', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1171, 'tikaram21', 'ChilliSpot-Max-Total-Octets', ':=', '226532261888'),
(1172, 'tikaram21', 'ChilliSpot-Max-Down-Octets', ':=', '210299256832'),
(1173, 'tikaram21', 'ChilliSpot-Max-Up-Octets', ':=', '16234053632'),
(1174, 'tikaram21', 'Session-Timeout', ':=', '5209200'),
(1175, 'tilak73', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1176, 'tilak73', 'ChilliSpot-Max-Total-Octets', ':=', '354546614272'),
(1177, 'tilak73', 'ChilliSpot-Max-Down-Octets', ':=', '327347601408'),
(1178, 'tilak73', 'ChilliSpot-Max-Up-Octets', ':=', '27199012864'),
(1179, 'tilak73', 'Session-Timeout', ':=', '5446800'),
(1180, 'uttam_joj', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1181, 'uttam_joj', 'ChilliSpot-Max-Total-Octets', ':=', '9732927520768'),
(1182, 'uttam_joj', 'ChilliSpot-Max-Down-Octets', ':=', '8838411452416'),
(1183, 'uttam_joj', 'ChilliSpot-Max-Up-Octets', ':=', '894516068352'),
(1184, 'uttam_joj', 'Session-Timeout', ':=', '46915200'),
(1185, 'ward10_parshuram', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1186, 'ward10_parshuram', 'ChilliSpot-Max-Total-Octets', ':=', '251670822912'),
(1187, 'ward10_parshuram', 'ChilliSpot-Max-Down-Octets', ':=', '207759605760'),
(1188, 'ward10_parshuram', 'ChilliSpot-Max-Up-Octets', ':=', '43911217152'),
(1189, 'ward10_parshuram', 'Session-Timeout', ':=', '12830400'),
(1190, 'ward676', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1191, 'ward8_ali', 'Mikrotik-Rate-Limit', ':=', '76800M/40960M'),
(1192, 'yub47', 'Mikrotik-Rate-Limit', ':=', '102400M/102400M'),
(1193, 'yub47', 'ChilliSpot-Max-Total-Octets', ':=', '1081661718528'),
(1194, 'yub47', 'ChilliSpot-Max-Down-Octets', ':=', '990127325184'),
(1195, 'yub47', 'ChilliSpot-Max-Up-Octets', ':=', '91534393344'),
(1196, 'yub47', 'Session-Timeout', ':=', '7383600');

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
(70, 'gaibd_prembohara', 'basic', 0),
(71, 'jalgad_lokendrabohara', 'basic', 0),
(72, 'ward8_ali', 'basic', 0);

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
  `new_expiration` datetime DEFAULT NULL,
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
(1, 'INV-20260606-8673', '2026-06-06 19:54:36', 'lal82', 'account', 'Topup - bronze', 10.00, 11.30, 1.30, 13.00, 'topup', '2026-06-06 19:54:36', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-09-04 00:00:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 14:09:36', '2026-06-06 14:09:36'),
(2, 'INV-20260606-8873', '2026-06-06 19:55:32', 'birendra04', 'account', 'Topup - bronze', 10.00, 11.30, 1.30, 13.00, 'topup', '2026-06-06 19:55:32', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-08-05 00:00:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 14:10:32', '2026-06-06 14:10:32'),
(3, 'INV-20260606-5821', '2026-06-06 19:58:29', 'lal82', 'account', 'Topup - bronze', 10.00, 11.30, 1.30, 13.00, 'topup', '2026-06-06 19:58:29', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-10-04 00:00:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 14:13:29', '2026-06-06 14:13:29'),
(4, 'INV-20260606-6420', '2026-06-06 20:24:37', 'lal82', 'account', 'Topup - bronze', 10.00, 11.30, 1.30, 13.00, 'topup', '2026-06-06 20:24:37', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-11-03 00:00:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 14:39:37', '2026-06-06 14:39:37'),
(5, 'INV-20260606-7444', '2026-06-06 20:34:01', 'birendra04', 'account', 'Topup - bronze', 10.00, 11.30, 1.30, 13.00, 'topup', '2026-06-06 20:34:01', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-09-04 00:00:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 14:49:01', '2026-06-06 14:49:01'),
(6, 'INV-20260606-4800', '2026-06-06 20:46:52', NULL, 'reseller1', 'Deposit - Khalti', 1000.00, 1000.00, 0.00, 0.00, 'deposit', '2026-06-06 20:47:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '14', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-06 15:01:52', '2026-06-06 15:02:39'),
(7, 'INV-20260608-3042', '2026-06-08 17:48:15', 'bob', 'reseller1', 'Topup - gold', 35.00, 39.55, 4.55, 13.00, 'topup', '2026-06-08 17:48:15', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2026-07-08 00:00:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-08 12:03:15', '2026-06-08 12:03:15'),
(8, 'INV-20260609-3898', '2026-06-09 01:54:26', 'john', 'UCP', 'Refill Card - prepaid (6YHYCX)', 22.60, 22.60, 0.00, 0.00, 'card', '2026-06-09 01:54:26', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-08 20:09:26', '2026-06-08 20:09:26'),
(9, 'INV-20260609-8538', '2026-06-09 01:59:17', 'john', 'admin', 'Service renewal - gold', 39.55, 39.55, 0.00, 0.00, 'balance', '2026-06-09 01:59:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-08 20:14:17', '2026-06-08 20:14:17'),
(10, 'INV-20260610-8652', '2026-06-10 14:01:07', 'office@sudurlink.com.np', 'admin', 'Topup - SLN125-1MONTH', 1200.00, 1200.00, 0.00, 0.00, 'topup', '2026-06-10 14:01:07', NULL, NULL, NULL, NULL, NULL, 1, NULL, NULL, NULL, '2028-03-04 00:00:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-10 08:16:07', '2026-06-10 08:16:07'),
(11, 'INV-20260610-1218', '2026-06-10 14:04:37', 'office@sudurlink.com.np', 'admin', 'Topup - SLN125-1MONTH', 1200.00, 1200.00, 0.00, 0.00, 'topup', '2026-06-10 14:04:37', NULL, NULL, NULL, NULL, NULL, 1, NULL, NULL, NULL, '2028-04-03 00:00:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, '2026-06-10 08:19:37', '2026-06-10 08:19:37'),
(12, 'INV-20260610-2954', '2026-06-10 14:16:35', 'office@sudurlink.com.np', 'admin', 'Topup - SLN125-1MONTH', 1200.00, 1200.00, 0.00, 0.00, 'topup', '2026-06-10 14:16:35', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2028-05-03 00:00:00', NULL, NULL, NULL, 'Sudurlink Network', 'Mahendranagar', 'Kanchanpur', NULL, 'Nepal', 'SUDURPASCHIM', 'Topup', 1, '2026-06-10 08:31:35', '2026-06-10 08:31:35'),
(13, 'INV-20260610-3983', '2026-06-10 14:22:05', 'office@sudurlink.com.np', 'admin', 'Topup - SLN125-1MONTH', 1200.00, 1200.00, 0.00, 0.00, 'topup', '2026-06-10 14:22:05', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2028-06-02 00:00:00', NULL, NULL, NULL, 'Sudurlink Network', 'Mahendranagar', 'Kanchanpur', NULL, 'Nepal', 'SUDURPASCHIM', 'Topup', 1, '2026-06-10 08:37:05', '2026-06-10 08:37:05'),
(14, 'INV-20260610-4406', '2026-06-10 14:36:34', 'office@sudurlink.com.np', 'admin', 'Topup - SLN125-1MONTH', 1200.00, 1200.00, 0.00, 0.00, 'topup', '2026-06-10 14:36:34', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2028-07-02 00:00:00', NULL, NULL, NULL, 'Sudurlink Network', 'Mahendranagar', 'Kanchanpur', NULL, 'Nepal', 'SUDURPASCHIM', 'Topup', 1, '2026-06-10 08:51:34', '2026-06-10 08:51:34'),
(15, 'INV-20260610-7442', '2026-06-10 14:38:45', 'office@sudurlink.com.np', 'admin', 'Topup - SLN125-1MONTH', 1200.00, 1200.00, 0.00, 0.00, 'topup', '2026-06-10 14:38:45', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2028-08-01 00:00:00', NULL, NULL, NULL, 'Sudurlink Network', 'Mahendranagar', 'Kanchanpur', NULL, 'Nepal', 'SUDURPASCHIM', 'Topup', 1, '2026-06-10 08:53:45', '2026-06-10 08:53:45'),
(16, 'INV-20260610-8349', '2026-06-10 14:58:09', 'office@sudurlink.com.np', 'admin', 'Topup - SLN125-1MONTH', 1200.00, 1200.00, 0.00, 0.00, 'topup', '2026-06-10 14:58:09', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2028-08-31 14:58:09', NULL, NULL, NULL, 'Sudurlink Network', 'Mahendranagar', 'Kanchanpur', NULL, 'Nepal', 'SUDURPASCHIM', 'Topup', 1, '2026-06-10 09:13:09', '2026-06-10 09:13:09'),
(17, 'INV-20260610-9993', '2026-06-10 15:02:54', 'office@sudurlink.com.np', 'admin', 'Topup - SLN125-1MONTH', 1200.00, 1200.00, 0.00, 0.00, 'topup', '2026-06-10 15:02:54', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2028-09-30 15:02:54', NULL, NULL, NULL, 'Sudurlink Network', 'Mahendranagar', 'Kanchanpur', NULL, 'Nepal', 'SUDURPASCHIM', 'Topup', 1, '2026-06-10 09:17:54', '2026-06-10 09:17:54'),
(18, 'INV-20260610-9002', '2026-06-10 15:07:07', 'office@sudurlink.com.np', 'admin', 'Topup - SLN125-1MONTH', 1200.00, 1200.00, 0.00, 0.00, 'topup', '2026-06-10 15:07:07', NULL, NULL, NULL, NULL, NULL, 30, NULL, NULL, NULL, '2028-10-30 15:07:07', NULL, NULL, NULL, 'Sudurlink Network', 'Mahendranagar', 'Kanchanpur', NULL, 'Nepal', 'SUDURPASCHIM', 'Topup', 1, '2026-06-10 09:22:07', '2026-06-10 09:22:07');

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
('Expired', '10.10.7.2', '10.10.7.254', NULL, 'Expired PooL', 'RADIUS', '2026-06-09 18:07:47', '2026-06-09 18:07:47'),
('nt.pppoe', '100.1.60.2', '100.1.61.254', NULL, 'NT PPPoE', 'RADIUS', '2026-06-09 18:07:47', '2026-06-09 18:07:47'),
('pppoe', '10.10.8.2', '10.10.15.254', NULL, 'PPPoE', 'RADIUS', '2026-06-09 18:07:47', '2026-06-09 18:07:47'),
('SN.pppoe', '100.10.60.2', '100.10.61.254', 'Expired', 'SN', 'RADIUS', '2026-06-09 18:07:47', '2026-06-09 18:07:47'),
('SN1.pppoe', '100.11.60.2', '100.11.61.254', 'Expired', NULL, 'RADIUS', '2026-06-09 18:07:47', '2026-06-09 18:07:47');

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
('account', '$2y$10$GzOdANCmjRWE1RS3Y./d3ONVRH59GfkLtvYsc1R5ncveasE/vuqCG', 'Pawan', 'Karki', 'Sudurlink Networks', 'pawankarki420@gmail.com', '9858780364', NULL, 'Mahendranagar', 'Kanchanpur', NULL, 'Nepal', NULL, NULL, 0.00, 'manager-photos/mG1ga3fcRQRpZSdpmqQE8z69qZ7Ckr8TaqD5BFNM.jpg', NULL, 1, 'English', 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 1, 0, 1, 1, 'cash', NULL, '2026-06-09 07:02:04', '2026-06-09 07:08:15', 1, 0),
('admin', '$2y$10$47QC/du4Y.3cgmPcCNH04.6/Q1K1WBWsYGx9bt3cc6plUWS.Tapzu', 'Sujit', 'Thapa', 'Sudurlink Networks', 'admin@radius.local', '9840057977', '9840057977', 'Dodhara Chandani', 'Kanchanpur', '10400', 'Nepal', NULL, '600455578', 0.00, NULL, NULL, 1, 'English', 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 'cash', NULL, '2026-06-06 04:23:37', '2026-06-08 21:10:57', 1, 1),
('arundeuba@sudurlink.com.np', '$2y$10$CiseAcKigUAwUxbNsshgxe4ybd5h0Tvd1cBnKsb40L9Or10vRpMQ2', 'Arun', 'Deuba', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0.00, NULL, NULL, 1, 'English', 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 'cash', NULL, '2026-06-09 18:00:38', '2026-06-09 18:00:38', 1, 0),
('parshuram', '$2y$10$KqlYQ1LU.lOzMNka0MhnleqZ8Qdxyb25rD/wqSMszk6wUUBaGbuLu', 'Dan Bahadur', 'Khadka', NULL, 'dani@gmail.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0.00, NULL, NULL, 1, 'English', 1, 1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 'cash', NULL, '2026-06-09 18:01:42', '2026-06-09 18:01:42', 1, 0);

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
('10.2.0.7', '10.2.0.7', 'Mikrotik', 'M4rm4@s3cur3!2026', NULL, 'Marma Area', 'NULL', 'sujit', '152207', 0, 'wlan1', 'none', '2026-06-09 18:07:47', '2026-06-09 18:07:47'),
('103.134.216.90', '103.134.216.90', 'Mikrotik', 'J0G!r0ut3r#s3cur3', NULL, 'JOG', 'NULL', 'account', '123456890', 0, 'wlan1', 'none', '2026-06-09 18:07:47', '2026-06-09 18:07:47'),
('192.168.100.100', '192.168.100.100', 'Mikrotik', 'J0G!mtk#s3cur3%2026', NULL, 'JOG', 'NULL', 'account', '123456890', 0, 'wlan1', 'none', '2026-06-09 18:07:47', '2026-06-09 18:07:47'),
('Test', '192.168.1.100', 'Mikrotik', 'T3st!n4s#s3cur3', NULL, NULL, NULL, NULL, NULL, 0, 'wlan1', 'none', '2026-06-09 06:16:21', '2026-06-09 06:16:21');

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
('Access list - Mikrotik', 0, 0, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:09:21', '2026-06-09 18:33:18'),
('Access list - StarOS', 0, 0, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:09:21', '2026-06-10 09:34:08'),
('Cable postpaid 1024/768', 0, 2, 12.61, 12.61, 0.00, NULL, NULL, NULL, NULL, NULL, 1049, 786, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 1, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('Cable prepaid 512/256', 0, 0, 8.40, 8.40, 0.00, NULL, NULL, NULL, 1, NULL, 524, 262, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 1, 0, 0, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('Card download limit 128 k', 0, 1, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 131, 131, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, 0, 1, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, '500 MB download traffic', NULL, '2026-06-09 18:09:21', '2026-06-09 18:09:21'),
('Card expiration + download limit', 0, 1, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 524, 131, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('Card expiration limit', 0, 1, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 524, 131, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, '1 hour card', NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('Card online time limit', 0, 1, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 524, 131, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('DC-1704', 0, 0, 150.00, 150.00, 0.00, NULL, NULL, NULL, 1, NULL, 51200, 51200, NULL, NULL, NULL, NULL, NULL, NULL, 8, 'pppoe-darchula', 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 'Darchula PPPoE', NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('DC-1705', 0, 0, 0.00, 0.00, 0.00, NULL, NULL, NULL, 12, NULL, 51200, 51200, NULL, NULL, NULL, NULL, NULL, NULL, 8, 'dhcp-darchula', 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 'Darchula DHCP', NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('Default service', 0, 0, 1.00, 1.00, 0.00, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1048576, 1048576, 1048576, 1048576, 10, 10, 4, NULL, 0, 1, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, 0, NULL, '512', '128', 0, 1, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:09:21', '2026-06-09 18:09:21'),
('Dhcp', 0, 0, 0.00, 0.00, 0.00, NULL, NULL, NULL, 1, NULL, 15974, 31232, NULL, NULL, NULL, NULL, NULL, NULL, 8, 'dhcp', 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('Disabled', 0, 0, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 131, 131, NULL, NULL, NULL, NULL, NULL, NULL, 8, 'Expired', 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('Email', 0, 0, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0, 1, 0, NULL, NULL, NULL, NULL, 2, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, -1, 0, 0, 0, -1, -1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:35:11', '2026-06-09 18:35:11'),
('Exceeded quota', 0, 0, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 131, 131, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('Expired', 0, 0, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 12, 12, NULL, NULL, NULL, NULL, NULL, NULL, 8, 'Expired', 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:09:21', '2026-06-09 18:09:21'),
('Home', 0, 0, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 30720, 30720, NULL, NULL, NULL, NULL, NULL, NULL, 8, 'MTK', 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 1, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('IAS download limit', 0, 1, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 1049, 786, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:09:21', '2026-06-09 18:09:21'),
('IAS expiration limit', 0, 1, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 1049, 786, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:09:21', '2026-06-09 18:09:21'),
('IAS uptime limit', 0, 1, 0.00, 0.00, 0.00, NULL, NULL, NULL, NULL, NULL, 1049, 786, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:09:21', '2026-06-09 18:09:21'),
('Postpaid monthly 1 GB + overquot', 0, 2, 20.17, 20.17, 0.00, NULL, NULL, NULL, 1, NULL, 524, 131, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, 0.84, 0.84, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('Postpaid monthly flat + quotas', 0, 2, 15.00, 15.00, 0.00, 100, NULL, NULL, NULL, NULL, 1049, 786, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 0, 100, NULL, 0, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:09:21', '2026-06-09 18:09:21'),
('Postpaid online time', 0, 2, 0.99, 0.99, 0.00, NULL, NULL, NULL, NULL, NULL, 1049, 786, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, 1, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, 0, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:09:21', '2026-06-09 18:09:21'),
('Prepaid expiration & online time', 0, 0, 1.00, 1.00, 0.00, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, '1', 0, 0, 0, NULL, NULL, NULL, NULL, 3, NULL, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, '1', '1', -1, 0, 0, 0, -1, -1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:35:11', '2026-06-09 18:35:11'),
('Prepaid monthly', 0, 0, 10.00, 10.00, 0.00, NULL, NULL, NULL, 1, NULL, 262, 131, NULL, NULL, NULL, NULL, NULL, NULL, 8, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, 0.10, 0.10, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 1, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-09 18:40:28'),
('SLN125-1MONTH', 1, 0, 1200.00, 1200.00, 0.00, NULL, NULL, NULL, 1, NULL, 102400, 102400, NULL, NULL, NULL, NULL, NULL, NULL, 0, 'nt.pppoe', 1, 0, 0, NULL, NULL, NULL, NULL, 720, 1.00, 1.00, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1, 0, 0, 1, 0, NULL, NULL, NULL, '10.2.0.7,103.134.216.90,192.168.100.100,Test', 'account,admin,arundeuba@sudurlink.com.np,parshuram', NULL, 'Monthly', NULL, '2026-06-09 18:40:28', '2026-06-10 07:52:41'),
('SLN125-1YR', 1, 0, 12000.00, 12000.00, 0.00, NULL, NULL, NULL, 12, NULL, 102400, 102400, NULL, NULL, NULL, NULL, NULL, NULL, 8, 'nt.pppoe', 1, 0, 0, NULL, NULL, NULL, NULL, 8640, 1.00, 1.00, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1, 0, 0, 1, 0, NULL, NULL, NULL, '10.2.0.7,103.134.216.90,192.168.100.100,Test', 'account,admin,arundeuba@sudurlink.com.np,parshuram', NULL, '100Mbps/yearly', NULL, '2026-06-09 18:40:28', '2026-06-10 07:52:55'),
('SLN75-1MONTH', 1, 0, 1000.00, 1000.00, 0.00, NULL, NULL, NULL, 1, NULL, 76800, 40960, NULL, NULL, NULL, NULL, NULL, NULL, 0, 'SN1.pppoe', 1, 0, 0, NULL, NULL, NULL, NULL, 720, 1.00, 1.00, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 1, 0, NULL, NULL, NULL, '10.2.0.7,103.134.216.90,192.168.100.100,Test', 'account,admin,arundeuba@sudurlink.com.np,parshuram', NULL, '1-Months', NULL, '2026-06-09 18:40:28', '2026-06-10 07:53:25'),
('SLN75-1YR', 1, 0, 10000.00, 10000.00, 0.00, NULL, NULL, NULL, 12, NULL, 76800, 40960, 27852800, 27852800, 10485760, 20971520, NULL, NULL, 8, 'pppoe', 1, 0, 0, NULL, NULL, NULL, NULL, 8640, 1.00, 1.00, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 1, 0, NULL, NULL, NULL, '10.2.0.7,103.134.216.90,192.168.100.100,Test', 'account,admin,arundeuba@sudurlink.com.np,parshuram', NULL, '75Mbps/Yearly', NULL, '2026-06-09 18:40:28', '2026-06-10 07:44:17'),
('SN75-12MONTHs', 1, 0, 10000.00, 10000.00, 0.00, NULL, NULL, NULL, 12, NULL, 76800, 76800, NULL, NULL, NULL, NULL, NULL, NULL, 0, 'SN.pppoe', 1, 0, 0, NULL, NULL, NULL, NULL, 23, 1.00, 1.00, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, '10.2.0.7,103.134.216.90,192.168.100.100,Test', 'account,admin,arundeuba@sudurlink.com.np,parshuram', NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-10 07:44:42'),
('SN75-1MONTH', 1, 0, 1000.00, 1000.00, 0.00, NULL, NULL, NULL, 1, NULL, 76800, 76800, NULL, NULL, NULL, NULL, NULL, NULL, 0, 'SN.pppoe', 1, 0, 0, NULL, NULL, NULL, NULL, 720, 1.00, 1.00, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, '10.2.0.7,103.134.216.90,192.168.100.100,Test', 'account,admin,arundeuba@sudurlink.com.np,parshuram', NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-10 07:45:04'),
('SN75-3MONTHs', 1, 0, 2800.00, 2800.00, 0.00, NULL, NULL, NULL, 3, NULL, 76800, 76800, NULL, NULL, NULL, NULL, NULL, NULL, 0, 'SN.pppoe', 1, 0, 0, NULL, NULL, NULL, NULL, 23, 1.00, 1.00, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, '10.2.0.7,103.134.216.90,192.168.100.100,Test', 'account,admin,arundeuba@sudurlink.com.np,parshuram', NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-10 07:46:22'),
('SN75-6MONTHs', 1, 0, 5500.00, 5500.00, 0.00, NULL, NULL, NULL, 6, NULL, 76800, 76800, NULL, NULL, NULL, NULL, NULL, NULL, 0, 'SN.pppoe', 1, 0, 0, NULL, NULL, NULL, NULL, NULL, 1.00, 1.00, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 0, 0, 0, NULL, NULL, NULL, '10.2.0.7,103.134.216.90,192.168.100.100,Test', 'account,admin,arundeuba@sudurlink.com.np,parshuram', NULL, NULL, NULL, '2026-06-09 18:40:28', '2026-06-10 07:46:57');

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
('payment_esewa_enabled', ''),
('payment_esewa_merchant_id', ''),
('payment_esewa_secret_key', ''),
('payment_khalti_enabled', ''),
('payment_khalti_public_key', ''),
('payment_khalti_secret_key', ''),
('payment_paypal_client_id', ''),
('payment_paypal_enabled', ''),
('payment_paypal_mode', ''),
('payment_paypal_secret', ''),
('payment_stripe_enabled', ''),
('payment_stripe_publishable_key', ''),
('payment_stripe_secret_key', ''),
('payment_stripe_webhook_secret', ''),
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
  `expiration` timestamp NULL DEFAULT NULL,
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
('afilal_jal', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-16 18:15:00', NULL, '2025-05-30 00:00:00', 'parshuram', 'Afilal', 'Dhami', NULL, NULL, NULL, '9842256616', 'Dadeldhura', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Activated user', NULL, '30:fb:b8:45:58:5f', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 174948, 158466, 16482, 4654, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_bimala', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-21 18:15:00', NULL, '2026-01-04 00:00:00', 'parshuram', 'Bimala', NULL, NULL, 'tek.dhami121@gmail.com', NULL, '898989898', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '00:55:b1:37:9f:a4', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 910388, 831559, 78830, 1816, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_dandhami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-08-21 18:15:00', NULL, '2025-08-19 00:00:00', 'parshuram', 'Dan bahadur', 'Dhami', NULL, NULL, NULL, NULL, 'Jogbuda', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Activated user payment due by Tek Dhami(9000)\\r\\n\\r\\ntaken by Sanjeeb', NULL, '88:d2:74:b4:0e:80', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 41508, 31474, 10035, 1691, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_dannepali', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-10-01 18:15:00', NULL, '2025-09-28 00:00:00', 'parshuram', 'Dan Bahadur', 'Nepali', NULL, 'at0094840@gmail.com', NULL, '9805796123', 'Dadeldhura', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user', NULL, 'c4:70:0b:a2:22:45', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 16540, 15040, 1500, 901, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_devmahara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-12-26 18:15:00', NULL, '2025-12-26 00:00:00', 'parshuram', 'Dev Bahadur', 'Mahara', NULL, 'tek.dhami121@gmail.com', NULL, '9846686230', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'b0:53:65:4f:45:d8', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 398, 345, 54, 2, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_dhamiramesh', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-10 18:15:00', NULL, '2026-01-05 00:00:00', 'parshuram', 'Ramesh', 'Dhami', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9868274204', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Due 6000/- Tek dhami(05/01/2026)', NULL, '68:4a:ae:16:ed:2e', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_durgass', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-07-02 18:15:00', NULL, '2026-06-03 00:00:00', 'parshuram', 'Durga Secondary School', NULL, 'Durga Secondary School', 'mavidurga2000@gmail.com', NULL, '9841307683', 'Alital 08 Dola Dadeldhura', 'Alital', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'User activated', NULL, NULL, NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 720, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_gobinda', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-08-17 18:15:00', NULL, '2025-08-18 00:00:00', 'parshuram', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '00:6d:61:de:ef:75', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 3163, 2916, 248, 1688, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_harijoshi', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-07-04 18:15:00', NULL, '2026-01-04 00:00:00', 'parshuram', 'Hari', 'Joshi', NULL, 'tek.dhami121@gmail.com', NULL, '99999999', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Due 6000/- Tek dhami(05/01/2026)', NULL, '20:65:8E:5A:CE:C0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 645887, 593858, 52030, 2004, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_janjyoti', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-12-01 18:15:00', NULL, '2025-12-02 00:00:00', 'parshuram', 'Janjyoti Basic', 'School', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user', NULL, 'e4:2d:7b:10:e9:a0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, '0000-11-30', NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 29643, 26321, 3322, 45, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_lalebudha', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-07-04 18:15:00', NULL, '2026-01-04 00:00:00', 'parshuram', 'Lale', 'Budha', NULL, 'ghhnn@gmail.com', NULL, '9843981177', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '04:88:5f:23:7a:1b', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 2078278, 1894760, 183519, 2029, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_manmahara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-08-16 18:15:00', NULL, '2025-12-24 00:00:00', 'parshuram', 'Man Bahadur', 'Mahara', NULL, 'tek.dhami121@gmail.com', NULL, '9868560221', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Change ID\\r\\n\\r\\nRenew payment due by Tek Dhami (3000)', NULL, '54:34:EF:C7:AD:3F', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_mindhami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-08-16 18:15:00', NULL, '2025-06-26 00:00:00', 'parshuram', 'Min Bahadur', 'Dhami', NULL, NULL, NULL, '9749304998', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active user payment due by Tek Dhami(3000)', NULL, 'c4:70:0b:a2:7c:e5', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 127075, 116113, 10962, 1814, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_narendra', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-01 18:15:00', NULL, '2025-06-19 00:00:00', 'parshuram', 'Narendra', 'Mahara', NULL, NULL, NULL, '9848846651', NULL, 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'a0:df:15:59:89:6c', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 760443, 712037, 48406, 1855, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_padambohara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-07-15 18:15:00', NULL, '2026-01-05 00:00:00', 'parshuram', 'Padam', 'Bohara', NULL, 'tek.dhami123@gmail.com', NULL, '9848786168', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'e8:68:19:15:0f:f9', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_prajapati', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-08-16 18:15:00', NULL, '2025-06-19 00:00:00', 'parshuram', 'parjapati', 'Nath', NULL, NULL, NULL, '9848707943', NULL, 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'c4:70:0b:a2:3e:e5', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1510427, 1375432, 134995, 3491, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_prakashdhami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-03-01 18:15:00', NULL, '2026-03-02 00:00:00', 'parshuram', 'Prakash', 'Dhami', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9848686971', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:D4:A5:60:94:00', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 23, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_rajendramadai', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-12-26 18:15:00', NULL, '2025-12-27 00:00:00', 'parshuram', 'Rajendra', 'Madai', NULL, 'tek.dhami121@gmail.com', NULL, '9864600725', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active user', NULL, 'b0:53:65:4b:13:a8', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_ratan', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-07-15 18:15:00', NULL, '2026-01-04 00:00:00', 'parshuram', 'Ratan', NULL, NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9843981177', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '34:6a:c2:81:98:57', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 4, 4, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_roshan', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-07-30 18:15:00', NULL, '2026-02-12 00:00:00', 'parshuram', 'Tek', 'Dhami', NULL, 'tek.dhami121@gmail.com', NULL, '9848786168', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'C4:70:0B:A2:78:7D', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2582, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_sharada', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-07-02 18:15:00', NULL, '2025-06-19 00:00:00', 'parshuram', 'Sharada', 'Kunwar', NULL, 'tek.dhami121@gmail.com', NULL, '9844183759', NULL, 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'c0:bf:c0:dd:98:c9', NULL, 1, 1000.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 2288531, 2048718, 239813, 5033, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_tekkunwar', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-12-26 18:15:00', NULL, '2025-12-27 00:00:00', 'parshuram', 'Tek', 'Kunwar', NULL, 'tek.dhami121@gmail.com', NULL, '9809435494', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'b0:53:65:4c:bb:a9', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ali_tekpandey', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-03-17 18:15:00', NULL, '2025-06-19 00:00:00', 'parshuram', 'Tek Raj', 'Pandey', NULL, 'tek.dhami121@gmail.com', NULL, '9863568752', NULL, 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Topup by Tek 22/10/2025', NULL, '70:79:90:7f:8e:10', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 625853, 583544, 42309, 2597, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('alital_police', '827ccb0eea8a706c4c34a16891f84e7b', 1, 0, '2026-06-13 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Alital police', 'Office', 'Alital police officer', 'stv889894@gmail.com', NULL, '9862480023', 'Gaira', 'Dadaldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '2c:9d:1e:1e:2e:f1', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 750153, 665612, 84541, 1684, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('amar37', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-11 18:15:00', NULL, '2026-03-08 00:00:00', 'support', 'Amar', 'Dhami', 'Sudurlink', 'amardhami@gmail.com', NULL, '9761277637', 'Pa.na.pa.06', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:ad:af', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 619219, 564411, 54808, 1574, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ambika60', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-04-14 18:15:00', NULL, '2026-04-15 00:00:00', 'support', 'Ambika', 'Bohara', 'Sudurlink', 'ambikabohara@gmail.com', NULL, '9862467360', 'Pa.na.pa.07', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:57:0f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 5441, 5151, 290, 862, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ammarbk_tudela', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-06 18:15:00', NULL, '2025-11-07 00:00:00', 'parshuram', 'Ammar', 'BK', NULL, NULL, NULL, '9864314391', 'Salun1 tudela', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '50:6f:77:30:4c:f3', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 107, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('aroshi300', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-05-27 18:15:00', NULL, '2026-05-27 00:00:00', 'support', 'Aroshi', 'Bohara', NULL, 'yubakrokaya5@gmail.com', NULL, '9762049300', 'Katal', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:76:8f', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 10955, 10473, 482, 8658, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('bhagatpur1', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-05-11 18:15:00', NULL, '2026-05-13 00:00:00', 'support', 'Rajendra', 'Dhami', NULL, 'csuluv@gmail.com', NULL, '9848901231', 'Bhagatpur -04 , bhimdatta', 'Kanchanpur', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:ed:10', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 27818, 25892, 1926, 905, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('bhan39', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-05-24 18:15:00', NULL, '2026-03-24 00:00:00', 'support', 'Bhan', 'Tamata', NULL, 'yubakrokaya5@gmail.com', NULL, '9742372439', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:63:6f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 323598, 290883, 32715, 1299, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('bhanbohara_salun', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-03 18:15:00', NULL, '2025-11-04 00:00:00', 'parshuram', 'Bhan Singh', 'Bohara', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user', NULL, '0c:41:e9:b3:c2:08', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 199, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('bhim10', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-06 18:15:00', NULL, '2026-03-28 00:00:00', 'support', 'Bhim Singh', 'Thalal', NULL, 'yubakrokaya5@gmail.com', NULL, '9845470410', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:62:ff', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 323483, 299163, 24320, 1407, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('bhim46', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-09 18:15:00', NULL, '2026-03-28 00:00:00', 'support', 'Bhim Singh', 'Thwal', NULL, 'yubakrokaya5@gmail.com', NULL, '9769404246', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:99:bf', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 284461, 262030, 22431, 1395, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('binod77', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-04-03 18:15:00', NULL, '2026-04-04 00:00:00', 'account', 'Binod', 'Bist', 'Sudurlink', 'binodbist77@gmail.com', NULL, '9864865977', 'Pa.na.pa.07 lamigada', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:57:5F', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 39272, 33379, 5893, 1060, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('binodbohara_gaibd', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-07-10 18:15:00', NULL, '2025-12-13 00:00:00', 'parshuram', 'Binod', 'Bohara', NULL, 'tek.dhami121@gmail.com', NULL, '9805787149', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:d4:a5:60:c6:b0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('birendra04', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-08 18:15:00', NULL, '2026-03-06 00:00:00', 'support', 'Birendra', 'Nath', NULL, 'yubakrokaya5@gmail.com', NULL, '9843537794', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:87:ff', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 194968, 176982, 17985, 1361, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('birendra56', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-05-01 18:15:00', NULL, '2026-05-02 00:00:00', 'support', 'Birendra', 'Bam', NULL, 'yubakrokaya5@gmail.com', NULL, '9869127456', 'Baseni', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:57:6f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 21446, 19204, 2242, 884, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('birendra92', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-05 18:15:00', NULL, '2026-03-06 00:00:00', 'support', 'Birendra', 'Nath', NULL, 'yubakrokaya5@gmail.com', NULL, '9769844692', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:ca:2f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 555371, 511548, 43823, 2218, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('birendra996', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-11 18:15:00', NULL, '2026-05-08 00:00:00', 'support', 'Birendra Singh', 'Jagri', NULL, 'yubakrokaya5@gmail.com', NULL, '9763306996', 'Karali', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:90:df', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 285, 272, 13, 720, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('bisnakhadka_gaibd', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-04-13 18:15:00', NULL, '2025-12-13 00:00:00', 'parshuram', 'Bishna Devi', 'Khadka', NULL, 'tek.dhami121@gmail.com', NULL, '9804620510', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:60:BF', NULL, 1, 1.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 265298, 248663, 16636, 8955, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('boharaambika_gaibd', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-14 18:15:00', NULL, '2025-12-13 00:00:00', 'parshuram', 'Ambika', 'Bohara', NULL, 'boharaambika95@gmail.com', NULL, '9840859637', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:57:af', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 698888, 641180, 57708, 9549, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('boharakaran_salun', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-03 18:15:00', NULL, '2025-11-04 00:00:00', 'parshuram', 'Karan Singh', 'Bohara', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user', NULL, '58:f9:87:96:bd:68', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 0, NULL, 0, 162, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('chetanpujara_ward10', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-08-14 18:15:00', NULL, '2025-08-15 00:00:00', 'parshuram', 'chetan', 'Pujara', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Activated user', NULL, '28:e3:4e:31:25:df', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1911, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('chintan78', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-04-02 18:15:00', NULL, '2026-04-03 00:00:00', 'support', 'Chintan', 'BK', NULL, 'yubakrokaya5@gmail.com', NULL, '9849492178', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:90:ff', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 40, 38, 2, 1083, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('dambar31', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-07 18:15:00', NULL, '2026-03-30 00:00:00', 'support', 'Dambar', 'Chand', NULL, 'yubakrokaya5@gmail.com', NULL, '9848855031', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:57:2f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 693846, 645770, 48076, 1946, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('deepak04', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-12 18:15:00', NULL, '2026-03-11 00:00:00', 'support', 'Deepak', 'Lawad', 'Sudurlink', 'deepaklawad@gmail.com', NULL, '9767460404', 'Pa.na.pa.07  sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:d6:7f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 658255, 601135, 57120, 1633, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('devaki_joj', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-10 18:15:00', NULL, '2025-11-11 00:00:00', 'parshuram', 'Devaki', 'Kunwar', NULL, NULL, NULL, NULL, NULL, 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'f8:48:fd:89:0f:04', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 545, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('dhauli71', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-11 18:15:00', NULL, '2026-03-09 00:00:00', 'support', 'Dhauli devi', 'Singh', NULL, 'rajendra.oli2017@gmail.com', NULL, '9868256571', 'Kuna', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:f1:ff', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 509451, 469923, 39528, 1566, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('dilbohara_vtsl', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-18 18:15:00', NULL, '2026-05-19 00:00:00', 'parshuram', 'dil', 'Bohara', NULL, 'boharadil307@gmail.com', NULL, '9763312974', 'Bhitesal', 'Parshuram', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'New user activated', NULL, '8C:8F:8B:1B:57:FF', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 60, 56, 4, 8640, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('diwakar39', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-27 18:15:00', NULL, '2026-03-27 00:00:00', 'support', 'Diwakar', 'Pandey', 'Sudurlink', 'diwakarpandey@gmail.com', NULL, '9848830839', 'Pa na pa 03', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:99:9f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 392049, 362766, 29282, 1897, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('dola_birhamjali', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-12-26 18:15:00', NULL, '2025-12-27 00:00:00', 'parshuram', 'Bir Bahadur', 'Hamjali', NULL, 'tek.dhami121@gmail.com', NULL, '9868670818', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'b0:53:65:5d:ad:f8', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 103, 93, 10, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('dola_chandrahamjali', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-12-26 18:15:00', NULL, '2025-12-27 00:00:00', 'parshuram', 'Chandra', 'Hamjali', NULL, 'tek.dhami121@gmail.com', NULL, '9847558063', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active user', NULL, 'b0:53:65:3e:14:89', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('dola_chandrathapa', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-11 18:15:00', NULL, '2025-12-27 00:00:00', 'parshuram', 'Chandra Bahadur', 'Thapa', NULL, 'tek.dhami121@gmail.com', NULL, '9841307683', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user. paid 8000/-', NULL, 'b0:53:65:5e:e6:e8', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('dola_dharmendra', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-12-26 18:15:00', NULL, '2025-12-27 00:00:00', 'parshuram', 'Dharmendra', 'Thapa', NULL, 'tek.dhami121@gmail.com', NULL, '9865763591', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user', NULL, 'b0:53:65:5e:27:48', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('dola_priyamagar', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-04-01 18:15:00', NULL, '2026-04-02 00:00:00', 'parshuram', 'priya thapa', 'magar', NULL, 'poojamagar681@gmail.com', NULL, '9828352098', 'Dola8', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:60:EF', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 841, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('dola_tilakmagar', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-03-30 18:15:00', NULL, '2026-03-29 00:00:00', 'parshuram', 'Tilak', 'Magar', NULL, 'yubakrokaya5@gmail.com', NULL, '9867895642', 'Dola', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '78:C6:2B:C2:9F:0A', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 2698, 2549, 149, 8654, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('durabist_tudela', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-08 18:15:00', NULL, '2025-11-09 00:00:00', 'parshuram', 'Dura', 'Bista', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'e4:2d:7b:10:db:10', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 13, 12, 0, 133, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gai_awasthirajendra', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-01-30 18:15:00', NULL, '2025-12-24 00:00:00', 'parshuram', 'Rajendra', 'Awasthi', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9848805952', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:d4:a5:60:91:20', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gai_santoshbohara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-30 18:15:00', NULL, '2025-12-24 00:00:00', 'parshuram', 'Santosh', 'Bohara', NULL, 'tek.dhami121@gmail.com', NULL, '9822658912', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'transfer', NULL, 'e4:2d:7b:10:d9:20', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1451042, 1283151, 167891, 1287, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_asmitakhadka', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-03-31 18:15:00', NULL, '2026-03-30 00:00:00', 'parshuram', 'asmita kumari', 'Khadka', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9822742442', 'Gaibadhe', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '78:C6:2B:34:95:DF', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 26424, 23827, 2597, 8678, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_dammarbhat', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-30 18:15:00', NULL, '2026-01-09 00:00:00', 'parshuram', 'Dambar', 'Bhat', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9865672401', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:d4:a5:60:c5:c0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_deepakdhami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-04-10 18:15:00', NULL, '2026-04-11 00:00:00', 'parshuram', 'deepak bahadur', 'Dhami', NULL, 'deepakdhami2048@gmail.com', NULL, '9761611864', 'Gaibadhe', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, '1Year active plz', NULL, 'BC:3F:8F:1F:06:BE', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 8640, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_dipendradhami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-10-13 18:15:00', NULL, '2026-01-12 00:00:00', 'parshuram', 'Dipendra', 'Dhami', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9704404302', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'b4:d0:a9:3b:af:17', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_dipendrakami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-03-01 18:15:00', NULL, '2026-01-09 00:00:00', 'parshuram', 'Dipendra', 'Kami', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9810740625', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'e0:21:fe:1b:7a:02', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 379026, 346748, 32278, 887, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_ganeshthagunna', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-03-31 18:15:00', NULL, '2026-03-30 00:00:00', 'parshuram', 'ganesh sing', 'Thagunna', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9764216626', 'Gaibadhe', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '78:c6:2b:db:ad:6f', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 12749, 10471, 2278, 8677, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_gopalbohara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-01-11 18:15:00', NULL, '2026-01-12 00:00:00', 'parshuram', 'Gopal', 'Bohara', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9865762864', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '2c:33:41:a2:5e:45', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 23, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_haribhan', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-10-08 18:15:00', NULL, '2026-01-12 00:00:00', 'parshuram', 'Haribhan', 'Bohara', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9805796123', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '04:88:5f:42:c0:ce', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_harkbam', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-12 18:15:00', NULL, '2026-01-09 00:00:00', 'parshuram', 'Hark', 'Bam', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9811668920', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:d4:a5:60:c5:f0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_janjyotimabi', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-05-11 18:15:00', NULL, '2026-01-13 00:00:00', 'parshuram', 'Janjyoti', 'Secondary School', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9863114324', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'e0:21:fe:1b:91:92', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_khadakbohara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-01-18 18:15:00', NULL, '2026-01-25 00:00:00', 'parshuram', 'Khadak', 'Bohara', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9813994513', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'b0:53:65:5c:92:b8', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_khemrajdangi', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-04-27 18:15:00', NULL, '2026-01-13 00:00:00', 'parshuram', 'Khemraj', 'Dangi', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9810659253', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'e4:c0:cc:32:31:14', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 98, 95, 3, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_manmatibohara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-03-09 18:15:00', NULL, '2026-01-13 00:00:00', 'parshuram', 'Manmati', 'Bohara', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9804618407', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '64:F8:8A:3C:D7:9F', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1005229, 927127, 78102, 875, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_minkhadka', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-06 18:15:00', NULL, '2026-01-12 00:00:00', 'parshuram', 'Min', 'Khadka', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9800697657', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:60:FF', NULL, 1, 1.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 883537, 785327, 98210, 9388, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_narbahadur', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-14 18:15:00', NULL, '2026-01-09 00:00:00', 'parshuram', 'Nar Bahadur', 'Dhami', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9748851649', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '1c:18:4a:3b:4c:a2', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1123101, 1013387, 109715, 1817, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_narbohara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-02-20 18:15:00', NULL, '2026-01-02 00:00:00', 'parshuram', 'Nar', 'Bohara', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9848848492', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:d4:a5:60:93:c0', NULL, 1, 0.00, 'SLN75-1YR', NULL, '0000-11-30', NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 17067, 12578, 4490, 281, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_nareshbohara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-01-08 18:15:00', NULL, '2026-01-09 00:00:00', 'parshuram', 'Naresh', 'Bohara', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9769871888', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '44:A1:91:78:9D:52', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 23, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_prembohara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-06-08 18:15:00', NULL, '2026-06-09 00:00:00', 'parshuram', 'prem singh', 'Dhami', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9805785854', 'Gaibd9', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:71:FF', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, 'basic', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 0, 0, 0, 8640, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, '2026-06-10 07:28:39'),
('gaibd_sharadadevi', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-03-30 18:15:00', NULL, '2026-01-13 00:00:00', 'parshuram', 'Sharada Devi', 'Damai', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9845413824', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:d4:a5:60:93:e0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_sushilabist', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-01-11 18:15:00', NULL, '2026-01-12 00:00:00', 'parshuram', 'Sushila', 'Bist', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '988888899', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '2c:33:41:e3:66:78', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 23, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_thagunnaminesh', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-22 18:15:00', NULL, '2026-01-09 00:00:00', 'parshuram', 'Minesh', 'Thagunna', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9813964361', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:57:df', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1488815, 1314295, 174520, 9864, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_tulkhadka', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-06-08 18:15:00', NULL, '2026-06-08 00:00:00', 'parshuram', 'Tul Bahadur', 'Khadka', NULL, 'khadkatilak347@gmail.com', NULL, '9804663317', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user', NULL, '8C:8F:8B:1B:71:EF', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 6221, 5690, 532, 8660, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaibd_ward9', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-07-21 18:15:00', NULL, '2026-01-09 00:00:00', 'parshuram', 'Parshuram', NULL, 'Ward-9', 'sanjeebkhadka.np@gmail.com', NULL, '9809469210', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '2c:33:41:54:06:97', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_bhakta_tpmg', 'ec0e36073b810a23f1dd0dbe790db80b', 1, 0, '2026-06-02 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Bhakta Thapa', 'Magar', NULL, 'stv889894@gmail.com', NULL, '9848740564', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '5c:09:79:3e:33:91', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 531046, 494571, 36475, 1478, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_bhanu_bhakta', '6ed727c61b007f1ceb3ea042a8f40cc4', 1, 0, '2026-06-19 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Bhanubhakta', 'Oli', NULL, 'stv889894@gmail.com', NULL, '9865867156', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '44:6A:2E:D9:98:92', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 877313, 820911, 56402, 1851, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_bhoj_malla', 'caeff0f5755ef1caf1c3757b2cd03a1b', 1, 0, '2026-06-19 18:15:00', NULL, '2026-02-18 00:00:00', 'arundeuba@sudurlink.com.np', 'Bhoj bdr', 'malla', NULL, 'stv889894@gmail.com', NULL, '9848800068', 'gaira', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:f9:87:98:e0:52', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 742200, 697148, 45053, 1928, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_ganesh_basnet', '8c1809c3f7f35a40c9f6d2e9b930384b', 1, 0, '2026-11-16 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', 'ganesh', 'basnet', NULL, 'stv889894@gmail.com', NULL, '9815656595', 'gaira', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '44:95:3b:04:14:f0', NULL, 1, 0.00, 'SN75-6MONTHs', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1541203, 1405653, 135550, 1052, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_gyanu_oli', 'fac47bf902964429919a3427f9b6f385', 1, 0, '2026-06-19 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Gyanu', 'Oli', NULL, 'stv889894@gmail.com', NULL, '9848836845', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '70:79:90:1b:e6:f1', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 563177, 525584, 37593, 1875, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_hament_patali', '827ccb0eea8a706c4c34a16891f84e7b', 1, 0, '2026-07-16 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Hemant', 'Patali', NULL, 'stv889894@gmail.com', NULL, '9818381058', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '04:88:5f:30:c8:95', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_indra_davi', '37c92633199a76230208291bcea2f164', 1, 0, '2026-06-10 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Indra davi', 'Oli', NULL, 'stv889894@gmail.com', NULL, '9848800128', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '04:88:5f:e6:c7:48', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 223207, 200368, 22839, 1597, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_indrabdr_oli', '90e00e8d29279226aa93c7c1c661555f', 1, 0, '2026-06-25 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Indra bahadur', 'Oli', NULL, 'stv889894@gmail.com', NULL, '9868791371', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '40:7d:0f:0b:5b:20', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 484957, 455908, 29049, 1977, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_khagendra_malla', '827ccb0eea8a706c4c34a16891f84e7b', 1, 0, '2026-06-20 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', 'Khagendra', 'Malla', NULL, 'stv889894@gmail.com', NULL, '9865718868', 'Doti jorayal', 'Gaira bajar', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'dc:99:14:9c:30:1f', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 258657, 240279, 18378, 1900, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_manbdr_thapa', '4a4a58a6724e97bc746897daf2b3fb33', 1, 0, '2026-07-08 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Man bahdur', 'Thapa', NULL, 'stv889894@gmail.com', NULL, '9762475291', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '2c:9d:1e:1e:3a:f1', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1764821, 1563613, 201207, 2230, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_police_post', 'ffbaaa198fe5265ef3b3460e63265a09', 1, 0, '2026-07-06 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Gaira police', 'Office', NULL, 'stv889894@gmail.com', NULL, '9863109363', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'd4:4f:67:0d:6e:65', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1532788, 1339640, 193148, 2190, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL);
INSERT INTO `rm_users` (`username`, `password`, `enableuser`, `acctype`, `expiration`, `graced_at`, `createdon`, `owner`, `firstname`, `lastname`, `company`, `email`, `phone`, `mobile`, `address`, `city`, `zip`, `country`, `state`, `vatid`, `comment`, `static_ip`, `mac`, `maccm`, `simuse`, `deposit`, `service`, `contractid`, `contract_valid_till`, `geolocation`, `language`, `invoice_alert`, `email_alert`, `sms_alert`, `edit_ucp_profile`, `edit_ucp_password`, `flags`, `groupname`, `ippool`, `ip_mode`, `cm_ip_mode`, `verification_code`, `verified`, `callerid`, `cpe_ip`, `cm_ip`, `cpe_mac`, `total_limit`, `dl_limit`, `ul_limit`, `online_time_limit`, `dl_rate`, `ul_rate`, `burst_dl`, `burst_ul`, `burst_threshold_dl`, `burst_threshold_ul`, `burst_time_dl`, `burst_time_ul`, `priority`, `custom_radius_attrs`, `created_at`, `updated_at`) VALUES
('gaira_rohit_bharati', '2513c5554db976ac088940fbcb4cf981', 1, 0, '2026-06-27 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Rohit', 'Bharati', NULL, 'stv889894@gmail.com', NULL, '9869360089', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '04:88:5f:28:ca:96', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_sagar_thapa', 'a55f553a64be669f7a350d8603cc94ed', 1, 0, '2026-06-18 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Sagar', 'Thapa', NULL, 'stv889894@gmail.com', NULL, '9864766644', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:d4:a5:3b:9f:3b', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 263591, 237181, 26410, 1184, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_sarda_malla', '197a5d734ca58bedd19c529cefd49109', 1, 0, '2026-06-16 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'sarda', 'Malla', NULL, 'stv889894@gmail.com', NULL, '9748220329', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:C2:2A:D9:D2', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 654058, 598771, 55287, 1822, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_shukbdr_oli', '6925a18509d37917b1b5bb03d20e1dd0', 1, 0, '2026-07-05 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', 'Shuk bhadur', 'Oli', NULL, 'stv889894@gmail.com', NULL, '9864324896', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'e8:68:19:15:89:5e', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 886904, 815760, 71144, 2147, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gaira_tara_ayer', 'b74e106bd6c2e4b02c97c59f8e6d40a0', 1, 0, '2026-06-25 18:15:00', NULL, '2026-01-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Tara Singh', 'Ayer', NULL, 'stv889894@gmail.com', NULL, '9848800015', 'Gaira', 'Doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'a0:f4:79:0d:67:bb', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 417030, 380548, 36481, 2025, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ganesh520', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-20 18:15:00', NULL, '2026-05-22 00:00:00', 'support', 'Ganesh', 'Singh Dhami', 'Sudurlink Networks', 'ganesh@gmail.com', NULL, '9865737520', 'Pa. Na. Pa. 04 katal', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:99:5f', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 13104, 11808, 1296, 745, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ganesh945', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-02-16 18:15:00', NULL, '2026-02-13 00:00:00', 'support', 'Ganesh bahadur', 'Negi', 'Sudurlink network pvt ltd', 'ganeshnegi@gmail.com', NULL, '9841653945', 'Pa.na. pa. 08', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:7e:4f', NULL, 1, 0.00, 'SN75-12MONTHs', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 21500, 19072, 2428, 123, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ganeshbhatt_joj', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-19 18:15:00', NULL, '2025-06-19 00:00:00', 'parshuram', 'Ganesh Datta', 'Bhatta', NULL, NULL, NULL, '9842184613', 'Dadeldhura', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Activateduser', NULL, '8c:42:6d:89:99:64', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2665, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ganga17', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-05-25 18:15:00', NULL, '2026-03-26 00:00:00', 'support', 'Ganga', 'Kami', 'Sudurlink', 'yubakrokaya5@gmail.com', NULL, '9765535517', 'pa. na pa. 03 matela', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:90:9F', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 191601, 171078, 20522, 1277, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gauradevi62', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-04-03 18:15:00', NULL, '2026-04-04 00:00:00', 'account', 'Gaura Devi', 'Bohara', NULL, 'yubakroakay5@gmail.com', NULL, '9867367562', 'GairiGaun', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:57:1f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 61880, 55520, 6361, 888, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gopal24', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-05 18:15:00', NULL, '2026-03-25 00:00:00', 'support', 'Gopal Singh', 'Pali', NULL, 'yubakrokaya5@gmail.com', NULL, '9748250424', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:76:5F', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 361764, 307271, 54493, 1008, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gopal79', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-17 18:15:00', NULL, '2026-03-27 00:00:00', 'support', 'Gopal singh', 'Thagunna', 'Sudurlink', 'gopalsinghthagunna@gmail.com', NULL, '9864703779', 'Pa. Na. Pa. 03', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:63:2f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 81223, 73745, 7477, 1131, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('gorakha664', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-08 18:15:00', NULL, '2026-02-09 00:00:00', 'support', 'Gorakha', 'Dhami', NULL, 'rajendra.oli2017@gmail.com', NULL, '9863189664', 'Debari', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:7d:df', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 788445, 750051, 38394, 1852, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('hari14', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-04-04 18:15:00', NULL, '2026-03-27 00:00:00', 'support', 'Hari Shankar', 'Pandey', NULL, 'yubakrokaya5@gmail.com', NULL, '9842202614', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:8c:5f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1072, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('hari77', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-09 18:15:00', NULL, '2026-03-27 00:00:00', 'support', 'Hari prasad', 'Paneru', 'Sudurlink', 'hariprasadpaneru@gmail.com', NULL, '9848850177', 'Pa na pa 03 shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:6c:cf', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 385228, 356477, 28752, 1434, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('haribohara_salun', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-05 18:15:00', NULL, '2025-11-06 00:00:00', 'parshuram', 'Hari', 'Bohara', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active user', NULL, '3c:e8:24:a1:b9:6f', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 115, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('haridatta688', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-05-30 18:15:00', NULL, '2026-05-28 00:00:00', 'support', 'Hari Datta', 'Bhatta', 'Sudurlink Networks', 'yubakrokaya5@gmail.com', NULL, '9810673688', 'Pa.na.pa.06 rateroda', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:8C:7F', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('harish10', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-03-15 18:15:00', NULL, '2026-03-17 00:00:00', 'support', 'Harish kumar', 'Bhandari', 'Sudurlink', 'harishbhandari@gmail.com', NULL, '9864605210', 'Pa. Na. Pa. 07 gadgade sauji', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:ca:5f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 10739, 10114, 625, 843, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('harish28', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-22 18:15:00', NULL, '2026-03-17 00:00:00', 'support', 'Harish', 'Awasthi', 'Sudurlink', 'harishawasthi@gmail.com', NULL, '9862460628', 'Pa.na.pa.06', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:ca:7f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 535175, 497006, 38169, 1855, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('hark39', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-13 18:15:00', NULL, '2026-03-30 00:00:00', 'support', 'Hark', 'Bhandari', NULL, 'yubakrokaya5@gmail.com', NULL, '9848241539', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:91:0f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 366028, 345053, 20975, 1450, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('hark48', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-27 18:15:00', NULL, '2026-03-28 00:00:00', 'support', 'Hark Bahadur', 'Chand', NULL, 'yubakrokaya5@gmail.com', NULL, '9860037548', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:8c:2f', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 713016, 666759, 46258, 1900, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('hark58', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-10 18:15:00', NULL, '2026-03-08 00:00:00', 'support', 'Hark', 'jagri', 'Sudurlink Networks', 'harkjagri@gmail.com', NULL, '9766086458', 'pa na pa 08', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:d5:0f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 6608, 6264, 343, 23, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('hark88', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-03-24 18:15:00', NULL, '2026-03-24 00:00:00', 'support', 'Hark bahadur', 'Bohara', NULL, 'yubakrokaya5@gmail.com', NULL, '9868573788', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:8c:af', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 30041, 27593, 2449, 840, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('harsachand_joj', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-01 18:15:00', NULL, '2025-06-02 00:00:00', 'parshuram', 'Harsa Bahadur', 'Chand', NULL, NULL, NULL, '9848750927', 'Dadeldhura', 'Parsuram 10', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Activated user', NULL, '2c:58:e8:07:f1:23', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2366, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('hikmat17', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-01 18:15:00', NULL, '2026-04-01 00:00:00', 'support', 'Hikmat', 'Dhami', NULL, 'yubakrokaya5@gmail.com', NULL, '9848768317', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:6c:7f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 697475, 598767, 98708, 1966, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('hmtd_ganeshkhadayat', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-02-07 18:15:00', NULL, '2026-02-08 00:00:00', 'parshuram', 'Ganesh', 'Kathayat', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9848846631', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '04:7e:23:05:65:ce', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 23, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('hmtd_lokendra', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-02-07 18:15:00', NULL, '2026-02-08 00:00:00', 'parshuram', 'Lokendra', 'Kunwar', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9824670173', 'Alital', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'b0:53:65:4e:bf:58', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 23, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jagatbohara_tudela', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-08 18:15:00', NULL, '2025-11-09 00:00:00', 'parshuram', 'Jagat', 'Bohora', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:41:26:e1:5c:b2', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 122, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jagdish_salun', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-03 18:15:00', NULL, '2025-11-04 00:00:00', 'parshuram', 'Jagadish', 'Bhandari', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active user', NULL, '58:f9:87:c2:ed:09', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 60, 60, 1, 174, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jalgad_balramdhami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-15 18:15:00', NULL, '2026-05-15 00:00:00', 'parshuram', 'balram', 'dhami', NULL, 'balramdhami302@gmail.com', NULL, '9845470450', 'Ward10jalgad', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:60:6F', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 8640, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jalgad_jashamadhami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-20 18:15:00', NULL, '2026-05-19 00:00:00', 'parshuram', 'Jashama devi', 'Dhami', NULL, 'gorakhadhami4@gmail.com', NULL, '9749808516', 'Wrd10jalgad', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, '1Year active plz', NULL, '8c:8f:8b:1b:60:df', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 5241, 4712, 529, 8645, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jalgad_lokendrabohara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-06-08 18:15:00', NULL, '2026-06-09 00:00:00', 'parshuram', 'lokendra', 'Bohara', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9848881079', 'Jalgad10', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:5C:EF', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, 'basic', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 8640, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, '2026-06-10 09:34:23'),
('jalgad_ratibhanbohara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-15 18:15:00', NULL, '2026-05-15 00:00:00', 'parshuram', 'ratibhan', 'bohara', NULL, 'bohararati20@gmail.com', NULL, '9769908884', 'Ward10jalgad', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:5C:CF', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 924, 841, 82, 8641, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('janak65', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-04-15 18:15:00', NULL, '2026-04-16 00:00:00', 'support', 'Janak', 'Bahadur Bam', 'Sudurlink', 'yubakrokaya5@gmail.com', NULL, '9865606565', 'Pa.na.pa.07 baseni', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:91:1f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 32835, 28359, 4476, 947, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('janak80', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-08 18:15:00', NULL, '2026-03-25 00:00:00', 'support', 'Janak Bahadur', 'Pali', NULL, 'yubakrokaya5@gmail.com', NULL, '9865535480', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:62:ef', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 171993, 162777, 9216, 1389, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jayanand17', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-05-31 18:15:00', NULL, '2026-03-27 00:00:00', 'support', 'Jayanand', 'Pandey', 'Sudurlink', 'jayanandpandey@gmail.com', NULL, '9862462917', 'Pa na pa 03 dikyam', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:99:8f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 277465, 242972, 34494, 1416, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_bashanti_darlami', '74e607bf3e4d269cdd69de36f71b294f', 1, 0, '2026-06-24 18:15:00', NULL, '2026-02-07 00:00:00', 'arundeuba@sudurlink.com.np', 'bashanti', 'darlami', NULL, 'stv889894@gmail.com', NULL, '9865634935', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '38:bc:01:0d:5d:5c', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1633800, 1514141, 119659, 2042, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_bhim_madai', 'c57088fa53a48c59e093f4148ef44af4', 1, 0, '2026-07-08 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', 'bhim', 'madai', NULL, 'stv889894@gmail.com', NULL, '9848487500', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'd4:4f:67:0d:e7:1a', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 728156, 674597, 53559, 2125, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_bhim_thapa', '14b5f1953d07d4e6ee036f216e7e02cf', 1, 0, '2026-06-03 18:15:00', NULL, '2026-02-07 00:00:00', 'arundeuba@sudurlink.com.np', 'bhim', 'thapa', NULL, 'stv889894@gmail.com', NULL, '9865439015', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '00:2e:c7:f8:14:d2', NULL, 1, 0.00, 'SN75-3MONTHs', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 867719, 824219, 43501, 1218, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_bikram_thapa', '0f7ac9025e1731371dc4eb14f4cd8b1d', 1, 0, '2026-07-07 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', 'bikram', 'thapa', NULL, 'stv889894@gmail.com', NULL, '9768356538', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '50:5d:ac:80:db:71', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 935762, 851039, 84723, 2129, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_binod_madai', 'e66b2cbd04f9955239352162b6932ff6', 1, 0, '2026-07-05 18:15:00', NULL, '2026-02-01 00:00:00', 'arundeuba@sudurlink.com.np', 'binod', 'madai', NULL, 'stv889894@gmail.com', NULL, '9868944192', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:c2:2a:bf:fb', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 993222, 927029, 66194, 2015, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_dan_madal', '0127f7c141e8e7f1a263559fe117834e', 1, 0, '2026-10-20 18:15:00', NULL, '2026-02-10 00:00:00', 'arundeuba@sudurlink.com.np', 'dan', 'madal', NULL, 'stv889894@gmail.com', NULL, '9765582745', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '40:7d:0f:5d:24:70', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 35, 26, 9, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_dhiraj', 'ccf4fbede398e55c0865878b489039bd', 1, 0, '2026-06-16 18:15:00', NULL, '2026-02-06 00:00:00', 'arundeuba@sudurlink.com.np', 'Dhiraj', 'Shahu', NULL, 'stv889894@gmail.com', NULL, '9848628441', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'e8:84:c6:5c:32:42', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_dilip', '4496e7df950fd787d25f2e36e897314d', 1, 0, '2026-07-01 18:15:00', NULL, '2026-02-03 00:00:00', 'arundeuba@sudurlink.com.np', 'Dilip', 'bishwakarma', NULL, 'stv889894@gmail.com', NULL, '9749301488', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '88:40:33:b3:4a:fb', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 476084, 452987, 23097, 1899, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_dinash_khadak', 'e767640be01f948d48efeadd662bb7aa', 1, 0, '2026-06-28 18:15:00', NULL, '2026-02-07 00:00:00', 'arundeuba@sudurlink.com.np', 'dinash', 'khadak', NULL, 'stv889894@gmail.com', NULL, '9742383280', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '60:2e:20:b0:41:74', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1177268, 1110998, 66270, 2069, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_dipak_kathayat', '5b4162d4392bcee005b2fce32a7100ca', 1, 0, '2026-06-28 18:15:00', NULL, '2026-02-07 00:00:00', 'arundeuba@sudurlink.com.np', 'dipak', 'kathayat', NULL, 'stv889894@gmail.com', NULL, '9863147170', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'a0:f4:79:30:87:05', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 807208, 739285, 67924, 1964, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_dipak_raj', '1b41aeb6be60b6f41bd0808d5654da33', 1, 0, '2026-07-03 18:15:00', NULL, '2026-02-28 00:00:00', 'arundeuba@sudurlink.com.np', 'Dipak raj', 'bhatta', NULL, 'stv889894@gmail.com', NULL, '9848212940', 'jorayal talala', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:c2:7d:b7:9f', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 442781, 385474, 57307, 2063, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_hark_kathayat', '5bc984d77caa846985106f3e32113573', 1, 0, '2026-06-12 18:15:00', NULL, '2026-02-07 00:00:00', 'arundeuba@sudurlink.com.np', 'hark', 'kathayat', NULL, 'stv889894@gmail.com', NULL, '9868449768', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '38:bc:01:7e:f4:e6', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 138383, 125158, 13225, 971, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_indra_shahu', '437cd1105cb9f841fc205a921788714d', 1, 0, '2026-08-26 18:15:00', NULL, '2026-02-07 00:00:00', 'arundeuba@sudurlink.com.np', 'indra', 'shahu', NULL, 'stv889894@gmail.com', NULL, '9843465607', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:d4:a5:e3:8a:4b', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_jamuna_bohara', 'be2aab344871598db75faac0fb73c5c9', 1, 0, '2026-06-30 18:15:00', NULL, '2026-02-26 00:00:00', 'arundeuba@sudurlink.com.np', 'Jamuna', 'Bohara', 'gaupalika office usejar', 'stv889894@gmail.com', NULL, '9848428479', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'a0:08:6f:3f:ff:56', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 639083, 569460, 69623, 1968, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_jorayal_olt', '69a80b4b869dfa06dafed8e8348b1d50', 1, 0, '2026-06-14 18:15:00', NULL, '2026-05-08 00:00:00', 'arundeuba@sudurlink.com.np', 'Arun', 'Deuba', NULL, 'stv889894@gmail.com', NULL, '9848729112', 'Mahakali', 'Mahendranagar mahakali', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '6C:14:6E:2A:77:3E', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_lal_kawar', '827ccb0eea8a706c4c34a16891f84e7b', 1, 0, '2026-06-24 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:c2:29:72:28', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 0, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 644740, 584874, 59866, 1363, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_lalit_magar', '624d784fe7511f53bd0b03d4d098eef7', 1, 0, '2026-07-01 18:15:00', NULL, '2026-02-07 00:00:00', 'arundeuba@sudurlink.com.np', 'lalit', 'magar', NULL, 'stv889894@gmail.com', NULL, '9849018611', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:c2:79:19:db', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1654935, 1516045, 138890, 2115, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_lalit_rawal', '212429eff02350045bbe7dfa4f2fd110', 1, 0, '2026-06-26 18:15:00', NULL, '2026-02-07 00:00:00', 'arundeuba@sudurlink.com.np', 'lalit', 'rawal', NULL, 'stv889894@gmail.com', NULL, '9865655728', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '0c:41:e9:3a:d8:fa', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 871621, 760466, 111155, 1935, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_lekhraj', '28a51f2253ae474ed3c965f5a9982416', 1, 0, '2026-06-09 18:15:00', NULL, '2026-02-07 00:00:00', 'arundeuba@sudurlink.com.np', 'Lekh raj', 'Ojha', NULL, 'stv889894@gmail.com', NULL, '9848458222', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:c2:2b:f6:f6', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 863384, 806945, 56439, 1667, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_marichman_kh', 'f564f2823c5b31a9e828be0ac3646b61', 1, 0, '2026-07-07 18:15:00', NULL, '2026-02-07 00:00:00', 'arundeuba@sudurlink.com.np', 'marichman', 'khadka', NULL, 'stv889894@gmail.com', NULL, '9868428724', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:c2:7e:20:9c', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 202494, 187103, 15391, 1649, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_maya_soud', '0d5fb16194a6196cdc8c19e703558334', 1, 0, '2026-06-05 18:15:00', NULL, '2026-02-14 00:00:00', 'arundeuba@sudurlink.com.np', 'Maya davi', 'Soud', NULL, 'stv889894@gmail.com', NULL, '9766967641', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:c2:79:ba:4b', NULL, 1, 1.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 284003, 258797, 25206, 1335, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_narendra_malla', 'ac2eb867eac90c16725200e371a30cf8', 1, 0, '2026-05-27 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', 'narendra', 'malla', NULL, 'stv889894@gmail.com', NULL, '9842887287', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'e4:77:27:6b:63:e5', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 7592, 7167, 425, 831, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_naumati_bk', '5bf2c345e28a27f97b464fee3176a343', 1, 0, '2026-06-11 18:15:00', NULL, '2026-02-02 00:00:00', 'arundeuba@sudurlink.com.np', 'naumati', 'bk', NULL, 'stv889894@gmail.com', NULL, '9865566397', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '1c:ae:cb:1b:5c:03', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 395484, 369948, 25536, 1559, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_pawan_shahu', 'd889727a87d3b7407f55aae9038c8e47', 1, 0, '2026-06-30 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', 'pawan', 'shahu', NULL, 'stv889894@gmail.com', NULL, '9848606198', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:C2:79:A4:B6', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 760271, 668341, 91931, 1954, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_police_post', '44b26a4fa38c7fad460c83d65e8e5791', 1, 0, '2026-07-04 18:15:00', NULL, '2026-02-10 00:00:00', 'arundeuba@sudurlink.com.np', 'jorayal police', 'post', 'jorayal police officer', 'stv889894@gmail.com', NULL, '9769909539', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '5c:e7:47:1a:d3:b7', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1239029, 1131081, 107948, 2020, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_prakash_shahu', '9cd93db7b37f96df69836140aff53228', 1, 0, '2026-06-30 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', 'prakash', 'shahu', NULL, 'stv889894@gmail.com', NULL, '9745580107', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '14:30:04:13:90:06', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1430583, 1170221, 260362, 2046, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_prakash_tpmagar', 'cdf726d68712c3c0cfb1b61b7b0db2d7', 1, 0, '2026-06-25 18:15:00', NULL, '2026-02-07 00:00:00', 'arundeuba@sudurlink.com.np', 'prakash', 'magar', NULL, 'stv889894@gmail.com', NULL, '9865701466', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '50:6f:77:61:64:88', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1343027, 1269593, 73434, 1717, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_ramesh_malla', '8f1c95d31a0019e019d114a835b3c8a3', 1, 0, '2026-06-13 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', 'ramesh', 'malla', NULL, 'stv889894@gmail.com', NULL, '9868710999', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:c2:2c:1e:02', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 873536, 820356, 53179, 1686, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_rb_fancy', '9a38ae771488a4d841d55e14ac0fc6e2', 1, 0, '2026-06-28 18:15:00', NULL, '2026-05-30 00:00:00', 'arundeuba@sudurlink.com.np', 'Indra deep', 'Madai', NULL, 'stv889894@gmail.com', NULL, '9865625929', 'Jorayal 3', 'Chankatay', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:c2:2b:c7:37', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 5519, 4868, 651, 722, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_sharada_chhedal', 'c9de0383f50104a119aacf0c5761f3bb', 1, 0, '2026-06-17 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', 'sharada', 'chhedal', NULL, 'stv889894@gmail.com', NULL, '9844670043', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'a0:08:6f:1a:8a:cf', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1614191, 1467140, 147051, 1883, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_sobhan_khadka', '4ab1c20fd9b435f0b117dbd08f0bad8b', 1, 0, '2026-07-07 18:15:00', NULL, '2026-02-01 00:00:00', 'arundeuba@sudurlink.com.np', 'sobhan', 'khadka', NULL, 'stv889894@gmail.com', NULL, '9865644959', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '60:de:f3:3d:7b:50', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 552536, 507620, 44916, 2118, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_surendra_kapadyal', '2aa1357598dda38e09437054e6b2fc37', 1, 0, '2026-06-30 18:15:00', NULL, '2026-01-28 00:00:00', 'arundeuba@sudurlink.com.np', 'surendra', 'kapadyal', NULL, 'stv889894@gmail.com', NULL, '9868881858', 'jorayal', 'doti', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'c0:bc:9a:a3:c4:30', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 656052, 586385, 69666, 2174, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jo_swasthya4', 'b66085352851afc1b8bfbb6d20523422', 1, 0, '2026-06-30 18:15:00', NULL, '2026-02-08 00:00:00', 'arundeuba@sudurlink.com.np', 'swasthya', NULL, 'swasthya Jorayal gau palika Ward4', 'stv889894@gmail.com', NULL, '9876543210', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '58:56:c2:79:d0:57', NULL, 1, 0.00, 'SN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 939579, 826057, 113522, 2104, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog_sharmabk', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-02-16 18:15:00', NULL, '2026-02-14 00:00:00', 'parshuram', 'sharma kumari', 'Bk', NULL, 'sharmakumaribk6@gmail.com', NULL, '9868848607', 'Jogbuda', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '04:7E:23:2B:67:C6', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 48290, 44885, 3406, 109, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog@bhattasuman', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-04-12 18:15:00', NULL, '2025-12-24 00:00:00', 'parshuram', 'Suman', 'Bhatta', NULL, 'tek.dhami121@gmail.com', NULL, '9848830632', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'transfer', NULL, 'a4:c6:4f:84:23:e3', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 70, 66, 3, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog@bhawanatamata', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-12-22 18:15:00', NULL, '2025-12-24 00:00:00', 'parshuram', 'Bhawana', 'Tamata', NULL, 'at0094840@gmail.com', NULL, '9804637669', 'Jogbuda', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:41:26:e1:e2:f6', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog@birendrabk', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-04-16 18:15:00', NULL, '2026-04-17 00:00:00', 'parshuram', 'birendra', 'Bk', NULL, 'bkbirendra197@gmail.com', NULL, '9749808999', 'Jogbuda12', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '04:88:5F:5A:6D:1B', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 8640, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog@birendrathapa', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-13 18:15:00', NULL, '2026-01-29 00:00:00', 'parshuram', 'Birendra', 'Thapa', NULL, 'csuluv@gmail.com', NULL, '9813994513', 'Jogbuda', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '2c:33:41:06:88:72', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 263289, 249315, 13974, 1812, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog@indradhant', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-03-31 18:15:00', NULL, '2026-03-30 00:00:00', 'parshuram', 'Indra', 'Dhant', NULL, 'yubakrokaya5@gmail.com', NULL, '9845470410', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:60:7F', NULL, 1, 0.00, 'SN75-12MONTHs', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 12005, 9233, 2773, 1128, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog@narayankami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-04-01 18:15:00', NULL, '2026-03-31 00:00:00', 'parshuram', 'narayan', 'kami', NULL, 'naraynbika500@gmail.com', NULL, '9862419536', 'Jogbuda', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '78:c6:2b:52:be:20', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 4492, 4146, 346, 8655, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog@padamdhami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-04-10 18:15:00', NULL, '2026-04-11 00:00:00', 'parshuram', 'padam bdr', 'Dhami', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9858790286', 'Jogbuda12', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:72:0F', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 0, 0, 0, 1903, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog@prithvibhatta', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-02-16 18:15:00', NULL, '2026-02-14 00:00:00', 'parshuram', 'prithvi raj', 'bhatta', NULL, 'prithvi.bhatta.101@gmail.com', NULL, '9767454364', 'Motahaldu', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '04:7E:23:CF:67:C3', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 46165, 36195, 9970, 116, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog@sanjeeb', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2030-01-28 18:15:00', NULL, '2026-01-31 00:00:00', 'parshuram', 'sanjeeb', 'khadka', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9864314388', 'Jogbuda', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '20:57:AF:8E:10:81', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog@saritajoshi', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-04-26 18:15:00', NULL, '2026-01-12 00:00:00', 'parshuram', 'Sarita', 'Joshi', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9847539573', 'Jogbuda', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'e4:c0:cc:3d:d0:e6', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('jog@shantidhami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-03-13 18:15:00', NULL, '2026-03-11 00:00:00', 'parshuram', 'shanti kumari', 'Dhami', NULL, 'dhamishanti101@gmail.com', NULL, '9848838749', 'Parshuram12jogbuda', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '04:7e:23:64:c0:98', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 8716, 6965, 1750, 8722, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('joj_ganeshchand', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-02-07 18:15:00', NULL, '2026-02-05 00:00:00', 'parshuram', 'Ganesh', 'Chand', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9865845614', 'Jojala', 'Dadaldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '64:F8:8A:2B:D3:D0', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 10038, 9516, 522, 82, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('joj_jaymahara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-02-07 18:15:00', NULL, '2026-02-05 00:00:00', 'parshuram', 'Jay', 'Mahara', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9848873400', 'Jojala', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '2c:33:41:40:fd:69', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 20742, 18386, 2356, 83, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('joj_manojbk', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-02-07 18:15:00', NULL, '2026-02-05 00:00:00', 'parshuram', 'Manoj', 'BK', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9868402819', 'Jojala', 'Dadaldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '2C:33:41:AF:3D:BC', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 89680, 81434, 8246, 95, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('joj@tarakathayat', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-03 18:15:00', NULL, '2026-06-04 00:00:00', 'parshuram', 'tara', 'kathayat', NULL, 'tarakathayat23@gmail.com', NULL, '9865851757', 'Jogbuda12', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:57:bf', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 0, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('kalawati693', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-05-20 18:15:00', NULL, '2026-05-22 00:00:00', 'support', 'Kalawati', 'Dhami', 'Sudurlink Networks', 'kalawati@gmail.com', NULL, '9769908693', 'Pa na pa 08 gairigaun', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:63:0f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 94567, 88410, 6157, 884, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('kamala72', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-05-02 18:15:00', NULL, '2026-03-30 00:00:00', 'support', 'Kamala', 'Bohara', NULL, 'yubakrokaya5@gmail.com', NULL, '9867556472', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:68:ef', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 67952, 60595, 7357, 755, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('karan204', 'e10adc3949ba59abbe56e057f20f883e', 1, 0, '2026-06-29 18:15:00', NULL, '2026-02-27 00:00:00', 'support', 'Karan', 'Dhami', NULL, 'yubakrokaya5@gmail.com', NULL, '9841084204', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:6c:6f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1015398, 933184, 82215, 2056, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('karan337', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-05-26 18:15:00', NULL, '2026-05-27 00:00:00', 'support', 'Karan', 'Saud', NULL, 'yubakrokaya05@gmail.com', NULL, '984-8805337', 'Katal', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:76:7f', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 4874, 4625, 248, 8646, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('karan97', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-06 18:15:00', NULL, '2026-03-08 00:00:00', 'support', 'Karan', 'Dhami', 'Sudurlink', 'karandhami@gmail.com', NULL, '9844085189', 'Pa.na.pa.07  thuligada', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:ad:2f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 825714, 758195, 67519, 2176, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('katal_maheshpandey', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-06-08 18:15:00', NULL, '2026-06-06 00:00:00', 'parshuram', 'Mahesh Raj', 'Pandey', NULL, 'dhamitek121@gmail.com', NULL, '9848717109', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'E0:28:61:22:0F:05', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 6247, 3897, 2350, 8679, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('kdkbahadur76', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-06 18:15:00', NULL, '2026-03-08 00:00:00', 'support', 'Khadak', 'Bahadur budhha magar', 'Sudurlink Networks', 'khadak@gmail.com', NULL, '9863114376', 'pa na pa 07', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:ad:4f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 747619, 693162, 54457, 1568, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL);
INSERT INTO `rm_users` (`username`, `password`, `enableuser`, `acctype`, `expiration`, `graced_at`, `createdon`, `owner`, `firstname`, `lastname`, `company`, `email`, `phone`, `mobile`, `address`, `city`, `zip`, `country`, `state`, `vatid`, `comment`, `static_ip`, `mac`, `maccm`, `simuse`, `deposit`, `service`, `contractid`, `contract_valid_till`, `geolocation`, `language`, `invoice_alert`, `email_alert`, `sms_alert`, `edit_ucp_profile`, `edit_ucp_password`, `flags`, `groupname`, `ippool`, `ip_mode`, `cm_ip_mode`, `verification_code`, `verified`, `callerid`, `cpe_ip`, `cm_ip`, `cpe_mac`, `total_limit`, `dl_limit`, `ul_limit`, `online_time_limit`, `dl_rate`, `ul_rate`, `burst_dl`, `burst_ul`, `burst_threshold_dl`, `burst_threshold_ul`, `burst_time_dl`, `burst_time_ul`, `priority`, `custom_radius_attrs`, `created_at`, `updated_at`) VALUES
('khadak713', 'e10adc3949ba59abbe56e057f20f883e', 1, 0, '2026-06-29 18:15:00', NULL, '2026-02-22 00:00:00', 'support', 'Khadak Singh', 'Dhami', NULL, 'rajendra@gmail.com', NULL, '9868867713', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:7e:2f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 557927, 514032, 43894, 1787, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('khajurani_ganeshbist', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-19 18:15:00', NULL, '2025-11-20 00:00:00', 'parshuram', 'Ganesh', 'Bist', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user', NULL, 'e4:2d:7b:10:da:d0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1, 1, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('khajurani_keshab', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-19 18:15:00', NULL, '2025-11-20 00:00:00', 'parshuram', 'Keshab', 'Bhattrai', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active user new', NULL, 'e4:2d:7b:10:da:c0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 4, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('khajurani_lalibist', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-20 18:15:00', NULL, '2025-11-21 00:00:00', 'parshuram', 'Lali', 'Bist', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user', NULL, 'e4:2d:7b:10:e9:b0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('khajurani_ram', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-19 18:15:00', NULL, '2025-11-20 00:00:00', 'parshuram', 'Ram Bahadur', 'Bohara', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Activated user', NULL, 'e4:2d:7b:10:ea:00', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 10, 10, 1, 47, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('khajurani_sabinbudha', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-20 18:15:00', NULL, '2025-11-21 00:00:00', 'parshuram', 'Sabin Kumar', 'Budha mMagar', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'activated new user', NULL, 'e4:2d:7b:10:da:e0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 74, 72, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('kumarharishb_gaibd', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-04-15 18:15:00', NULL, '2025-12-13 00:00:00', 'parshuram', 'Harish', 'Bohara', NULL, 'tek.dhami121@gmail.com', NULL, '9806481488', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:d4:a5:60:91:10', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 302109, 263134, 38974, 1677, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('lal82', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-18 18:15:00', NULL, '2026-03-18 00:00:00', 'support', 'Lal bahadur', 'Dhami', 'Sudurlink', 'lal@gmail.com', NULL, '9768499482', 'Pa.na.pa.06', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:f0:cf', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 853816, 793466, 60349, 1890, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('laxman56', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-06 18:15:00', NULL, '2026-03-11 00:00:00', 'support', 'Laxman', 'Jagari', 'Sudurlink', 'laxmanjagari@gmail.com', NULL, '9847731256', 'Pa. Na. Pa. 08 jamarani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:cf:af', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 945868, 858983, 86885, 1513, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('laxman83', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-05 18:15:00', NULL, '2026-03-08 00:00:00', 'support', 'Laxman bahadur', 'Singh thakuri', 'Sudurlink', 'laxmanbst@gmail.com', NULL, '9869578583', 'Pa.na.pa.06', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:87:af', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 711067, 637427, 73639, 2259, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('laxmibhat_joj', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-21 18:15:00', NULL, '2025-06-19 00:00:00', 'parshuram', 'Laxmi devi', 'Bhat', NULL, NULL, NULL, '9744352816', 'Dadeldhura', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'payment receive   sanjeeb khadka', NULL, '2c:58:e8:44:57:9f', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 24155, 19791, 4364, 2633, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('lila95', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-03-27 18:15:00', NULL, '2026-03-28 00:00:00', 'support', 'Lilawati', 'Chand', NULL, 'yubakrokaya5@gmail.com', NULL, '9863413995', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:99:7F', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 840, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('lokbist_joj', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-01 18:15:00', NULL, '2025-06-02 00:00:00', 'parshuram', 'Lok Bahadur', 'Bist', NULL, NULL, NULL, '9847577508', 'Dadeldhura', 'Parsuram 10', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Activated user', NULL, 'b4:b0:55:9d:f0:79', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2546, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('madhu630', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-15 18:15:00', NULL, '2026-05-09 00:00:00', 'support', 'Madhu Kumari', 'Dhami Thawl', NULL, 'yubakrokaya5@gmail.com', NULL, '9764201630', 'Chhaila', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Cash Not received from Rohit', NULL, '8c:8f:8b:1b:69:1f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 16003, 15044, 958, 839, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('mahadev09', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-05 18:15:00', NULL, '2026-03-06 00:00:00', 'support', 'Mahadev', 'Bhatt', NULL, 'yubakrokaya@gmail.com', NULL, '9848855109', 'Sadani', 'Daddldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:ca:ef', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1736288, 1600934, 135354, 2156, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('manbahadur46', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-04-12 18:15:00', NULL, '2026-04-13 00:00:00', 'support', 'Man', 'bahadur khatri', 'Sudurlink Networks', 'manbahadur46@gmail.com', NULL, '9840623246', 'pa na pa 06 karali', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:90:cf', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 8537, 7663, 874, 845, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('mangala656', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-03-08 18:15:00', NULL, '2026-03-06 00:00:00', 'support', 'Mangala', 'Chuanara', NULL, 'yubakrokaya5@gmail.com', NULL, '9864099656', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:68:df', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 86278, 78878, 7401, 134, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('manju803', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-05-31 18:15:00', NULL, '2026-02-26 00:00:00', 'support', 'Manju', 'Nath', NULL, 'yubakrokaya5@gmail.com', NULL, '9847145803', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:7e:0f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 235567, 215006, 20562, 1200, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('manoj32', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-07 18:15:00', NULL, '2026-03-08 00:00:00', 'support', 'Manoj', 'Karki', NULL, 'yubakrokaya5@gmail.com', NULL, '9848797332', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:d0:0f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 625638, 579321, 46317, 1645, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('maya09', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-07 18:15:00', NULL, '2026-03-08 00:00:00', 'support', 'Maya', 'Dhami', 'Sudurlink', 'mayadhami@gmail.com', NULL, '9848577709', 'Pa.na.pa.06', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:f2:2f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 966045, 889924, 76121, 2283, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('mina602', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-05-21 18:15:00', NULL, '2026-05-23 00:00:00', 'support', 'Mina', 'Kumari Dhami', 'Sudurlink Networks', 'mina@gmail.com', NULL, '9748881602', 'Pa na pa 08 kaphalgaira', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:6c:5f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 36599, 34571, 2028, 866, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('nandkishor10', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-03-27 18:15:00', NULL, '2026-03-27 00:00:00', 'support', 'Nandkishor', 'Pandeya', 'Sudurlink', 'nandkishor@gmail.com', NULL, '9862462510', 'Pa na pa 03 dikyam', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:63:1f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 0, 0, 0, 1172, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('narendra150', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-19 18:15:00', NULL, '2026-05-21 00:00:00', 'support', 'Narendra', 'Thagunna', 'Sudurlink Networks', 'narendra@gmail.com', NULL, '9867464150', 'Pa. Na. Pa. 04 rajeuda', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:89:4f', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 29023, 27989, 1035, 770, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('naresh76', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-23 18:15:00', NULL, '2026-03-24 00:00:00', 'support', 'Naresh', 'Khawash', NULL, 'yubakrokaya5@gmail.com', NULL, '9862462676', 'Parshuram', 'Shirsha', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:8c:bf', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 808509, 743397, 65112, 1913, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('nilkantha31', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-03-26 18:15:00', NULL, '2026-03-26 00:00:00', 'support', 'Nilkantha', 'Pandey', NULL, 'yubakrokaya5@gmail.com', NULL, '9848861031', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:90:8f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 7619, 6662, 956, 841, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('nirmala19', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-06 18:15:00', NULL, '2026-03-25 00:00:00', 'support', 'Nirmala', 'Bohara', NULL, 'yubakrokaya5@gmail.com', NULL, '9761182619', 'Lopa', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:63:3f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 571809, 497331, 74478, 1412, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('office@sudurlink.com.np', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2028-10-30 09:22:07', NULL, '2026-01-30 00:00:00', 'admin', 'Sudurlink', 'Network', 'Sudurlink Networks', 'rajendra.oli2017@gmail.com', NULL, '9809459931', 'Mahendranagar', 'Kanchanpur', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '90:61:0c:2f:dc:d8', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 4, 3, 1, 3434, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, '2026-06-10 09:22:07'),
('pa_ammarbist', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-01 18:15:00', NULL, '2025-11-02 00:00:00', 'parshuram', 'Ammar', 'Bist', NULL, 'bistritu07@gmail.com', NULL, NULL, 'Dadeldhura', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user', NULL, '0c:41:e9:37:a8:0f', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 11538, 10331, 1208, 124, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('pa_policeward9', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-07-21 18:15:00', NULL, '2025-12-24 00:00:00', 'parshuram', 'Police', 'Bit', NULL, 'tek.dhami121@gmail.com', NULL, '9848875226', 'Gaibadhe', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:d4:a5:60:c5:90', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 54, 52, 2, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('padam15', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-03-30 18:15:00', NULL, '2026-03-30 00:00:00', 'support', 'Padam', 'Dhami', NULL, 'yubakrokaya5@gmail.com', NULL, '9769907415', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:99:cf', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 2021, 1793, 228, 1280, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('parmanand498', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-05-31 18:15:00', NULL, '2026-05-29 00:00:00', 'support', 'Parmanand', 'Bhatta', 'Sudurlink Networks', 'yubakrokaya5@gmail.com', NULL, '9848718498', 'Pa.na.pa.07 sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:7A:BF', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 12879, 11767, 1112, 8685, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('pirilal412', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-02-06 18:15:00', NULL, '2026-02-10 00:00:00', 'support', 'Pirilal', 'Jagri', NULL, 'rajendra.oli2017@gmail.com', NULL, '9748881412', 'Debari', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:7e:5f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 74, 72, 2, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('police18', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-02 18:15:00', NULL, '2026-03-06 00:00:00', 'support', 'Police', 'Tatopani', NULL, 'yubakrokaya5@gmail.com', NULL, '9862480118', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:f0:df', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1272607, 1103248, 169359, 2051, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('prajapati74', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-25 18:15:00', NULL, '2026-03-26 00:00:00', 'support', 'Prajapati', 'Kami', 'Sudurlink', 'yubakrokaya5@gmail.com', NULL, '9764430274', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:99:6f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 637374, 568191, 69183, 1942, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('prakash12', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-08 18:15:00', NULL, '2026-03-11 00:00:00', 'support', 'Prakash', 'Thagunna', 'Sudurlink', 'prakashthagunna@gmail.com', NULL, '9767713312', 'Pa. Na. Pa. 09 debari', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:d4:af', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1091334, 996967, 94367, 1513, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('prem43', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-03-01 18:15:00', NULL, '2026-03-08 00:00:00', 'support', 'Prem', 'Dhami', 'Sudurlink Networks', 'premdhami@gmail.com', NULL, '9763836043', 'pa na pa 08', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:ca:9f', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 12475, 11753, 722, 23, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('prem77', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-24 18:15:00', NULL, '2026-03-25 00:00:00', 'support', 'Prem Singh', 'Kathayat', NULL, 'yubakrokaya5@gmail.com', NULL, '9862462677', 'Lopa', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:63:5f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 515810, 488213, 27597, 1957, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('prembhat_jal', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-06-02 18:15:00', NULL, '2025-05-30 00:00:00', 'parshuram', 'Prem Bahadur', 'Bhat', NULL, NULL, NULL, '9865765239', 'Dadeldhura', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active user', NULL, '8C:8F:8B:1B:60:CF', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 3059226, 2583825, 475400, 12826, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('pujabohara_salun', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-05 18:15:00', NULL, '2025-11-06 00:00:00', 'parshuram', 'Puja Kumari', 'Khatri', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active user', NULL, '50:5d:ac:d3:65:d2', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('pusparaj598', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-05-29 18:15:00', NULL, '2026-05-27 00:00:00', 'support', 'Pusparaj', 'Pandey', 'Sudurlink Networks', 'yubakrokaya5@gmail.com', NULL, '9843152598', 'Pa.na.pa.04 katal', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:76:6F', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 51890, 47596, 4294, 8672, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('radhika_sal', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-02 18:15:00', NULL, '2025-11-03 00:00:00', 'parshuram', 'Radhika kumari', 'Ghimire', NULL, NULL, NULL, '9865659788', 'Salghadi10', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'd4:6b:a6:41:1c:a0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 162, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('raj77', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-16 18:15:00', NULL, '2026-03-18 00:00:00', 'support', 'Raj', 'Bharati', 'Sudurlink', 'rajbharati@gmail.com', NULL, '9763308477', 'Pa.na.pa.06 karali', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:92:8f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1016514, 944047, 72467, 1856, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('rajbista_tudela', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-06 18:15:00', NULL, '2025-11-07 00:00:00', 'parshuram', 'Raj', 'Bista', NULL, NULL, NULL, '9767421795', 'Tudela', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '50:1d:93:24:d5:4e', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 97, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ram09', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-11 18:15:00', NULL, '2026-03-08 00:00:00', 'support', 'Ram', 'bahadur dhami', 'Sudurlink Networks', 'rambahadur@gmail.com', NULL, '9848371109', 'pa na pa 08', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:e3:4f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 458220, 427185, 31035, 1452, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ram416', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-03-28 18:15:00', NULL, '2026-02-28 00:00:00', 'support', 'Ram', 'Bohara', NULL, 'yubakrokaya5@gmail.com', NULL, '9868772416', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:7d:ff', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 40590, 36094, 4496, 23, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ramchandra_jog', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-08 18:15:00', NULL, '2025-11-10 00:00:00', 'parshuram', 'Ramchandra', 'Khadka', NULL, NULL, NULL, '9848859106', 'Parashuram12jogbuda', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'f0:c8:14:e1:fd:4a', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ramkunjeda_tudela', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-06 18:15:00', NULL, '2025-11-07 00:00:00', 'parshuram', 'Ram bahadur', 'Kunjeda', NULL, NULL, NULL, NULL, 'tudela', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'C4:70:0B:A2:1B:15', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1, 176, 1, 131, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('rohit028', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-24 18:15:00', NULL, '2026-02-26 00:00:00', 'support', 'Rohit', 'Dhami', NULL, 'yubakrokaya5@gmail.com', NULL, '9868849028', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:7e:1f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1239999, 1139358, 100640, 2011, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('sagar949', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-08 18:15:00', NULL, '2026-03-04 00:00:00', 'support', 'Sagar', 'Dhami', NULL, 'yubakrokaya5@gmail.com', NULL, '9769394949', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:7d:ef', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 537380, 487067, 50313, 1404, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('salghadi_basanti', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-01-01 18:15:00', NULL, '2026-01-02 00:00:00', 'parshuram', 'Basanti', 'Kunwar', NULL, 'tek.dhami121@gmail.com', NULL, '9764201620', 'Dadeldhura', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user', NULL, 'b0:53:65:5f:df:98', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1, 0, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('salghadi_chandrabhusan', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-12-30 18:15:00', NULL, '2025-12-31 00:00:00', 'parshuram', 'Chandrabhusan', 'Rajput', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9855032807', 'Salghadi', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'b0:53:65:5d:65:c8', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('salghadi_manibist', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-04-11 18:15:00', NULL, '2026-04-12 00:00:00', 'parshuram', 'mani', 'Bist', NULL, 'bistk867@gmaul.com', NULL, '9847577507', 'Salghadi10', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '18:02:2D:8A:38:76', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 8640, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('salghadi_prakash', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-12-30 18:15:00', NULL, '2025-12-31 00:00:00', 'parshuram', 'Prakash', 'Kunwar', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9761335296', 'Salghadi', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'b0:53:65:4f:d0:b8', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('salghadi_sherkunwar', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-01-15 18:15:00', NULL, '2026-01-16 00:00:00', 'parshuram', 'Sher', 'Kunwar', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9863772370', 'Salghadi', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'b0:53:65:5b:05:d8', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 23, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('salghadi_yogesh', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-01-01 18:15:00', NULL, '2026-01-02 00:00:00', 'parshuram', 'Yogesh', 'Ojha', NULL, 'tek.dhami121@gmail.com', NULL, '9841282172', 'Dadeldhura', 'Parshuram', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new user', NULL, 'b0:53:65:5b:c5:f8', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('salun_dankathayet', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-12-31 18:15:00', NULL, '2026-01-01 00:00:00', 'parshuram', 'Dan', 'Kathayat', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9769834257', 'Salun', 'Dadledhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '80:41:26:25:12:68', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('salun_shrijanajoshi', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-12 18:15:00', NULL, '2025-11-19 00:00:00', 'parshuram', 'Shrijana', 'Joshi', NULL, NULL, NULL, NULL, NULL, 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'e4:2d:7b:10:e9:c0', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 69, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('santosh982', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-10 18:15:00', NULL, '2026-02-11 00:00:00', 'support', 'Santosh', 'Bhatta', NULL, 'rajendra.oli2017@gmail.com', NULL, '9742410982', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:68:ff', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 610158, 557474, 52683, 1826, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('sarada34', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-15 18:15:00', NULL, '2026-03-17 00:00:00', 'support', 'Sarada', 'Devi singh', 'Sudurlink', 'sarada@gmail.com', NULL, '9765439834', 'Pa.na.pa.06', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:dc:5f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 145991, 133755, 12236, 1138, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('sbss290', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-29 18:15:00', NULL, '2026-04-27 00:00:00', 'support', 'Bhageshwor', 'Secondary School', NULL, 'rajendra.oli2017@gmail.com', NULL, '9868226290', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:6c:8f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('shankar_joj', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-05-31 18:15:00', NULL, '2025-05-29 00:00:00', 'parshuram', 'Shankar Ram', 'Parki', NULL, NULL, NULL, '9849463836', 'Dadeldhura', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active user', NULL, 'c4:67:d1:3f:3d:dc', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 3046, 2646, 400, 1895, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('shankar977', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2027-05-19 18:15:00', NULL, '2026-05-21 00:00:00', 'support', 'Shankar', 'Datt joshi', 'Sudurlink Networks', 'shankar@gmail.com', NULL, '9848449977', 'Pa. Na. Pa. 04 rajeura', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:6c:9f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 29268, 24327, 4941, 784, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('sher25', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-24 18:15:00', NULL, '2026-03-24 00:00:00', 'support', 'Sher Singh', 'Dhami', NULL, 'yubakrokaya5@gmail.com', NULL, '9869404525', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:63:7f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 923533, 847146, 76386, 1920, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('siddanathcoop_pa10', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-08-17 18:15:00', NULL, '2025-08-15 00:00:00', 'parshuram', 'siddanath', 'Saving and credit cooperative', 'Siddanath saving and credit cooprative ltd', NULL, NULL, '984873400', 'Dadeldhura', 'Parshuram', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Activated user', NULL, '68:4a:ae:7d:fd:8d', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 934, 793, 140, 1824, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('slvt_birendra', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-20 18:15:00', NULL, '2026-05-21 00:00:00', 'parshuram', 'Birendra Bahadur', 'Mahara', NULL, 'maharabinay153@gmail.com', NULL, '9765318675', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active new uset', NULL, '8C:8F:8B:1B:60:8F', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 8640, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('slvt_dharma', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-19 18:15:00', NULL, '2026-05-20 00:00:00', 'parshuram', 'dharma', 'Joshi', NULL, 'sanjeebkhadka.np@gmail.com', NULL, '9868737701', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:60:AF', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 8640, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('slvt_dineshdhami', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-27 18:15:00', NULL, '2026-05-26 00:00:00', 'parshuram', 'dinesh', 'Dhami', NULL, 'dineshdhami5154@gmail.com', NULL, '9847566443', 'Slvt10', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:72:1f', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 12703, 12071, 632, 8684, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('slvt_kamalgurung', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-27 18:15:00', NULL, '2026-05-26 00:00:00', 'parshuram', 'kamal', 'Gurung', NULL, 'dhanadevigurung52@gmail.com', NULL, '9848229947', 'Slvt10', NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:72:2f', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 7478, 6550, 928, 8678, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('slvt_madhabbohara', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-18 18:15:00', NULL, '2026-05-19 00:00:00', 'parshuram', 'Madhab Kumar', 'Bohara', NULL, 'aartibohara07@gmail.com', NULL, '9843415030', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, '1Year active', NULL, '8C:8F:8B:1B:60:9F', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 8640, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('sudurkhabar', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-29 18:15:00', NULL, '2026-05-25 00:00:00', 'support', 'Sudur Khabar', NULL, NULL, 'yubakrokaya5@gmail.com', NULL, '9851144433', 'Lalpur', 'Bedkot', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:76:AF', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('sunil049', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-05-30 18:15:00', NULL, '2026-05-28 00:00:00', 'support', 'Sunil', 'Kami', 'Sudurlink Networks', 'sunilkami@gmail.com', NULL, '9707173049', 'Pa.na.pa.04 katal', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8C:8F:8B:1B:76:4F', NULL, 1, 0.00, 'SLN125-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('suniltikhangari_gaibd', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-09-20 18:15:00', NULL, '2025-12-15 00:00:00', 'parshuram', 'Sunil', 'Tikhangari', NULL, 'tek.dhami121@gmail.com', NULL, '9702922185', NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, 'e4:2d:7b:10:db:00', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('tank96', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-02 18:15:00', NULL, '2026-03-27 00:00:00', 'support', 'Tank prasad', 'Paneru', 'Sudurlink', 'tankprasadpaneru@gmail.com', NULL, '9848635496', 'Pa na pa 03 shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:99:af', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 435373, 406261, 29112, 1874, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('tejkhatri_salun', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-11-05 18:15:00', NULL, '2025-11-06 00:00:00', 'parshuram', 'Tej Bahadur', 'Khatri', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Active user', NULL, '50:1d:93:24:68:af', NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 125, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('tek317', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-04-09 18:15:00', NULL, '2026-02-09 00:00:00', 'support', 'Tek', 'Dhami', NULL, 'rajendra.oli2017@gmail.com', NULL, '9848738317', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:69:0f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 382423, 347546, 34877, 841, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('tikaram21', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-06 18:15:00', NULL, '2026-03-26 00:00:00', 'support', 'Tika ram', 'Sarki', 'Sudurlink', 'yubakrokaya5@gmail.com', NULL, '9763285521', 'pa.na.pa. 03 matela', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:8c:6f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 216038, 200557, 15482, 1447, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('tilak73', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-07 18:15:00', NULL, '2026-03-08 00:00:00', 'support', 'Tilak', 'Negi', NULL, 'yubakrokaya5@gmail.com', NULL, '9848814173', 'Sadani', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1a:cf:df', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 338122, 312183, 25939, 1513, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('uttam_joj', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2027-05-31 18:15:00', NULL, '2025-05-29 00:00:00', 'parshuram', 'Uttam', 'Sunar', NULL, NULL, NULL, '9748881333', 'Dadeldhura', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Activated user', NULL, '8C:8F:8B:1B:57:CF', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 9282043, 8428966, 853077, 13032, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ward10_parshuram', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-04 18:15:00', NULL, '2025-06-02 00:00:00', 'parshuram', 'ward 10', 'Parshuram', NULL, NULL, NULL, '9865941424', 'Dadeldhura', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'Activated user', NULL, 'a0:df:15:f6:c1:c2', NULL, 1, 0.00, 'SLN75-1YR', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 240012, 198135, 41877, 3564, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ward676', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-06-09 18:15:00', NULL, '2026-04-02 00:00:00', 'support', 'Parshuram', 'Ward-3', NULL, 'yubakrokaya5@gmail.com', NULL, '9862462676', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:5f:9f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL),
('ward8_ali', '9996535e07258a7bbfd8b132435c5962', 1, 0, '2026-06-02 18:15:00', NULL, '2026-06-03 00:00:00', 'parshuram', 'Ward 08 office', NULL, 'office Ward 08 Alital municipality Dadeldhura', 'minathapa7897@gmail.com', NULL, '9815606051', 'Alital 08 Dadeldhura', 'Alital 08 dola', NULL, 'Nepal', 'SUDURPASCHIM', NULL, 'User activated', NULL, NULL, NULL, 1, 0.00, 'SLN75-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, 'basic', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, '2026-06-10 09:27:49'),
('yub47', '25d55ad283aa400af464c76d713c07ad', 1, 0, '2026-07-08 18:15:00', NULL, '2026-03-25 00:00:00', 'support', 'Yub raj', 'Dangi', NULL, 'yubakrokaya5@gmail.com', NULL, '9865637747', 'Shirsha', 'Dadeldhura', NULL, 'Nepal', 'SUDURPASCHIM', NULL, NULL, NULL, '8c:8f:8b:1b:8c:9f', NULL, 1, 0.00, 'SLN125-1MONTH', NULL, NULL, NULL, 'English', 0, 1, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, 1031553, 944259, 87294, 2051, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `tmp_services`
--

CREATE TABLE `tmp_services` (
  `srvid` int(11) NOT NULL,
  `srvname` varchar(64) DEFAULT NULL,
  `descr` varchar(255) DEFAULT NULL,
  `downrate` bigint(20) DEFAULT NULL,
  `uprate` bigint(20) DEFAULT NULL,
  `limitdl` bigint(20) DEFAULT NULL,
  `limitul` bigint(20) DEFAULT NULL,
  `limitcomb` bigint(20) DEFAULT NULL,
  `limitexpiration` int(11) DEFAULT NULL,
  `limituptime` int(11) DEFAULT NULL,
  `poolname` varchar(32) DEFAULT NULL,
  `unitprice` decimal(20,6) DEFAULT NULL,
  `unitpriceadd` decimal(20,6) DEFAULT NULL,
  `timebaseexp` int(11) DEFAULT NULL,
  `timebaseonline` int(11) DEFAULT NULL,
  `timeunitexp` int(11) DEFAULT NULL,
  `timeunitonline` int(11) DEFAULT NULL,
  `trafficunitdl` int(11) DEFAULT NULL,
  `trafficunitul` int(11) DEFAULT NULL,
  `trafficunitcomb` int(11) DEFAULT NULL,
  `inittimeexp` int(11) DEFAULT NULL,
  `inittimeonline` int(11) DEFAULT NULL,
  `initdl` bigint(20) DEFAULT NULL,
  `initul` bigint(20) DEFAULT NULL,
  `inittotal` bigint(20) DEFAULT NULL,
  `srvtype` int(11) DEFAULT NULL,
  `timeaddmodeexp` int(11) DEFAULT NULL,
  `timeaddmodeonline` int(11) DEFAULT NULL,
  `trafficaddmode` int(11) DEFAULT NULL,
  `monthly` int(11) DEFAULT NULL,
  `enaddcredits` int(11) DEFAULT NULL,
  `minamount` decimal(20,2) DEFAULT NULL,
  `minamountadd` decimal(20,2) DEFAULT NULL,
  `resetcounters` int(11) DEFAULT NULL,
  `pricecalcdownload` int(11) DEFAULT NULL,
  `pricecalcupload` int(11) DEFAULT NULL,
  `pricecalcuptime` int(11) DEFAULT NULL,
  `unitpricetax` decimal(20,6) DEFAULT NULL,
  `unitpriceaddtax` decimal(20,6) DEFAULT NULL,
  `enableburst` int(11) DEFAULT NULL,
  `dlburstlimit` bigint(20) DEFAULT NULL,
  `ulburstlimit` bigint(20) DEFAULT NULL,
  `dlburstthreshold` bigint(20) DEFAULT NULL,
  `ulburstthreshold` bigint(20) DEFAULT NULL,
  `dlbursttime` int(11) DEFAULT NULL,
  `ulbursttime` int(11) DEFAULT NULL,
  `enableservice` int(11) DEFAULT NULL,
  `dlquota` bigint(20) DEFAULT NULL,
  `ulquota` bigint(20) DEFAULT NULL,
  `combquota` bigint(20) DEFAULT NULL,
  `timequota` int(11) DEFAULT NULL,
  `priority` int(11) DEFAULT NULL,
  `nextsrvid` int(11) DEFAULT NULL,
  `dailynextsrvid` int(11) DEFAULT NULL,
  `disnextsrvid` int(11) DEFAULT NULL,
  `availucp` int(11) DEFAULT NULL,
  `renew` int(11) DEFAULT NULL,
  `carryover` int(11) DEFAULT NULL,
  `policymapdl` varchar(255) DEFAULT NULL,
  `policymapul` varchar(255) DEFAULT NULL,
  `custattr` text DEFAULT NULL,
  `gentftp` int(11) DEFAULT NULL,
  `cmcfg` varchar(255) DEFAULT NULL,
  `advcmcfg` text DEFAULT NULL,
  `addamount` decimal(20,2) DEFAULT NULL,
  `ignstatip` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `tmp_services`
--

INSERT INTO `tmp_services` (`srvid`, `srvname`, `descr`, `downrate`, `uprate`, `limitdl`, `limitul`, `limitcomb`, `limitexpiration`, `limituptime`, `poolname`, `unitprice`, `unitpriceadd`, `timebaseexp`, `timebaseonline`, `timeunitexp`, `timeunitonline`, `trafficunitdl`, `trafficunitul`, `trafficunitcomb`, `inittimeexp`, `inittimeonline`, `initdl`, `initul`, `inittotal`, `srvtype`, `timeaddmodeexp`, `timeaddmodeonline`, `trafficaddmode`, `monthly`, `enaddcredits`, `minamount`, `minamountadd`, `resetcounters`, `pricecalcdownload`, `pricecalcupload`, `pricecalcuptime`, `unitpricetax`, `unitpriceaddtax`, `enableburst`, `dlburstlimit`, `ulburstlimit`, `dlburstthreshold`, `ulburstthreshold`, `dlbursttime`, `ulbursttime`, `enableservice`, `dlquota`, `ulquota`, `combquota`, `timequota`, `priority`, `nextsrvid`, `dailynextsrvid`, `disnextsrvid`, `availucp`, `renew`, `carryover`, `policymapdl`, `policymapul`, `custattr`, `gentftp`, `cmcfg`, `advcmcfg`, `addamount`, `ignstatip`) VALUES
(0, 'Default service', '', 0, 0, 0, 0, 0, 0, 0, '', 1.000000, 0.000000, 2, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 1048576, 1048576, 1048576, 1048576, 10, 10, 0, 0, 0, 0, 0, 4, -1, -1, -1, 0, 0, 0, '512', '128', '', 0, '', '0', 1.00, 1),
(1, 'Access list - Mikrotik', '', 0, 0, 0, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(2, 'Card download limit 128 k', '500 MB download traffic', 131072, 131072, 1, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '0', '0', 1.00, 1),
(8, 'Postpaid online time', '', 1048576, 786432, 0, 0, 0, 0, 0, '', 0.991597, 0.000000, 2, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 1, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(10, 'Postpaid monthly flat + quotas', '', 1048576, 786432, 0, 0, 0, 0, 0, '', 15.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 1, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 104857600, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(11, 'Expired', '', 12288, 12288, 0, 0, 0, 0, 0, 'Expired', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(12, 'Access list - StarOS', '', 0, 0, 0, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(13, 'IAS expiration limit', '', 1048576, 786432, 0, 0, 0, 1, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(14, 'IAS uptime limit', '', 1048576, 786432, 0, 0, 0, 0, 1, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(15, 'IAS download limit', '', 1048576, 786432, 1, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(17, 'Prepaid expiration &amp; online time', '', 1048576, 131072, 0, 0, 0, 1, 1, '', 10.000000, 0.000000, 3, 0, 1, 30, 0, 0, 0, 1, 30, 0, 0, 0, 0, 2, 0, 0, 1, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 1, 1, 0, '', '', '', 0, '', '0', 1.00, 0),
(18, 'Email', '', 0, 0, 0, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(19, 'Prepaid monthly', '', 262144, 131072, 0, 0, 0, 1, 0, '', 10.000000, 0.100000, 3, 1, 1, 0, 500, 0, 0, 1, 0, 1000, 0, 0, 0, 0, 0, 0, 1, 0, 1.00, 1.00, 0, 1, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 11, -1, -1, 1, 1, 0, '', '', '', 0, '', '0', 1.00, 0),
(20, 'Card expiration + download limit', '', 524288, 131072, 1, 0, 0, 1, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(22, 'Card online time limit', '', 524288, 131072, 0, 0, 0, 0, 1, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(23, 'Card expiration limit', '1 hour card', 524288, 131072, 0, 0, 0, 1, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(25, 'Postpaid monthly 1 GB + overquotas', '', 524288, 131072, 1, 0, 0, 0, 0, '', 20.168067, 0.840336, 3, 1, 1, 0, 1024, 0, 0, 1, 0, 1024, 0, 0, 2, 0, 0, 0, 1, 1, 1.00, 1.00, 0, 1, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 1, 0, '', '', '', 0, '', '0', 1.00, 0),
(28, 'Cable postpaid 1024/768', '', 1048576, 786432, 0, 0, 0, 0, 0, '', 12.605042, 0.000000, 3, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 1, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 1, 'Main {\r\n  NetworkAccess 1;\r\n  MaxCPE 2;\r\n\r\n  ClassOfService  {\r\n    ClassID 1;\r\n    MaxRateDown 1024000;\r\n    MaxRateUp 1024000;\r\n    PrivacyEnable 0;\r\n  }\r\n}', '0', 1.00, 0),
(29, 'Cable prepaid 512/256', '', 524288, 262144, 0, 0, 0, 1, 0, '', 8.403361, 0.000000, 3, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 2, 0, 0, 1, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 1, 0, '', '', '', 1, '', '0', 1.00, 0),
(31, 'Disabled', '', 131072, 131072, 0, 0, 0, 0, 0, 'Expired', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(32, 'Exceeded quota', '', 131072, 131072, 0, 0, 0, 0, 0, '', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(48, 'SLN75-1YR', '75Mbps/Yearly', 76800000, 40960000, 0, 0, 0, 1, 0, 'pppoe', 10000.000000, 0.000000, 3, 1, 12, 8640, 0, 0, 0, 12, 8640, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1.00, 1.00, 1, 0, 0, 0, 0.000000, 0.000000, 0, 27852800, 27852800, 10485760, 20971520, 0, 0, 1, 0, 0, 0, 0, 8, 11, -1, 31, 1, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(50, 'SLN125-1YR', '100Mbps/yearly ', 102400000, 102400000, 0, 0, 0, 1, 0, 'nt.pppoe', 12000.000000, 0.000000, 3, 1, 12, 8640, 0, 0, 0, 12, 8640, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1.00, 1.00, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 8, 11, -1, 31, 1, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(51, 'Dhcp', '', 15974400, 31232000, 0, 0, 0, 1, 0, 'dhcp', 0.000000, 0.000000, 3, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(52, 'Home', '', 30720000, 30720000, 0, 0, 0, 0, 0, 'MTK', 0.000000, 0.000000, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, -1, -1, -1, 1, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(53, 'DC-1705', 'Darchula DHCP', 51200000, 51200000, 0, 0, 0, 1, 0, 'dhcp-darchula', 0.000000, 0.000000, 3, 0, 12, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 11, -1, 11, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(54, 'DC-1704', 'Darchula PPPoE', 51200000, 51200000, 0, 0, 0, 1, 0, 'pppoe-darchula', 150.000000, 0.000000, 3, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1.00, 1.00, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 11, -1, 11, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(55, 'SLN125-1MONTH', 'Monthly', 102400000, 102400000, 0, 0, 0, 1, 0, 'nt.pppoe', 1200.000000, 0.000000, 3, 1, 1, 720, 0, 0, 0, 1, 720, 0, 0, 0, 0, 2, 0, 0, 1, 0, 1.00, 1.00, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, 31, 1, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(56, 'SLN75-1MONTH', '1-Months', 76800000, 40960000, 0, 0, 0, 1, 0, 'SN1.pppoe', 1000.000000, 0.000000, 3, 1, 1, 720, 0, 0, 0, 1, 720, 0, 0, 0, 0, 2, 0, 0, 1, 0, 1.00, 1.00, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, 31, 1, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(57, 'SN75-1MONTH', '', 76800000, 76800000, 0, 0, 0, 1, 0, 'SN.pppoe', 1000.000000, 0.000000, 2, 1, 30, 720, 0, 0, 0, 30, 0, 0, 0, 0, 0, 2, 0, 0, 1, 0, 1.00, 1.00, 0, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(58, 'SN75-3MONTHs', '', 76800000, 76800000, 0, 0, 0, 1, 0, 'SN.pppoe', 2800.000000, 0.000000, 3, 1, 3, 23, 0, 0, 0, 3, 23, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1.00, 1.00, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(59, 'SN75-6MONTHs', '', 76800000, 76800000, 0, 0, 0, 1, 0, 'SN.pppoe', 5500.000000, 0.000000, 3, 0, 6, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1.00, 1.00, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0),
(60, 'SN75-12MONTHs', '', 76800000, 76800000, 0, 0, 0, 1, 0, 'SN.pppoe', 10000.000000, 0.000000, 3, 0, 12, 23, 0, 0, 0, 12, 23, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1.00, 1.00, 1, 0, 0, 0, 0.000000, 0.000000, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 11, -1, -1, 0, 0, 0, '', '', '', 0, '', '0', 1.00, 0);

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
  ADD PRIMARY KEY (`id`),
  ADD KEY `nas_nasname_index` (`nasname`);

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
  ADD KEY `radcheck_username_index` (`username`),
  ADD KEY `radcheck_username_attribute_index` (`username`,`attribute`);

--
-- Indexes for table `radpostauth`
--
ALTER TABLE `radpostauth`
  ADD PRIMARY KEY (`id`),
  ADD KEY `radpostauth_username_index` (`username`),
  ADD KEY `radpostauth_authdate_index` (`authdate`);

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
  ADD PRIMARY KEY (`nasname`),
  ADD UNIQUE KEY `rm_nas_nasname_unique` (`nasname`);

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
  ADD PRIMARY KEY (`srvname`),
  ADD UNIQUE KEY `rm_services_srvname_unique` (`srvname`);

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
  ADD PRIMARY KEY (`groupname`),
  ADD UNIQUE KEY `rm_usergroups_groupname_unique` (`groupname`);

--
-- Indexes for table `rm_users`
--
ALTER TABLE `rm_users`
  ADD PRIMARY KEY (`username`),
  ADD KEY `rm_users_owner_index` (`owner`),
  ADD KEY `rm_users_service_index` (`service`),
  ADD KEY `rm_users_groupname_index` (`groupname`);

--
-- Indexes for table `tmp_services`
--
ALTER TABLE `tmp_services`
  ADD PRIMARY KEY (`srvid`);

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
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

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
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1105;

--
-- AUTO_INCREMENT for table `radpostauth`
--
ALTER TABLE `radpostauth`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `radreply`
--
ALTER TABLE `radreply`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1197;

--
-- AUTO_INCREMENT for table `radusergroup`
--
ALTER TABLE `radusergroup`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=73;

--
-- AUTO_INCREMENT for table `rm_dynamic_rates`
--
ALTER TABLE `rm_dynamic_rates`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `rm_invoices`
--
ALTER TABLE `rm_invoices`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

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

--
-- Constraints for dumped tables
--

--
-- Constraints for table `rm_users`
--
ALTER TABLE `rm_users`
  ADD CONSTRAINT `fk_rm_users_service` FOREIGN KEY (`service`) REFERENCES `rm_services` (`srvname`) ON DELETE SET NULL ON UPDATE CASCADE;

DELIMITER $$
--
-- Events
--
CREATE DEFINER=`radius`@`%` EVENT `daily_cleanup_stale_users` ON SCHEDULE EVERY 1 DAY STARTS '2026-06-11 23:00:38' ON COMPLETION NOT PRESERVE ENABLE DO CALL radius_cleanup_orphans()$$

DELIMITER ;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
