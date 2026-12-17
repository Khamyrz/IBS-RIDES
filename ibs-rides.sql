-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 14, 2026 at 06:36 AM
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
-- Database: `ibs-rides`
--

-- --------------------------------------------------------

--
-- Table structure for table `account_activation_tokens`
--

CREATE TABLE `account_activation_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `account_relationships`
--

CREATE TABLE `account_relationships` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `parent_user_id` bigint(20) UNSIGNED NOT NULL,
  `child_user_id` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `account_relationships`
--

INSERT INTO `account_relationships` (`id`, `parent_user_id`, `child_user_id`, `created_at`) VALUES
(1, 1, 2, '2026-10-29 03:44:59'),
(2, 1, 3, '2026-10-29 03:50:50'),
(3, 1, 5, '2026-10-29 04:08:44'),
(4, 3, 6, '2026-10-29 07:09:00'),
(5, 1, 7, '2026-10-29 11:03:50'),
(7, 1, 27, '2026-11-06 09:20:02'),
(8, 1, 30, '2026-11-24 06:33:05'),
(9, 1, 31, '2026-12-07 04:12:25'),
(10, 1, 32, '2026-12-07 06:34:37'),
(11, 1, 33, '2026-12-09 06:34:42');

-- --------------------------------------------------------

--
-- Table structure for table `admin_audit_logs`
--

CREATE TABLE `admin_audit_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `actor_user_id` bigint(20) UNSIGNED NOT NULL,
  `action` varchar(100) NOT NULL,
  `entity_type` varchar(80) NOT NULL,
  `entity_id` bigint(20) UNSIGNED DEFAULT NULL,
  `details` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`details`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin_audit_logs`
--

INSERT INTO `admin_audit_logs` (`id`, `actor_user_id`, `action`, `entity_type`, `entity_id`, `details`, `created_at`) VALUES
(1, 1, 'organization.created', 'organization', 1, '{\"name\":\"IBS-RIDES\",\"automatic\":true}', '2026-10-29 03:44:59'),
(2, 1, 'organizational_unit.created', 'organizational_unit', 1, '{\"automatic\":true}', '2026-10-29 03:44:59'),
(3, 1, 'account.created', 'user', 2, '{\"role\":\"AXMA\"}', '2026-10-29 03:44:59'),
(4, 1, 'organizational_unit.created', 'organizational_unit', 2, '{\"automatic\":true}', '2026-10-29 03:50:50'),
(5, 1, 'account.created', 'user', 3, '{\"role\":\"AXMA\"}', '2026-10-29 03:50:50'),
(6, 1, 'account.created', 'user', 5, '{\"role\":\"CLB\"}', '2026-10-29 04:08:44'),
(7, 3, 'account.created', 'user', 6, '{\"role\":\"AEX\"}', '2026-10-29 07:09:00'),
(8, 1, 'account.created', 'user', 7, '{\"role\":\"CLP\"}', '2026-10-29 11:03:50'),
(10, 5, 'profile.photo_updated', 'user', 5, '[]', '2026-10-30 04:01:08'),
(12, 1, 'account.approved', 'user', 7, '{\"role\":\"CLP\"}', '2026-10-30 06:57:27'),
(13, 7, 'profile.photo_updated', 'user', 7, '[]', '2026-10-30 08:39:36'),
(14, 7, 'vehicle.created', 'vehicle', 1, '[]', '2026-10-31 07:53:56'),
(15, 7, 'vehicle.created', 'vehicle', 2, '[]', '2026-10-31 08:39:42'),
(16, 7, 'vehicle.created', 'vehicle', 3, '[]', '2026-10-31 09:25:58'),
(17, 1, 'vehicle.status_changed', 'vehicle', 3, '{\"status\":\"Approved\"}', '2026-10-31 09:26:33'),
(18, 7, 'rider.ringtone_uploaded', 'user', 7, '{\"extension\":\"wav\"}', '2026-11-04 06:01:46'),
(19, 7, 'rider.ringtone_updated', 'user', 7, '[]', '2026-11-04 06:01:59'),
(20, 7, 'rider.ringtone_updated', 'user', 7, '[]', '2026-11-04 06:01:59'),
(21, 7, 'rider.ringtone_updated', 'user', 7, '[]', '2026-11-04 06:02:00'),
(22, 7, 'rider.ringtone_cleared', 'user', 7, '[]', '2026-11-04 06:02:00'),
(23, 7, 'rider.ringtone_uploaded', 'user', 7, '{\"extension\":\"mp3\"}', '2026-11-04 07:17:12'),
(24, 7, 'rider.ringtone_cleared', 'user', 7, '[]', '2026-11-04 07:17:32'),
(39, 1, 'points.topped_up', 'user', 5, '{\"amount\":\"100.00\",\"note\":\"Points topped up\"}', '2026-11-05 03:55:14'),
(40, 1, 'points.topped_up', 'user', 7, '{\"amount\":\"100.00\",\"note\":\"Points topped up\"}', '2026-11-05 04:43:11'),
(41, 1, 'points.reverted', 'point_transaction', 14, '{\"reversal_id\":99,\"amount\":\"100.00\",\"note\":\"Reverted entry #14\"}', '2026-11-05 04:43:45'),
(42, 1, 'points.topped_up', 'user', 7, '{\"amount\":\"100.00\",\"note\":\"Points topped up\"}', '2026-11-05 04:45:48'),
(43, 1, 'points.topped_up', 'user', 5, '{\"amount\":\"10.00\",\"note\":\"Points topped up\"}', '2026-11-06 03:46:43'),
(44, 1, 'points.topped_up', 'user', 5, '{\"amount\":\"10.00\",\"note\":\"Due to your honesty\"}', '2026-11-06 08:30:54'),
(45, 1, 'points.reverted', 'point_transaction', 40, '{\"reversal_id\":160,\"amount\":\"10.00\",\"note\":\"Reverted entry #40\"}', '2026-11-06 08:31:33'),
(46, 1, 'points.reverted', 'point_transaction', 39, '{\"reversal_id\":161,\"amount\":\"5.00\",\"note\":\"Reverted entry #39\"}', '2026-11-06 08:47:03'),
(47, 1, 'account.created', 'user', 26, '{\"role\":\"AEX\"}', '2026-11-06 08:59:11'),
(48, 1, 'account.created', 'user', 27, '{\"role\":\"AEX\"}', '2026-11-06 09:20:02'),
(49, 1, 'points.topped_up', 'user', 7, '{\"amount\":\"5.00\",\"note\":\"Points topped up\"}', '2026-11-07 08:26:02'),
(55, 1, 'topup.channel_saved', 'topup_channel', 2, '{\"name\":\"Gcash\"}', '2026-11-09 05:12:20'),
(56, 5, 'topup.requested', 'topup_request', 3, '{\"amount\":\"3000.00\",\"reference\":\"CS20261109052213395472\"}', '2026-11-09 05:22:13'),
(57, 1, 'topup.completed', 'topup_request', 3, '{\"reference\":\"CS20261109052213395472\",\"points_awarded\":\"3000.00\",\"points_deducted\":\"0.00\",\"points_credited\":\"3000.00\"}', '2026-11-09 09:17:20'),
(58, 1, 'topup.channel_saved', 'topup_channel', 3, '{\"name\":\"Paymaya\"}', '2026-11-09 09:18:47'),
(59, 5, 'topup.requested', 'topup_request', 4, '{\"amount\":\"3000.00\",\"reference\":\"CS20261109094228231470\"}', '2026-11-09 09:42:28'),
(60, 1, 'topup.completed', 'topup_request', 4, '{\"reference\":\"CS20261109094228231470\",\"points_awarded\":\"3000.00\",\"points_deducted\":\"0.00\",\"points_credited\":\"3000.00\"}', '2026-11-09 09:43:22'),
(61, 1, 'points.reverted', 'point_transaction', 62, '{\"reversal_id\":221,\"amount\":\"3000.00\",\"note\":\"Reverted entry #62\"}', '2026-11-09 09:44:02'),
(62, 5, 'topup.requested', 'topup_request', 5, '{\"amount\":\"3000.00\",\"reference\":\"CS20261109095259996739\"}', '2026-11-09 09:52:59'),
(63, 1, 'topup.completed', 'topup_request', 5, '{\"reference\":\"CS20261109095259996739\",\"points_awarded\":\"3000.00\",\"points_deducted\":\"0.00\",\"points_credited\":\"3000.00\"}', '2026-11-09 09:53:11'),
(64, 1, 'points.reverted', 'point_transaction', 64, '{\"reversal_id\":223,\"amount\":\"3000.00\",\"note\":\"Reverted entry #64\"}', '2026-11-09 10:08:52'),
(65, 7, 'topup.requested', 'topup_request', 6, '{\"amount\":\"3000.00\",\"reference\":\"CS20261109104311264306\"}', '2026-11-09 10:43:11'),
(66, 1, 'topup.completed', 'topup_request', 6, '{\"reference\":\"CS20261109104311264306\",\"points_awarded\":\"3000.00\",\"points_deducted\":\"0.00\",\"points_credited\":\"3000.00\"}', '2026-11-09 10:43:28'),
(67, 1, 'points.reverted', 'point_transaction', 68, '{\"reversal_id\":231,\"amount\":\"3000.00\",\"note\":\"Reverted entry #68\"}', '2026-11-09 10:48:23'),
(68, 7, 'rider.ringtone_cleared', 'user', 7, '[]', '2026-11-10 02:51:20'),
(69, 7, 'rider.ringtone_updated', 'user', 7, '[]', '2026-11-10 02:51:21'),
(70, 7, 'rider.ringtone_uploaded', 'user', 7, '{\"extension\":\"mp3\"}', '2026-11-10 02:51:34'),
(71, 1, 'points.topped_up', 'user', 7, '{\"amount\":\"20.00\",\"note\":\"Points topped up\"}', '2026-11-10 02:59:12'),
(72, 1, 'points.topped_up', 'user', 7, '{\"amount\":\"50.00\",\"note\":\"Points topped up\"}', '2026-11-12 07:23:54'),
(73, 1, 'points.topped_up', 'user', 7, '{\"amount\":\"10.00\",\"note\":\"nindot kay performance\"}', '2026-11-20 04:32:22'),
(74, 7, 'topup.requested', 'topup_request', 7, '{\"amount\":\"3000.00\",\"reference\":\"CS20261120072923418416\"}', '2026-11-20 07:29:23'),
(75, 1, 'topup.completed', 'topup_request', 7, '{\"reference\":\"CS20261120072923418416\",\"points_awarded\":\"3000.00\",\"points_deducted\":\"0.00\",\"points_credited\":\"3000.00\"}', '2026-11-20 07:29:51'),
(76, 7, 'rider.ringtone_updated', 'user', 7, '[]', '2026-11-23 06:27:14'),
(77, 7, 'rider.ringtone_uploaded', 'user', 7, '{\"extension\":\"mp3\"}', '2026-11-23 06:27:32'),
(78, 7, 'rider.ringtone_updated', 'user', 7, '[]', '2026-11-23 06:27:33'),
(79, 7, 'rider.profile_updated', 'user', 7, '[]', '2026-11-23 07:19:56'),
(80, 1, 'vehicle.status_changed', 'vehicle', 2, '{\"status\":\"Approved\"}', '2026-11-24 06:25:35'),
(81, 1, 'vehicle.status_changed', 'vehicle', 1, '{\"status\":\"Approved\"}', '2026-11-24 06:26:26'),
(82, 1, 'organizational_unit.created', 'organizational_unit', 3, '{\"automatic\":true}', '2026-11-24 06:33:05'),
(83, 1, 'account.created', 'user', 30, '{\"role\":\"NAV\"}', '2026-11-24 06:33:05'),
(84, 7, 'topup.requested', 'topup_request', 8, '{\"amount\":\"100.00\",\"reference\":\"CS20261126035318950187\"}', '2026-11-26 03:53:18'),
(85, 1, 'topup.completed', 'topup_request', 8, '{\"reference\":\"CS20261126035318950187\",\"points_awarded\":\"100.00\",\"points_deducted\":\"0.00\",\"points_credited\":\"100.00\"}', '2026-11-26 05:14:28'),
(86, 1, 'points.reverted', 'point_transaction', 142, '{\"reversal_id\":455,\"amount\":\"100.00\",\"note\":\"Reverted by administrator\"}', '2026-11-26 05:14:39'),
(87, 1, 'vehicle_type.created', 'vehicle_type', NULL, '{\"name\":\"Tricycle\"}', '2026-11-26 05:36:12'),
(88, 1, 'account.status_changed', 'user', 30, '{\"status\":\"Disabled\"}', '2026-11-26 06:31:55'),
(89, 1, 'account.status_changed', 'user', 30, '{\"status\":\"Active\"}', '2026-11-26 06:32:03'),
(90, 5, 'rider.application_submitted', 'user', 5, '[]', '2026-11-27 08:09:10'),
(91, 30, 'rider.application_approved', 'user', 5, '[]', '2026-11-27 08:25:28'),
(92, 1, 'vehicle_type.created', 'vehicle_type', NULL, '{\"name\":\"Helicopter\"}', '2026-12-07 04:09:06'),
(93, 1, 'account.created', 'user', 31, '{\"role\":\"CLB\"}', '2026-12-07 04:12:25'),
(94, 1, 'account.approved', 'user', 31, '{\"role\":\"CLB\"}', '2026-12-07 04:12:27'),
(95, 31, 'rider.application_submitted', 'user', 31, '[]', '2026-12-07 04:15:20'),
(96, 1, 'topup.channel_saved', 'topup_channel', 4, '{\"name\":\"BDO\"}', '2026-12-07 05:06:09'),
(97, 1, 'topup.channel_saved', 'topup_channel', 3, '{\"name\":\"Paymaya\"}', '2026-12-07 05:28:34'),
(98, 1, 'account.status_changed', 'user', 30, '{\"status\":\"Suspended\"}', '2026-12-07 05:41:52'),
(99, 1, 'topup.channel_saved', 'topup_channel', 5, '{\"name\":\"RBV\"}', '2026-12-07 06:33:33'),
(100, 1, 'organizational_unit.created', 'organizational_unit', 4, '{\"automatic\":true}', '2026-12-07 06:34:37'),
(101, 1, 'account.created', 'user', 32, '{\"role\":\"NAV\"}', '2026-12-07 06:34:37'),
(102, 1, 'account.status_changed', 'user', 32, '{\"status\":\"Suspended\"}', '2026-12-07 06:34:43'),
(103, 1, 'account.created', 'user', 33, '{\"role\":\"CLB\"}', '2026-12-09 06:34:42'),
(104, 1, 'account.approved', 'user', 33, '{\"role\":\"CLB\"}', '2026-12-09 06:36:24'),
(105, 1, 'points.topped_up', 'user', 33, '{\"account_role\":\"CLB\",\"amount\":\"500.00\",\"note\":\"test\"}', '2026-12-09 06:37:22'),
(106, 1, 'account.status_changed', 'user', 32, '{\"status\":\"Active\"}', '2026-12-09 07:06:33'),
(107, 1, 'account.status_changed', 'user', 30, '{\"status\":\"Active\"}', '2026-12-09 07:06:42'),
(108, 1, 'account.pins_issued', 'user', 33, '[]', '2026-12-11 06:47:35'),
(109, 1, 'account.pins_issued', 'user', 5, '[]', '2026-12-11 06:48:12'),
(110, 1, 'account.pins_issued', 'user', 7, '[]', '2026-12-11 06:48:17'),
(111, 1, 'account.status_changed', 'user', 30, '{\"status\":\"Suspended\"}', '2026-12-11 06:51:46'),
(112, 1, 'account.pins_issued', 'user', 1, '[]', '2026-12-11 07:02:16'),
(113, 1, 'points.topped_up', 'user', 5, '{\"account_role\":\"CLB\",\"amount\":\"40.00\",\"note\":\"Points topped up\"}', '2026-12-14 02:11:48'),
(114, 1, 'points.topped_up', 'user', 5, '{\"account_role\":\"CLB\",\"amount\":\"5.00\",\"note\":\"Points topped up\"}', '2026-12-14 02:36:57'),
(115, 1, 'points.topped_up', 'user', 7, '{\"account_role\":\"CLP\",\"amount\":\"5.00\",\"note\":\"Points topped up\"}', '2026-12-14 02:37:20'),
(116, 1, 'points.topped_up', 'user', 7, '{\"account_role\":\"CLP\",\"amount\":\"5.00\",\"note\":\"Points topped up\"}', '2026-12-14 02:37:34'),
(117, 5, 'topup.requested', 'topup_request', 9, '{\"amount\":\"20.00\",\"reference\":\"CS20261214023857739839\"}', '2026-12-14 02:38:57'),
(118, 1, 'topup.completed', 'topup_request', 9, '{\"reference\":\"CS20261214023857739839\",\"points_awarded\":\"20.00\",\"points_deducted\":\"0.00\",\"points_credited\":\"20.00\"}', '2026-12-14 02:39:16'),
(119, 5, 'topup.requested', 'topup_request', 10, '{\"amount\":\"10.00\",\"reference\":\"CS20261214024315319482\"}', '2026-12-14 02:43:15');

-- --------------------------------------------------------

--
-- Table structure for table `admin_registration_state`
--

CREATE TABLE `admin_registration_state` (
  `id` tinyint(3) UNSIGNED NOT NULL,
  `admin_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `registered_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin_registration_state`
--

INSERT INTO `admin_registration_state` (`id`, `admin_user_id`, `registered_at`) VALUES
(1, 1, '2026-10-28 10:11:07');

-- --------------------------------------------------------

--
-- Table structure for table `auth_login_attempts`
--

CREATE TABLE `auth_login_attempts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `identity_hash` char(64) NOT NULL,
  `ip_hash` char(64) NOT NULL,
  `succeeded` tinyint(1) NOT NULL DEFAULT 0,
  `attempted_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `auth_login_attempts`
--

INSERT INTO `auth_login_attempts` (`id`, `identity_hash`, `ip_hash`, `succeeded`, `attempted_at`) VALUES
(1, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-28 10:11:22'),
(2, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-28 10:11:29'),
(3, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-28 10:11:32'),
(4, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-28 10:11:35'),
(5, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-28 10:11:36'),
(6, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-28 10:12:13'),
(7, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-28 10:17:09'),
(8, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-28 10:18:36'),
(9, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-28 10:18:46'),
(10, '5b71ec7f741d2f636f758132895b8b55492a38f1e1f71587977fbccd49be9cd0', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-28 10:19:14'),
(11, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-28 10:20:59'),
(12, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-28 10:24:23'),
(13, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-28 10:30:01'),
(14, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-28 10:43:44'),
(15, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 02:00:52'),
(16, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 02:01:01'),
(17, '852e7b941ea2052143c1b0a0f7b007a06c49c056312aac64e2649dc35d13f994', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 02:02:37'),
(18, '852e7b941ea2052143c1b0a0f7b007a06c49c056312aac64e2649dc35d13f994', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 02:03:20'),
(19, '852e7b941ea2052143c1b0a0f7b007a06c49c056312aac64e2649dc35d13f994', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 02:03:46'),
(20, '852e7b941ea2052143c1b0a0f7b007a06c49c056312aac64e2649dc35d13f994', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 02:04:10'),
(21, '852e7b941ea2052143c1b0a0f7b007a06c49c056312aac64e2649dc35d13f994', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 02:04:32'),
(22, '852e7b941ea2052143c1b0a0f7b007a06c49c056312aac64e2649dc35d13f994', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 02:04:49'),
(23, '852e7b941ea2052143c1b0a0f7b007a06c49c056312aac64e2649dc35d13f994', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 02:06:06'),
(24, '852e7b941ea2052143c1b0a0f7b007a06c49c056312aac64e2649dc35d13f994', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 02:06:38'),
(25, '852e7b941ea2052143c1b0a0f7b007a06c49c056312aac64e2649dc35d13f994', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 02:06:54'),
(26, '852e7b941ea2052143c1b0a0f7b007a06c49c056312aac64e2649dc35d13f994', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 02:08:02'),
(27, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 03:27:33'),
(28, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 03:44:29'),
(29, '85303c5d612ebda6fb85ec056f6f39e4bea869ff5bdeb9d52016bad22dc138a7', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 03:45:13'),
(30, '85303c5d612ebda6fb85ec056f6f39e4bea869ff5bdeb9d52016bad22dc138a7', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 03:45:17'),
(31, '85303c5d612ebda6fb85ec056f6f39e4bea869ff5bdeb9d52016bad22dc138a7', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 03:45:19'),
(32, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 03:45:26'),
(33, '85303c5d612ebda6fb85ec056f6f39e4bea869ff5bdeb9d52016bad22dc138a7', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 03:51:01'),
(34, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 04:05:01'),
(35, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 04:07:55'),
(36, 'd2f1927a621c536bf72d7694f17e3cab683b855a6f22b024804b02e0dff12cc1', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 04:12:41'),
(37, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 05:04:46'),
(38, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 05:11:41'),
(39, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 05:19:04'),
(40, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 05:41:32'),
(41, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 05:43:53'),
(42, '85303c5d612ebda6fb85ec056f6f39e4bea869ff5bdeb9d52016bad22dc138a7', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-29 07:07:30'),
(43, '85303c5d612ebda6fb85ec056f6f39e4bea869ff5bdeb9d52016bad22dc138a7', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 07:08:11'),
(44, '5fe5ae30287453b9812a30713406cacb5bf60b8f2649f191636046fc721724ce', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 07:09:29'),
(45, '85303c5d612ebda6fb85ec056f6f39e4bea869ff5bdeb9d52016bad22dc138a7', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 07:10:46'),
(46, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 07:23:17'),
(47, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 07:23:22'),
(48, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 07:23:31'),
(49, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 07:45:03'),
(50, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 07:46:15'),
(51, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 08:23:20'),
(52, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 09:28:36'),
(53, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 10:48:39'),
(54, '5fe5ae30287453b9812a30713406cacb5bf60b8f2649f191636046fc721724ce', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 10:49:59'),
(55, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 10:56:32'),
(56, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 11:04:05'),
(57, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 11:07:16'),
(58, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 11:09:43'),
(59, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-29 11:14:50'),
(60, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 02:03:37'),
(61, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 02:19:27'),
(62, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 02:44:19'),
(63, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 02:44:39'),
(64, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 04:00:54'),
(65, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 05:31:13'),
(66, '5fe5ae30287453b9812a30713406cacb5bf60b8f2649f191636046fc721724ce', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 05:56:31'),
(67, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 05:56:35'),
(68, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 06:55:38'),
(69, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 06:57:04'),
(70, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 06:57:20'),
(71, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 07:07:13'),
(72, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 07:46:49'),
(73, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 07:47:31'),
(74, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 08:10:47'),
(75, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 08:11:25'),
(76, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 08:34:30'),
(77, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 08:34:52'),
(78, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 08:34:59'),
(79, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 09:46:10'),
(80, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 09:46:33'),
(81, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 09:55:06'),
(82, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-30 11:00:44'),
(83, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 01:57:27'),
(84, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 06:46:22'),
(85, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 06:47:07'),
(86, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 07:41:23'),
(87, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-31 07:51:05'),
(88, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 07:51:11'),
(89, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 08:38:08'),
(90, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 08:38:24'),
(91, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 09:24:25'),
(92, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 09:25:01'),
(93, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 09:26:23'),
(94, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 10:03:32'),
(95, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 10:04:51'),
(96, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 10:37:12'),
(97, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-10-31 10:37:37'),
(98, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-10-31 10:37:41'),
(99, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 03:14:05'),
(100, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 03:14:47'),
(101, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 04:06:44'),
(102, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 04:07:20'),
(103, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 04:20:24'),
(104, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 04:21:42'),
(105, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 05:02:05'),
(106, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 05:02:31'),
(107, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 05:11:30'),
(108, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-02 05:12:46'),
(109, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 05:12:52'),
(110, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 06:35:43'),
(111, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 06:37:07'),
(112, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 06:59:15'),
(113, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 07:00:37'),
(114, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 07:11:29'),
(115, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 07:12:01'),
(116, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 07:26:06'),
(117, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 07:26:20'),
(118, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 08:12:12'),
(119, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-02 08:13:01'),
(120, 'd2f1927a621c536bf72d7694f17e3cab683b855a6f22b024804b02e0dff12cc1', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-03 06:14:33'),
(121, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-03 06:27:51'),
(122, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-03 06:48:46'),
(123, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-03 06:52:45'),
(124, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-03 06:55:31'),
(125, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-03 08:06:57'),
(126, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-04 01:51:31'),
(127, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-04 01:51:46'),
(128, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-04 04:18:57'),
(129, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-04 08:37:57'),
(130, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-05 01:57:26'),
(131, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-05 01:57:32'),
(132, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-05 02:02:39'),
(133, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-05 03:17:12'),
(134, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-05 04:42:57'),
(135, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-05 06:34:35'),
(136, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-05 06:37:38'),
(137, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-05 08:51:31'),
(138, 'e788ea2014693dcdb86767aceb3860a432fc626c6477a6c53016aff40726842b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-06 03:12:28'),
(139, '15fe495cf5f508a38ecc696318532800da425a22a416c1d346209d72a40776a3', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-06 03:27:16'),
(140, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-06 03:40:35'),
(141, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-06 03:46:08'),
(142, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-06 03:47:21'),
(143, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-06 08:03:00'),
(144, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-06 08:25:41'),
(145, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-06 08:30:16'),
(146, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-06 08:30:18'),
(147, '38f2056667e2b3c0def4f13bd70482acaba47af8b9d06a74c40ef4a617eaf21d', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-06 08:59:20'),
(148, '85303c5d612ebda6fb85ec056f6f39e4bea869ff5bdeb9d52016bad22dc138a7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-06 09:12:03'),
(149, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-06 09:12:36'),
(150, '5fe5ae30287453b9812a30713406cacb5bf60b8f2649f191636046fc721724ce', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-06 09:12:51'),
(151, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-06 09:19:07'),
(152, '75f4499b59200d38f057e967e297590ab2ebaad09283ddcb3e66ffb1f1a9f395', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-06 09:20:18'),
(153, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-07 03:00:54'),
(154, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-07 06:51:54'),
(155, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-07 08:25:47'),
(156, 'b66809be7877d75ed9d5a45ef1a215bef76ea3121ff741577798177079fec318', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-09 02:34:51'),
(157, '8afd2cf9ccfece16e808650ab784cadb7defd9bc36abe19a268ffc2a0132ff33', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-09 02:34:51'),
(158, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-09 03:36:06'),
(159, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-09 03:56:36'),
(160, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-09 07:51:47'),
(161, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-09 09:52:45'),
(162, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-09 10:23:04'),
(163, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-09 10:42:14'),
(164, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-10 02:35:03'),
(165, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-10 02:35:17'),
(166, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-10 02:35:45'),
(167, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-10 02:40:48'),
(168, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-10 02:40:56'),
(169, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-10 02:44:53'),
(170, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-10 02:44:59'),
(171, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-10 02:45:11'),
(172, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-10 02:45:40'),
(173, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-10 02:46:18'),
(174, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-10 07:31:50'),
(175, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-10 07:31:58'),
(176, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-10 08:15:21'),
(177, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-11 02:52:36'),
(178, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-11 03:16:20'),
(179, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-11 03:37:29'),
(180, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-11 03:37:36'),
(181, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-11 03:38:15'),
(182, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-11 03:43:05'),
(183, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-11 03:43:11'),
(184, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-11 04:05:30'),
(185, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-11 04:05:38'),
(186, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 02:42:33'),
(187, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 03:00:35'),
(188, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 03:13:00'),
(189, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 03:13:45'),
(190, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 03:24:01'),
(191, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 03:37:03'),
(192, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 03:37:53'),
(193, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 04:38:05'),
(194, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 04:38:19'),
(195, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 05:25:10'),
(196, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 05:29:33'),
(197, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 05:31:45'),
(198, '773503840d8d734615a10937fedf2d791e861186d52b21f89d02c2ddc2852b52', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-12 05:34:03'),
(199, '773503840d8d734615a10937fedf2d791e861186d52b21f89d02c2ddc2852b52', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-12 05:34:14'),
(200, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 05:34:50'),
(201, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 05:39:31'),
(202, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 06:17:47'),
(203, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 06:22:13'),
(204, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 06:42:07'),
(205, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-12 06:49:20'),
(206, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 06:49:25'),
(207, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-12 06:49:51'),
(208, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 06:49:56'),
(209, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 06:58:09'),
(210, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 07:13:39'),
(211, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 07:14:09'),
(212, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-12 07:23:12'),
(213, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 08:02:05'),
(214, '973dfe463ec85785f5f95af5ba3906eedb2d931c24e69824a89ea65dba4e813b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-12 09:33:05'),
(215, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 11:04:09'),
(216, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-12 11:04:17'),
(217, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-13 02:22:34'),
(218, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-13 02:23:01'),
(219, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-13 10:16:30'),
(220, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-13 10:36:47'),
(221, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-13 10:49:43'),
(222, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-13 10:49:50'),
(223, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-13 10:50:01'),
(224, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-14 06:21:28'),
(225, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-14 06:28:06'),
(226, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-14 06:34:23'),
(227, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-14 06:46:45'),
(228, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-14 06:57:13'),
(229, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-14 07:08:09'),
(230, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-14 07:49:56'),
(231, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-14 08:28:26'),
(232, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-14 08:29:13'),
(233, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-14 11:07:58'),
(234, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-16 02:21:31'),
(235, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-16 05:58:58'),
(236, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-16 09:51:48'),
(237, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-16 10:13:23'),
(238, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-16 10:47:38'),
(239, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-17 02:58:18'),
(240, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-17 03:13:04'),
(241, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-17 03:22:03'),
(242, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-17 03:27:52'),
(243, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-17 04:37:06'),
(244, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-17 06:22:04'),
(245, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-17 06:54:53'),
(246, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-17 07:01:06'),
(247, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-17 07:16:23'),
(248, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-18 03:03:43'),
(249, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-18 06:00:49'),
(250, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-18 06:40:44'),
(251, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-18 09:04:23'),
(252, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-18 09:35:43'),
(253, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-18 10:53:16'),
(254, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-19 01:49:30'),
(255, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-19 01:49:51'),
(256, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-19 04:47:27'),
(257, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-19 04:48:08'),
(258, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-19 05:59:14'),
(259, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-19 05:59:25'),
(260, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-19 06:04:28'),
(261, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-19 06:55:58'),
(262, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-19 08:28:53'),
(263, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-20 02:10:06'),
(264, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-20 02:26:04'),
(265, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-20 04:30:51'),
(266, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-20 04:32:05'),
(267, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-20 06:19:00'),
(268, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-20 07:00:31'),
(269, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-20 07:02:55'),
(270, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-20 07:03:11'),
(271, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-20 09:03:41'),
(272, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-20 09:12:47'),
(273, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-20 09:30:23'),
(274, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-21 01:46:34'),
(275, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-21 03:03:04'),
(276, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-21 05:48:23'),
(277, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-21 06:59:57'),
(278, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-21 07:12:43'),
(279, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-21 07:37:56'),
(280, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-21 07:58:48'),
(281, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-21 10:45:58'),
(282, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-22 05:42:00'),
(283, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-23 02:25:37'),
(284, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-23 03:48:27'),
(285, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-23 03:49:04'),
(286, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-23 03:56:52'),
(287, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-23 07:47:37'),
(288, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-23 09:15:12'),
(289, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-23 09:16:40'),
(290, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-23 09:19:23'),
(291, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-23 11:47:50'),
(292, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-23 11:47:57'),
(293, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-23 11:48:03'),
(294, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-23 12:04:20'),
(295, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-23 12:27:24'),
(296, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-24 01:45:27'),
(297, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-24 01:45:32'),
(298, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-24 01:59:52'),
(299, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-24 03:23:50');
INSERT INTO `auth_login_attempts` (`id`, `identity_hash`, `ip_hash`, `succeeded`, `attempted_at`) VALUES
(300, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-24 04:56:58'),
(301, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-24 05:26:49'),
(302, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-24 06:25:20'),
(303, 'aa3c80331c92db6d0c033751ca4bd4cec1698fa722342e3bd9afd05180559d0c', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-24 06:33:25'),
(304, 'aa3c80331c92db6d0c033751ca4bd4cec1698fa722342e3bd9afd05180559d0c', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-24 06:33:31'),
(305, '8d9e7e4abee86b0cf5f61a2d6775cd802d3da579f8761bd126bc2c32858f5a8a', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-24 06:33:41'),
(306, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-24 06:33:50'),
(307, '28af5f2fa3ea4eba32d753ba3531a13e3fe55428d513154b2c4cdf30442b95c9', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-24 06:34:19'),
(308, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-24 07:19:33'),
(309, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-25 03:00:04'),
(310, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-25 03:00:25'),
(311, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-25 03:09:16'),
(312, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-25 03:10:59'),
(313, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-25 03:18:12'),
(314, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-25 03:20:36'),
(315, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-25 03:47:49'),
(316, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-25 03:57:19'),
(317, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-25 04:38:30'),
(318, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-25 10:47:39'),
(319, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 01:58:54'),
(320, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-26 01:58:59'),
(321, '85303c5d612ebda6fb85ec056f6f39e4bea869ff5bdeb9d52016bad22dc138a7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-26 01:59:52'),
(322, '85303c5d612ebda6fb85ec056f6f39e4bea869ff5bdeb9d52016bad22dc138a7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-26 02:03:46'),
(323, '5fe5ae30287453b9812a30713406cacb5bf60b8f2649f191636046fc721724ce', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 02:08:29'),
(324, '5fe5ae30287453b9812a30713406cacb5bf60b8f2649f191636046fc721724ce', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-26 02:08:34'),
(325, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-11-26 02:11:37'),
(326, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-26 02:11:47'),
(327, '5fe5ae30287453b9812a30713406cacb5bf60b8f2649f191636046fc721724ce', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-26 03:44:19'),
(328, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-26 03:45:28'),
(329, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-26 04:06:39'),
(330, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-26 05:03:33'),
(331, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-26 05:23:39'),
(332, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-26 05:35:46'),
(333, '5fe5ae30287453b9812a30713406cacb5bf60b8f2649f191636046fc721724ce', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-26 05:36:48'),
(334, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-26 08:51:51'),
(335, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-26 09:20:23'),
(336, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 09:55:11'),
(337, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 09:55:15'),
(338, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 09:55:17'),
(339, '65e86debc22ec913e7e2976118680b6dcb3269f5db563dbee81c3a34f022cfb3', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 10:05:58'),
(340, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 10:08:34'),
(341, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 10:09:33'),
(342, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 10:14:45'),
(343, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 10:15:31'),
(344, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 10:15:32'),
(345, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-11-26 10:16:56'),
(346, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-27 01:50:03'),
(347, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-27 03:24:11'),
(348, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-27 03:24:16'),
(349, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-27 03:24:18'),
(350, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-27 03:40:00'),
(351, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-27 05:13:22'),
(352, '28af5f2fa3ea4eba32d753ba3531a13e3fe55428d513154b2c4cdf30442b95c9', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-27 05:20:29'),
(353, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-27 05:24:11'),
(354, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-27 05:40:22'),
(355, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-27 05:56:50'),
(356, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-27 06:04:43'),
(357, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-27 09:47:14'),
(358, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-30 06:27:27'),
(359, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-30 07:36:41'),
(360, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-11-30 08:03:20'),
(361, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-30 09:13:42'),
(362, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-30 09:28:41'),
(363, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-30 11:05:52'),
(364, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-30 11:27:15'),
(365, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-11-30 11:29:22'),
(366, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-01 01:38:17'),
(367, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-01 02:22:03'),
(368, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-01 02:42:37'),
(369, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-01 07:18:42'),
(370, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-01 07:41:13'),
(371, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-01 08:59:55'),
(372, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-01 10:24:26'),
(373, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-12-01 10:24:31'),
(374, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-01 10:24:36'),
(375, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 02:47:50'),
(376, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 02:48:15'),
(377, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 03:24:12'),
(378, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 04:20:33'),
(379, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-12-02 04:40:16'),
(380, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 04:40:19'),
(381, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 06:45:55'),
(382, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 06:46:08'),
(383, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 09:26:22'),
(384, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 09:26:29'),
(385, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 09:45:26'),
(386, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 09:45:35'),
(387, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 10:54:30'),
(388, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-02 10:54:42'),
(389, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-03 03:15:34'),
(390, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-03 03:15:59'),
(391, '28af5f2fa3ea4eba32d753ba3531a13e3fe55428d513154b2c4cdf30442b95c9', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-03 05:51:37'),
(392, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-03 07:44:50'),
(393, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-03 07:45:20'),
(394, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-03 09:22:55'),
(395, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-03 09:23:00'),
(396, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-03 10:18:49'),
(397, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-03 10:56:18'),
(398, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-04 02:14:44'),
(399, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-04 06:07:22'),
(400, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-04 07:28:07'),
(401, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-04 07:28:15'),
(402, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-04 08:26:43'),
(403, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-04 08:26:52'),
(404, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-05 03:35:11'),
(405, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-05 03:35:30'),
(406, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-05 04:25:21'),
(407, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-05 04:46:04'),
(408, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-05 09:35:22'),
(409, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-05 09:35:30'),
(410, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-06 03:23:06'),
(411, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-06 03:25:04'),
(412, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-06 03:25:36'),
(413, 'a3e51c10d02e3eda024b396cccd3bc6da4fe07aafa5baf5ff0dd72059c142d90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 02:03:45'),
(414, '8a9651cddafa2ed9f3bd3618870dd3d67601e343171268d11f5c0a94a242e87b', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 02:03:49'),
(415, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 02:10:43'),
(416, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 03:25:59'),
(417, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 04:08:07'),
(418, '42cbe7eebb412bbcd5b566945df59f67962106041ae7ea39f5bc6ee99307c19e', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 04:12:39'),
(419, '28af5f2fa3ea4eba32d753ba3531a13e3fe55428d513154b2c4cdf30442b95c9', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 04:15:44'),
(420, '6a5f24a576ceba71132a1b31f7631da69dd473506d90c39ae10afc804f971347', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 04:50:58'),
(421, 'e3eb974cc36f3842ff3496e8ed1a22809151de62e6936787d049f473dc4cee00', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 06:25:51'),
(422, 'e3eb974cc36f3842ff3496e8ed1a22809151de62e6936787d049f473dc4cee00', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 06:28:12'),
(423, '1afbfbdd103698e64eea436c65b3b73a2619eb596fc5bd5e330eb74edfb21c68', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 06:29:04'),
(424, '1afbfbdd103698e64eea436c65b3b73a2619eb596fc5bd5e330eb74edfb21c68', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 06:29:13'),
(425, '1afbfbdd103698e64eea436c65b3b73a2619eb596fc5bd5e330eb74edfb21c68', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 06:31:08'),
(426, '1afbfbdd103698e64eea436c65b3b73a2619eb596fc5bd5e330eb74edfb21c68', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 06:32:04'),
(427, '1afbfbdd103698e64eea436c65b3b73a2619eb596fc5bd5e330eb74edfb21c68', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 06:32:11'),
(428, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 06:32:41'),
(429, 'edba248c32115ebb2f34095a0837e3ed8f12a6aa74e7fd65427cd0a02f840a52', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 06:34:51'),
(430, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 06:35:24'),
(431, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 06:36:55'),
(432, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 09:07:39'),
(433, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 09:13:53'),
(434, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-07 09:17:29'),
(435, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 09:36:35'),
(436, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 09:46:06'),
(437, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 09:49:30'),
(438, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 10:32:52'),
(439, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-07 10:34:58'),
(440, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-08 02:50:56'),
(441, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-08 02:51:02'),
(442, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-08 06:39:16'),
(443, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-08 06:40:20'),
(444, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-09 02:11:01'),
(445, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-09 02:15:10'),
(446, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-09 03:27:26'),
(447, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-09 06:32:37'),
(448, '1e2477904ef20e9ba029f16961913fc5b11849f43a12cfa8f4b1e368eb23916c', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-09 06:35:37'),
(449, '1e2477904ef20e9ba029f16961913fc5b11849f43a12cfa8f4b1e368eb23916c', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-09 06:35:49'),
(450, '1e2477904ef20e9ba029f16961913fc5b11849f43a12cfa8f4b1e368eb23916c', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-09 06:36:28'),
(451, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-09 06:42:35'),
(452, '1e2477904ef20e9ba029f16961913fc5b11849f43a12cfa8f4b1e368eb23916c', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 0, '2026-12-09 06:55:41'),
(453, '1e2477904ef20e9ba029f16961913fc5b11849f43a12cfa8f4b1e368eb23916c', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-09 06:56:20'),
(454, '1afbfbdd103698e64eea436c65b3b73a2619eb596fc5bd5e330eb74edfb21c68', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-09 07:07:02'),
(455, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-09 07:09:21'),
(456, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-09 07:09:54'),
(457, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-09 11:01:27'),
(458, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-10 02:34:15'),
(459, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-10 02:35:25'),
(460, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-10 06:19:47'),
(461, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-10 07:41:57'),
(462, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-11 02:21:19'),
(463, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-11 02:21:29'),
(464, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-11 05:08:32'),
(465, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-11 05:53:01'),
(466, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-12-11 05:53:13'),
(467, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-11 06:03:55'),
(468, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-11 06:31:54'),
(469, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-11 06:41:29'),
(470, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-11 07:08:07'),
(471, '9c639bd7b8569c87190fb6579913eba2080eaaea027d6813f4c6cc9a57ce5885', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-11 07:08:19'),
(472, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-11 09:43:21'),
(473, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-12 02:43:55'),
(474, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-12 08:34:51'),
(475, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-12 08:35:21'),
(476, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-12 08:40:48'),
(477, 'd74f4ae1ad7f26785613310bc0cc4106abe6334dcfb6125f29f79d674c593d80', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-14 02:08:46'),
(478, '0296c0c3d9c2e4c9637edde92bab56955ec633677653ec88c541f3091ff4dc90', 'eff8e7ca506627fe15dda5e0e512fcaad70b6d520f37cc76597fdb4f2d83a1a3', 1, '2026-12-14 02:09:49'),
(479, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-14 02:11:08'),
(480, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-14 02:53:27'),
(481, '7af3af0cbd60a2bdc3d6190ef9ba98c386b2a1d2722ffaa8afefd38238fb7b8d', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-12-14 04:07:56'),
(482, '7af3af0cbd60a2bdc3d6190ef9ba98c386b2a1d2722ffaa8afefd38238fb7b8d', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 0, '2026-12-14 04:08:36'),
(483, '6fc12f50666cede26098c4de89d085c5792861aedd7824b989c699838fbfc7b7', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-14 04:52:40'),
(484, '9c639bd7b8569c87190fb6579913eba2080eaaea027d6813f4c6cc9a57ce5885', '12ca17b49af2289436f303e0166030a21e525d266e209267433801a8fd4071a0', 1, '2026-12-14 04:52:56');

-- --------------------------------------------------------

--
-- Table structure for table `auth_sessions`
--

CREATE TABLE `auth_sessions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `active_role` varchar(20) DEFAULT NULL,
  `token_hash` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `revoked_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `auth_sessions`
--

INSERT INTO `auth_sessions` (`id`, `user_id`, `active_role`, `token_hash`, `expires_at`, `revoked_at`, `created_at`) VALUES
(1, 1, NULL, 'e5d13d42d7dd6fe7d404e523dd972eb5036be2fc624774981db75320387056c4', '2026-10-28 22:11:07', NULL, '2026-10-28 10:11:07'),
(2, 1, NULL, 'a5383816015566ff9deba93525186904e7fc34c43292e3a4de8a91ed19edec35', '2026-10-28 22:11:22', NULL, '2026-10-28 10:11:22'),
(3, 1, NULL, 'c8a19e3aa1f1b73a3e8dd3ff5b003a6b9f92b6b6c70d47fd1ec2c3b7fa8d7aaf', '2026-10-28 22:12:13', NULL, '2026-10-28 10:12:13'),
(4, 1, NULL, '8b673791dd5d99b12665527549521f3889bd996b9575bd4a3d5debf51e2a3398', '2026-10-28 22:17:09', NULL, '2026-10-28 10:17:09'),
(5, 1, NULL, 'f7b923aeced2f03047c12a42fee2474bc10e059ae605047de73887dffeb58fb9', '2026-10-28 22:18:36', NULL, '2026-10-28 10:18:36'),
(6, 1, NULL, 'f20ea384c4df7d0c0177e46995db26f4605e16a342701e5bfabe951314720277', '2026-10-28 22:18:46', NULL, '2026-10-28 10:18:46'),
(8, 1, NULL, 'b48cd092dee7ce4c5fdd664df3beaac81dba4d97eb87ad37b57f8d6072c7feb7', '2026-10-28 22:20:59', NULL, '2026-10-28 10:20:59'),
(9, 1, NULL, 'dd0b8d16a72affe9505782c0fd6d23a066929d6e6742cf48ca661bbf6425d706', '2026-10-28 22:24:23', NULL, '2026-10-28 10:24:23'),
(10, 1, NULL, '3287160807145dfce00fd9ab40d8fd1d910ddad08a47d61f0aaec04ba758ec32', '2026-10-28 22:30:01', '2026-10-28 10:43:01', '2026-10-28 10:30:01'),
(11, 1, NULL, 'a061a70505a9234642c3f284291bebaceacc9eaec4ba9ad9df5d5690790df654', '2026-10-28 22:43:44', '2026-10-28 10:45:27', '2026-10-28 10:43:44'),
(12, 1, NULL, '545769084e7527aee64190d7a747af0640f197403aea9e47b5ab29b791a1650a', '2026-10-29 14:01:01', '2026-10-29 02:01:06', '2026-10-29 02:01:01'),
(13, 1, NULL, 'f89bcc6b093dfd623f21df2ab12977c600cb4905410b9eb9786943fc91bac0bd', '2026-10-29 15:27:33', '2026-10-29 03:30:41', '2026-10-29 03:27:33'),
(14, 1, NULL, 'c0753fbd53e9ee11c1537aeefc92e39f1d4fcc4c097664d5a4a506264932bd8b', '2026-10-29 15:44:29', '2026-10-29 03:45:07', '2026-10-29 03:44:29'),
(15, 1, NULL, '76e0265d0285730cc65d4b035d199f1b2fc1425cd4f82bb14a4105635a41c351', '2026-10-29 15:45:26', '2026-10-29 03:50:53', '2026-10-29 03:45:26'),
(16, 3, NULL, 'd707b2b480b428eb327dd541e08ddb1e02a6f3ce0060a444b4b7d767d13cf302', '2026-10-29 15:51:01', '2026-10-29 04:07:48', '2026-10-29 03:51:01'),
(17, 1, NULL, 'd063b591c4a02b23dfb0f6a94cb3281428e11ba8095f42d388a8024a3f2ab3bc', '2026-10-29 16:05:01', '2026-10-29 05:20:22', '2026-10-29 04:05:01'),
(18, 1, NULL, 'af239059d282f6208fb171b7a6ae7bf6d5fcc10a2cb8c9f725b4f204224da0ff', '2026-10-29 16:07:55', '2026-10-29 05:15:55', '2026-10-29 04:07:55'),
(19, 5, NULL, '802c09ba5f29a4e982c5ce19378d7145d0db5a32faaf607d4876a98bed31706f', '2026-10-29 17:04:46', NULL, '2026-10-29 05:04:46'),
(20, 5, NULL, 'f543a12653e4d4b208a2badbfeaad425b5b5029a8f9250122fe1f3f0d18a0a72', '2026-10-29 17:11:41', NULL, '2026-10-29 05:11:41'),
(21, 5, NULL, 'a31242a0a7e7dbf5a37d5ad20b8f3edc19e505f3a38055fed1eb959d2885ecda', '2026-10-29 17:19:04', NULL, '2026-10-29 05:19:04'),
(22, 5, NULL, 'e5d099748d88fa89cbcd6a91729b85254d05b12ee8381471c7f9e93b0b3667af', '2026-10-29 17:41:32', '2026-10-29 05:41:36', '2026-10-29 05:41:32'),
(23, 5, NULL, 'a55689aab26b940498bb6a0a92c1b4d5f9e8deec8ef98f6404d11f65aa015807', '2026-10-29 17:43:54', '2026-10-29 05:43:54', '2026-10-29 05:43:54'),
(24, 3, NULL, 'a7dd6ca02dbd9c01d4b7bab499153a35ba824fa8832383c40eab260c04948dd2', '2026-10-29 19:08:11', '2026-10-29 07:09:09', '2026-10-29 07:08:11'),
(25, 6, NULL, 'cfb9d0a963c298a6c348a1e4f0fafe755917176067037757def971ae0863213d', '2026-10-29 19:09:29', '2026-10-29 07:10:24', '2026-10-29 07:09:29'),
(26, 3, NULL, 'eb6bae08c09f0663969784dac4208f626a40a658d41ec066eaba93473ba779d4', '2026-10-29 19:10:46', '2026-10-29 07:11:14', '2026-10-29 07:10:46'),
(27, 1, NULL, '5991c88e355f95e48fa075566b17d8bd651f642e5dbac49b86816c29945f64e0', '2026-10-29 19:23:17', '2026-10-29 07:23:17', '2026-10-29 07:23:17'),
(28, 1, NULL, '88da7439eed5fe13416942d49b9639551a1e124847f0981eeb5325084bc91f17', '2026-10-29 19:23:22', '2026-10-29 07:23:22', '2026-10-29 07:23:22'),
(29, 5, NULL, 'b519ce5fea44734b900a9bcc5c27383ca337a9838950ce6646b61d29b34caaf8', '2026-10-29 19:23:31', NULL, '2026-10-29 07:23:31'),
(30, 5, NULL, '7b73655a90386848bbafea4853aef2f226424c2b3aea78ae050be69ce2955d09', '2026-10-29 19:45:03', '2026-10-29 07:45:55', '2026-10-29 07:45:03'),
(31, 5, NULL, 'c70f723bbb1f697fc706511e9e0930b8aa395cc60d54b689f0530488f5d0ce54', '2026-10-29 19:46:15', NULL, '2026-10-29 07:46:15'),
(32, 5, NULL, '8a7e33cad8ac370637965c0e78e9bfbcabd09feaa09931d9ab37730166488171', '2026-10-29 20:23:20', NULL, '2026-10-29 08:23:20'),
(33, 5, NULL, 'db6461c4b790b7af000d5f949fc975f7c9c5fed91a55e6aef450dc2d7a641812', '2026-10-29 21:28:36', NULL, '2026-10-29 09:28:36'),
(34, 5, NULL, '0dd15f45f1d919671ad2081f723fe8946cba7f29d70607b407b1448aa978f8d0', '2026-10-29 22:48:39', NULL, '2026-10-29 10:48:39'),
(35, 6, NULL, 'd499c514a4f0552b8c15c4754f68f55cb6072173b03c90c7f9746af2a2754529', '2026-10-29 22:49:59', '2026-10-29 10:49:59', '2026-10-29 10:49:59'),
(36, 1, NULL, 'd988794f2ef8339bf8bcc52705a149ad61d0dc2ddf0a7c3877c08dab56ef8fb6', '2026-10-29 22:56:32', NULL, '2026-10-29 10:56:32'),
(37, 7, NULL, '180fa876bcde8ac2bb50a893bc6da971c58eafafb116d45e1e44eefca2ae51e4', '2026-10-29 23:04:05', NULL, '2026-10-29 11:04:05'),
(38, 5, NULL, '7d1784c92e66ef07af75256e50070a2e9363449af38fc613ac4cafb11f8dcf5b', '2026-10-29 23:07:16', NULL, '2026-10-29 11:07:16'),
(39, 5, NULL, '3b1e2d3c93f9229d3d70b8df618221ab011db4240b36876a4b62354301cf8a88', '2026-10-29 23:09:43', NULL, '2026-10-29 11:09:43'),
(40, 5, NULL, 'faef33b9a47f9a2c6dcf26bb4b5e9e0c33f197ca0298e7038326c83a0b0d3573', '2026-10-29 23:14:50', '2026-10-29 11:18:14', '2026-10-29 11:14:50'),
(42, 1, NULL, 'eaea435d9c5df989eaffc56baaa538c7d46f729e03336158f07324c4d15b3a09', '2026-10-30 14:19:27', NULL, '2026-10-30 02:19:27'),
(43, 1, NULL, 'b651948a85857a5fb16dd4a2b0388aa8380faab6abd451e37e0965e1976360a2', '2026-10-30 14:44:19', NULL, '2026-10-30 02:44:19'),
(44, 1, NULL, 'c636a95fa45469aecf655a555d7b759f3eb188c07e8c0abbf5b063950fa5b4bc', '2026-10-30 14:44:39', '2026-10-30 04:04:42', '2026-10-30 02:44:39'),
(49, 6, NULL, '5f84e9f69d92a474796ec660a80182b927ced462110f0a4145c0495964800415', '2026-10-30 17:56:31', '2026-10-30 05:56:31', '2026-10-30 05:56:31'),
(52, 7, NULL, '6fc4908bf12dad69155c26efcaff2260399831a4ef30123191a91be5114c1915', '2026-10-30 18:57:04', '2026-10-30 07:06:15', '2026-10-30 06:57:04'),
(53, 1, NULL, 'c3335db3f62d5eef6e384fe630136848ac806439136fa08a71f2be3bc1a4117d', '2026-10-30 18:57:20', '2026-10-30 09:54:54', '2026-10-30 06:57:20'),
(60, 1, NULL, '6a6fc871bf527be1846120f8e9c59773379a20b5152ed996403b88fb1e7a3431', '2026-10-30 20:34:52', '2026-10-30 08:34:52', '2026-10-30 08:34:52'),
(63, 5, NULL, '472acd489c40289229c4ee9d5a4484709e8c3fa234f44bd86f3f1bc0e42c195d', '2026-10-30 10:52:38', '2026-10-30 09:03:57', '2026-10-30 08:52:38'),
(64, 7, NULL, '8a48a3a48e1a8911aae9f132fc77900240a4cde9808a0473c67be0e547b8d80e', '2026-10-30 10:52:58', '2026-10-30 09:03:57', '2026-10-30 08:52:58'),
(67, 1, NULL, 'ce190975cc02cd492dd724eab409ae5fb65cf3d99c8548460f36cb14b874d58b', '2026-10-30 21:55:06', '2026-10-30 09:55:19', '2026-10-30 09:55:06'),
(70, 5, NULL, 'ad64b89500afbcad64d60633df8e294d6c0d5f896e5546de1708d4c9e31862d4', '2026-10-30 10:36:44', '2026-10-30 10:07:05', '2026-10-30 10:06:44'),
(71, 7, NULL, 'f8168b2ca45b3726247598beefe32c9f981c83413a63c858d955f1263c611087', '2026-10-30 10:36:44', '2026-10-30 10:07:05', '2026-10-30 10:06:44'),
(76, 5, NULL, 'e1d6749fdd16662807c1809aad3cb4879fce6cdfe7058cb423eb1bfb7ab292f3', '2026-10-30 23:00:44', NULL, '2026-10-30 11:00:44'),
(80, 5, NULL, 'dc663d0a2bab553c2e299be617e618278747e5f6e6fb334d2f948537673eeee0', '2026-10-31 18:46:23', '2026-10-31 06:46:56', '2026-10-31 06:46:23'),
(86, 5, NULL, 'e71ba14b1b49e6548372fefdc664b4fde88b0fb44aacc7de4b394a4f67e3b40a', '2026-10-31 20:38:08', NULL, '2026-10-31 08:38:08'),
(87, 7, NULL, 'bec768edae1a53231261a0981f8c4c6d002a01ca6587b212caa891d158ac8058', '2026-10-31 20:38:24', NULL, '2026-10-31 08:38:24'),
(90, 5, NULL, '2773fa94da1700a4b21ce24761e3dac227421b81a815ce7c5b5e2a1c8d372ac8', '2026-10-31 21:24:25', NULL, '2026-10-31 09:24:25'),
(91, 7, NULL, '2c7b0e18b72a6551b181fb523bf74faba716db3d3f8c4cf96f1fdf15d2dd70dc', '2026-10-31 21:25:02', NULL, '2026-10-31 09:25:02'),
(92, 1, NULL, '02a192baeefa38d826b23e8bfafc077ed916ccafedfa838c0880c710b498fecd', '2026-10-31 21:26:23', NULL, '2026-10-31 09:26:23'),
(93, 5, NULL, '33a0303cb915f29db8208d6fe02e74f8ed3b43e1500e6b337d01d56e32011a09', '2026-10-31 22:03:32', NULL, '2026-10-31 10:03:32'),
(94, 7, NULL, '2c0aa9ebb88d311cc7c8858fde9d50e960ef90cdea3501d8bb8c110ba5ffd98c', '2026-10-31 22:04:51', NULL, '2026-10-31 10:04:51'),
(99, 5, NULL, '7ad54944d911ebeee19b16d636c37ed4d1557eb3c9f39181e24ca6ecf1f1f309', '2026-10-31 22:37:12', NULL, '2026-10-31 10:37:12'),
(100, 7, NULL, '8d1cd5ccb2535032cd095d9be58ef7242fc3d358388b2e7005e47afd78872448', '2026-10-31 22:37:41', NULL, '2026-10-31 10:37:41'),
(109, 5, NULL, 'ed5c821bfc7345b2ffdfde5f4558ea191ecf846e7d5eb3e748180f82d7492c18', '2026-11-02 15:14:05', NULL, '2026-11-02 03:14:05'),
(110, 7, NULL, '52664c98e50655fd616f9c6707e64cb2b25b4343fb69f037ec9d003bfdc5c63d', '2026-11-02 15:14:47', NULL, '2026-11-02 03:14:47'),
(111, 5, NULL, '14b3b27d6578ee93aecccb6aef50c3a714670ae55af3889386145a263ca72110', '2026-11-02 05:19:09', '2026-11-02 03:33:06', '2026-11-02 03:19:09'),
(112, 7, NULL, '3ff18f5de35154e0b9ffb997f9da3b36c38203860a2ea8ac923526c9a39938a8', '2026-11-02 05:19:09', '2026-11-02 03:33:06', '2026-11-02 03:19:09'),
(115, 5, NULL, 'f7577290a143938cdebcb663459166ab572835dd69effb40bac40b3bc2692860', '2026-11-02 16:06:44', NULL, '2026-11-02 04:06:44'),
(116, 7, NULL, 'f47e43ffe5b78ab87066305499a427a40cb72e23f32016dd3bd8fd943997495a', '2026-11-02 16:07:20', NULL, '2026-11-02 04:07:20'),
(117, 5, NULL, 'adb33995bcc07e220d2afc039c2e219cf240fa4d6085b63fdb1c296570507865', '2026-11-02 16:20:24', NULL, '2026-11-02 04:20:24'),
(118, 7, NULL, '10742d0623878c0824b5b408e92d3ec90d265d838bd253d81460a5cad4ed8dcf', '2026-11-02 16:21:42', NULL, '2026-11-02 04:21:42'),
(119, 5, NULL, '0892cce5359dff0d8ee3370d16a6059d8dfd1b5ff79ebfaa633533caac3f7d3d', '2026-11-02 17:02:05', NULL, '2026-11-02 05:02:05'),
(120, 7, NULL, '7cfa24bd6b311bf955afaeffdcdb9d7f836c8d9169098d1784f48e1a1a561af8', '2026-11-02 17:02:31', NULL, '2026-11-02 05:02:31'),
(121, 5, NULL, '0c8cff076a0408a70aecd54f47ff1e3fb52942f97ead1deda112460812815c17', '2026-11-02 17:11:30', NULL, '2026-11-02 05:11:30'),
(122, 7, NULL, 'feb14a0e7ae71aaa39d5b903b94ded06e63396aa92644252f45b69eec44a5942', '2026-11-02 17:12:52', NULL, '2026-11-02 05:12:52'),
(129, 5, NULL, '4a36843113ea08ce8f148132d9922c86acd10c8ea4b0e09dc9394e328b125f20', '2026-11-02 06:11:03', NULL, '2026-11-02 05:31:03'),
(130, 7, NULL, 'd744c809f38439ca6b22882d1356de6e9cb35d9e0549ec5614679650e3184311', '2026-11-02 06:11:03', NULL, '2026-11-02 05:31:03'),
(137, 5, NULL, '2c4a24979084500ac4c8e0a5cc4805964822b9b2d1b462fd165a78036b57c0f6', '2026-11-02 18:35:43', NULL, '2026-11-02 06:35:43'),
(138, 7, NULL, 'bbf183d957bbb396d6a0ee5ee831495b8c0da3aa99659aa0b8fb9635f689a0d0', '2026-11-02 18:37:07', NULL, '2026-11-02 06:37:07'),
(139, 5, NULL, '8e76e43d0408b06cc8cef3447298210e0b64664abb2378de00258a1fd7b6b84b', '2026-11-02 18:59:16', NULL, '2026-11-02 06:59:16'),
(140, 7, NULL, 'e55d776b324ca42638e00bd567e0b27145cbee434428513ea8af4d4a4adca8c7', '2026-11-02 19:00:37', NULL, '2026-11-02 07:00:37'),
(141, 5, NULL, '64235407f452c4c9df991e09aca867bf1465b4252978fd9a2cca434cba42697a', '2026-11-02 19:11:29', NULL, '2026-11-02 07:11:29'),
(142, 7, NULL, '080dabfe4b14cf551546bdfefd22b93180f06a41679ca9a01c1189d38448df21', '2026-11-02 19:12:01', NULL, '2026-11-02 07:12:01'),
(143, 5, NULL, '6cf9451f5dc969f01929c383a08ce317c5220313c86924add8bdf4ef91e570c9', '2026-11-02 19:26:06', NULL, '2026-11-02 07:26:06'),
(144, 7, NULL, '57658fde3870275ae8d9f2caf6b5165eec53f2e916ef2c5ce6f55a4e5df2ab7a', '2026-11-02 19:26:20', NULL, '2026-11-02 07:26:20'),
(147, 5, NULL, 'ded992bae2f35bf20f7fe825d16fa133f57cacfc917fe37f896603fc1b65e9f3', '2026-11-02 20:12:12', '2026-11-02 10:36:23', '2026-11-02 08:12:12'),
(148, 7, NULL, '545efc2fc40ab46274ca8bfabdff3d0485661f92b294a499efe4d2cd9fbeb3c8', '2026-11-02 20:13:01', '2026-11-02 10:36:30', '2026-11-02 08:13:01'),
(149, 5, NULL, 'ae7a4d8f7a3870eda6d4e16d2e8a8ba551230be940a240706836d8960b94bd1b', '2026-11-02 09:19:28', '2026-11-02 09:10:10', '2026-11-02 09:09:28'),
(154, 1, NULL, '5ec9e015650435dba260a53d70c79e5d8e88c49363cbe496fa6d994d74958566', '2026-11-03 18:27:51', '2026-11-03 06:27:57', '2026-11-03 06:27:51'),
(155, 5, NULL, 'c8708d55026ccfcabe0992ee5f96616bfb9045ca1b63b1b5ad4e42bc9089f8cf', '2026-11-03 08:09:00', '2026-11-03 06:44:30', '2026-11-03 06:39:00'),
(156, 7, NULL, '260ad3e090e2bccc258d680b60b83a2d054d2e6bba70a3ffda254159d957c33a', '2026-11-03 08:09:00', '2026-11-03 06:44:30', '2026-11-03 06:39:00'),
(157, 7, NULL, '3479e6c86069d49fac17cc67662da3373c1da0b11bddbb216c2be91d0ec5e027', '2026-11-03 18:48:46', NULL, '2026-11-03 06:48:46'),
(158, 5, NULL, '110e96f8a69166bfe3ccecfa3e7876a5e857c97cd56093b490cfd5171214d2f5', '2026-11-03 18:52:45', NULL, '2026-11-03 06:52:45'),
(159, 7, NULL, 'a720733d3cc6eddc394491ea9955cbff5aafde78611c2811fe8de8b1aff49449', '2026-11-03 18:55:31', NULL, '2026-11-03 06:55:31'),
(160, 7, NULL, '6503c24c63fa007307a5ce460622837474fe48c629d789907fc34230c2dafac5', '2026-11-03 20:06:57', NULL, '2026-11-03 08:06:57'),
(161, 7, NULL, '9db93c3926b9d1331f2d4b702812ebc0ca15dd3b4fb986357a0db6488024af3c', '2026-11-04 13:51:31', NULL, '2026-11-04 01:51:31'),
(162, 5, NULL, 'c37ba589836a351206d05d9e1caa7bcae6444661520a4ed03f9f57697c6f4f00', '2026-11-04 13:51:46', NULL, '2026-11-04 01:51:46'),
(163, 1, NULL, 'dcbc2e33d7fde9eb331d202a1aa310a8b4a5dc083340257c1291ee4cdaa5000f', '2026-11-04 16:18:57', NULL, '2026-11-04 04:18:57'),
(167, 1, NULL, '9fc9625bbbccbe87b35a704b8b37c70a515e71c5a86a8c03bbb0b673a19bb147', '2026-11-04 20:37:57', NULL, '2026-11-04 08:37:57'),
(171, 1, NULL, '49f176736319104bcb0f076ca351d0941a3b951f62c32a318b0a85df094be595', '2026-11-05 13:57:32', NULL, '2026-11-05 01:57:32'),
(176, 5, NULL, '8303ffa1b627894524f35aa5588c6b67e70d2c5deee7476c12b40c4f979eff5b', '2026-11-05 14:02:39', NULL, '2026-11-05 02:02:39'),
(187, 5, NULL, '7fc65f0bab0f9919882c7456829dae8c4b3fdd032ee501f45a4396ef9116c733', '2026-11-05 15:17:12', '2026-11-05 05:09:03', '2026-11-05 03:17:12'),
(188, 7, NULL, '7746f552d61b94e95150754922be5d33832c6d53b04cc03102801ed8005d9c59', '2026-11-05 16:42:57', NULL, '2026-11-05 04:42:57'),
(189, 5, NULL, '92eb509fb3db6f0409f21ceef54ed7afda75b1c1bb950bfb1b4a445aaf55a71d', '2026-11-05 18:34:35', NULL, '2026-11-05 06:34:35'),
(190, 5, NULL, 'f3a15c36ad33e272e226c5238f688b9e5a28abd8ea22c1b833ac957bdf412b62', '2026-11-05 18:37:38', NULL, '2026-11-05 06:37:38'),
(202, 5, NULL, '682a55dc3e589600d59993c02d63a68783187c50039da8d21f5fcd454c1c73b3', '2026-11-05 20:51:31', NULL, '2026-11-05 08:51:31'),
(205, 1, NULL, '56c2f20ff99bbe5d2acd8a500a0076dbda2920e13b7033022950c662c49aa0e5', '2026-11-06 15:40:35', NULL, '2026-11-06 03:40:35'),
(206, 5, NULL, '6df3bac2c90181618eff006579659bbc180417e7659c2edf96020ce6580a6d67', '2026-11-06 15:46:08', NULL, '2026-11-06 03:46:08'),
(207, 7, NULL, '007190bc3414054eba47853a3ae7a7226bebc5de8d3edfdc084460995ae2541a', '2026-11-06 15:47:21', NULL, '2026-11-06 03:47:21'),
(208, 5, NULL, '8cd98423ae02995f3f7aad1346de48db35402bae7d199e05971905c82d0d98e5', '2026-11-06 20:03:00', NULL, '2026-11-06 08:03:00'),
(209, 7, NULL, '268de7b4947f43deeabd878fedd79507b823e6312ecb5e600d97c3f2a59ad721', '2026-11-06 20:25:41', NULL, '2026-11-06 08:25:41'),
(210, 1, NULL, 'ce91d20cdd759a055f9f2956ba13ffdc785db5b7740ce8f2adf205d1d61ed835', '2026-11-06 20:30:16', '2026-11-06 09:11:56', '2026-11-06 08:30:16'),
(211, 1, NULL, '7d1beb11790287bf7219495b0067e243b4e507cfec3d3aed81174607f39135f9', '2026-11-06 20:30:18', NULL, '2026-11-06 08:30:18'),
(212, 1, NULL, '2634db16dbfa152f8a83fae2b7227b2659a8294fa527508312ea3f4f045884b4', '2026-11-06 09:09:00', '2026-11-06 09:01:49', '2026-11-06 08:59:00'),
(214, 1, NULL, '485f130588ad3cd6911c7d02fde8a6210981033ccec9b809394a423a1bf4306e', '2026-11-06 09:10:40', '2026-11-06 09:01:49', '2026-11-06 09:00:40'),
(215, 3, NULL, 'b3840b9514a8e7767f286d06d758f70e5052fc563f4a90b79eb6713b799a7937', '2026-11-06 21:12:03', '2026-11-06 09:12:23', '2026-11-06 09:12:03'),
(216, 1, NULL, 'd9fe148459562a46487cb7381432cd004b590f317a21d9f74a5d3212d38ad730', '2026-11-06 21:12:36', '2026-11-06 09:12:40', '2026-11-06 09:12:36'),
(217, 6, NULL, '3d33056517e25b5d8c34c2893451226783a2306efb178c671115a778978abf15', '2026-11-06 21:12:51', '2026-11-06 09:13:15', '2026-11-06 09:12:51'),
(218, 1, NULL, '15486dd70c225d8640f01a5b79bf6735a6afe3725ba9c2a7fa19d6908e41e031', '2026-11-06 21:19:07', '2026-11-06 09:20:09', '2026-11-06 09:19:07'),
(219, 27, NULL, '532f27a187bb780e76706f8d822f1288ac4caf9ca6002264963067dd147c9f4b', '2026-11-06 21:20:18', NULL, '2026-11-06 09:20:18'),
(220, 7, NULL, 'aba6f94bc0164663afa518e600f09c4a3db97a2df253947dd4f23237fcca2d74', '2026-11-07 15:00:54', NULL, '2026-11-07 03:00:54'),
(221, 5, NULL, 'f5660bdd2e7ef929d66413c950ae6b6118cf704e6503f4ae78731189cafe8490', '2026-11-07 18:51:54', NULL, '2026-11-07 06:51:54'),
(222, 1, NULL, 'd750d0838180c931dff7f36cb5e110e7839bb4c3637b8b6866779d2f84fc23f0', '2026-11-07 20:25:47', '2026-11-07 08:27:09', '2026-11-07 08:25:47'),
(225, 1, NULL, 'bb3f3f040d2bab7dd78502cbfec07d3734b7a5787eca4878b52207a1056acac6', '2026-11-09 15:36:06', NULL, '2026-11-09 03:36:06'),
(226, 5, NULL, 'dd3e4c9ed1e6a54038258afd9fe3b2799a5ae3493d8e5add1d45558d8c3c8fcc', '2026-11-09 15:56:36', '2026-11-09 09:50:20', '2026-11-09 03:56:36'),
(227, 1, NULL, '85ad1fceab8016168c9c8914fc94bbedee9fec6e271e69672cb06cd236fe69ef', '2026-11-09 19:51:47', NULL, '2026-11-09 07:51:47'),
(228, 5, NULL, '8abdeaba94b3e9f4ee1fe666beca9148c7ff0ef03dd27b6967c41f495704cf8c', '2026-11-09 21:52:45', NULL, '2026-11-09 09:52:45'),
(229, 7, NULL, '387f542a21aeb8dd763f9a7e997b29036ea4e5e3dd3351434ed9f5f9e76edffd', '2026-11-09 22:23:04', NULL, '2026-11-09 10:23:04'),
(230, 1, NULL, '4de616382bd345394676c98bc408666745b3779db2212a7f07e0f2ac419056af', '2026-11-09 22:42:14', NULL, '2026-11-09 10:42:14'),
(231, 7, NULL, '4b1a7955e1d1984767c102e866dbd27f2e5e1c503a619334981138d4dc8f0496', '2026-11-10 14:35:03', NULL, '2026-11-10 02:35:03'),
(232, 5, NULL, '7f6fcdd337f4c991516c32f968a848cdda2b1979e1c203c23f17d419564d98f2', '2026-11-10 14:35:18', NULL, '2026-11-10 02:35:18'),
(233, 7, NULL, 'f444859764379587aa66982818ccce1c60c33c62e8b6f953f1efba7c306c53e0', '2026-11-10 14:35:45', NULL, '2026-11-10 02:35:45'),
(234, 5, NULL, '689e3a7905ea4104cc89f35cbcfbc16862711bd32fd41d2da5d24b359165ebc4', '2026-11-10 14:40:56', '2026-11-10 02:43:46', '2026-11-10 02:40:56'),
(235, 1, NULL, '88ce6bdd62701929391ed041577442065849d50febd747a9d889059c31b0dc2f', '2026-11-10 14:46:18', NULL, '2026-11-10 02:46:18'),
(236, 5, NULL, '50b629fe774bb94a73c1a9de5d687a25065e8f1878ba44e3d6acfe45212670f7', '2026-11-10 19:31:58', NULL, '2026-11-10 07:31:58'),
(237, 7, NULL, 'd7fa4df334c3790fad1629e719b5096802897e77b70922a8a8c6bc509c9743ad', '2026-11-10 20:15:21', NULL, '2026-11-10 08:15:21'),
(238, 5, NULL, 'c5c93b39db01183bd0d6ffab0673d95e3695dce73ad9c05b33713801226ecd93', '2026-11-11 14:52:36', '2026-11-11 03:37:18', '2026-11-11 02:52:36'),
(239, 5, NULL, '1a9dc4c5897e8939c562f3221818a0b2b6d812f4263351640ce11acb694d2c1d', '2026-11-11 15:16:20', NULL, '2026-11-11 03:16:20'),
(240, 5, NULL, '52180e968ea4059ee5db1b42ed7fa0705143d4f9f4000836fc21411fb656eeff', '2026-11-11 15:37:37', NULL, '2026-11-11 03:37:37'),
(241, 5, NULL, '661bb71c4db87c5583653c30ff57b005aec66d98cf47b14e936705d09be24b28', '2026-11-11 15:38:15', '2026-11-11 04:05:12', '2026-11-11 03:38:15'),
(242, 7, NULL, 'f86de89d5dccc1d2414f1fa05a9e5fa1bb2e7728f9b106d4971fb700e211de6d', '2026-11-11 15:43:11', NULL, '2026-11-11 03:43:11'),
(243, 5, NULL, '36d61c1e9df78f739812de0e922bb3e1000bccf0af1275198f7c5cd42db783a6', '2026-11-11 16:05:38', NULL, '2026-11-11 04:05:38'),
(244, 5, NULL, '6a3a7ab5dfa6e0df2c7e32c1604f1f86c3e831d315d207115db78e394f693bea', '2026-11-12 14:42:33', '2026-11-12 03:12:39', '2026-11-12 02:42:33'),
(245, 7, NULL, '37539719a8b2f391c9ed69cdcd9ee25158522901ce613e719b183fa1b8c46255', '2026-11-12 15:00:35', NULL, '2026-11-12 03:00:35'),
(246, 5, NULL, 'ceb70f9f115c2bdf7f25ac661c196df64be27c84a72b51cfd57582048f93445c', '2026-11-12 15:13:00', NULL, '2026-11-12 03:13:00'),
(247, 7, NULL, 'b6754f3cdf318b3cfe8fd772edcd2d4c45cf528fcf620ef5e69d3d1a3b88dbfb', '2026-11-12 15:13:45', NULL, '2026-11-12 03:13:45'),
(248, 5, NULL, '5faf8aa2635b65d24c580e40a56f35ee7813d4146e8c6ce98cda83e0f01dc61f', '2026-11-12 15:24:01', NULL, '2026-11-12 03:24:01'),
(249, 5, NULL, '955c172c27ae509f3e9a4f562a167ed4becc4fb0a4a0ef410724020059c512ac', '2026-11-12 15:37:03', NULL, '2026-11-12 03:37:03'),
(250, 5, NULL, 'cddf111231f4e361e64533b45f765daf65dd215a6fe7e1710bdb3640b952f4de', '2026-11-12 15:37:53', NULL, '2026-11-12 03:37:53'),
(251, 7, NULL, '4f60d443c06d45d5afd29a178972a62991a7e72c361a066ccd6d56b4ce8945e5', '2026-11-12 16:38:05', '2026-11-12 04:38:05', '2026-11-12 04:38:05'),
(252, 5, NULL, 'afdda577f36f1e591236c07f481fe57ba965d3c85797fba7128f2da573561b2a', '2026-11-12 16:38:19', NULL, '2026-11-12 04:38:19'),
(253, 5, NULL, 'd9cd5af30bd80cb573a24256701a1dcf6e4a20d7c67085884ba3c8dc6c737cff', '2026-11-12 17:25:10', NULL, '2026-11-12 05:25:10'),
(254, 5, NULL, '440e316dde825934f26bec5d91a0ed690e68e429a0b1072283f563ecb9699b03', '2026-11-12 17:29:33', NULL, '2026-11-12 05:29:33'),
(255, 5, NULL, '6061d412abf29dbd928b3aff0927d53be30958bcc23ba5137c5a088061654cd0', '2026-11-12 17:31:45', NULL, '2026-11-12 05:31:45'),
(256, 5, NULL, 'a1588a0916aa2cd5666f07d9b56bc702bd474dc0f2faae43c964b6d4e40f0b45', '2026-11-12 17:34:50', NULL, '2026-11-12 05:34:50'),
(257, 5, NULL, 'd7d4629cd8dc5b830f5101b5719af51f6e697f6179c786f6cca5046bcc6a373b', '2026-11-12 17:39:31', NULL, '2026-11-12 05:39:31'),
(258, 5, NULL, '7d66241a167351f467cff64c3006b999b9e326bee0e9fd0312c2fb4563a309f3', '2026-11-12 18:17:47', NULL, '2026-11-12 06:17:47'),
(259, 5, NULL, 'a3eb5c0bb13727879c47cd7bec23924fc31c9e87f1a0f62780d9cca89dab2baf', '2026-11-12 18:22:13', NULL, '2026-11-12 06:22:13'),
(260, 5, NULL, '2d9da22ee574fe0f0c09e36d9c69934a005d2086220cdb9b054853bb6f2a225a', '2026-11-12 18:42:07', NULL, '2026-11-12 06:42:07'),
(261, 7, NULL, '266e0cafd35b9dbb35241a742e9280dacd21e26ca7ba2e8cc3f96c268b2d58ba', '2026-11-12 18:49:25', NULL, '2026-11-12 06:49:25'),
(262, 5, NULL, '38858eee9d3b5b52fdfe75a9b87189ec9fa5a07027c7fe3250801286339ed189', '2026-11-12 18:49:56', NULL, '2026-11-12 06:49:56'),
(263, 5, NULL, '79d8b2987d2a1e8c95686debf88e6ecb3740b4858f6136370b5386fb06bb03b7', '2026-11-12 18:58:09', NULL, '2026-11-12 06:58:09'),
(264, 5, NULL, 'b923aa762b01e5e0aa419af452ea3c4f0193bdb69e749cb45e35cb9c1de4f8b2', '2026-11-12 19:13:39', NULL, '2026-11-12 07:13:39'),
(265, 7, NULL, '2aa3aa4bca3d6251ab2c8055a06f5063fc3b0c6b60137fa81dd13764fd8c4bfe', '2026-11-12 19:14:09', NULL, '2026-11-12 07:14:09'),
(266, 1, NULL, '4636f66504ac8d51db093564c11ed7708628c273e3fb19e609507bb36d25fa0d', '2026-11-12 19:23:13', NULL, '2026-11-12 07:23:13'),
(267, 7, NULL, '56478f23f65844918e39944a348ef3d20e0ef8b77610762ad6cc1998d26c52b0', '2026-11-12 20:02:05', '2026-11-12 10:16:42', '2026-11-12 08:02:05'),
(268, 5, NULL, '76439a8fafb67f12992f19070584282492b9a06789bdb95ffd790915187ff708', '2026-11-12 23:04:09', NULL, '2026-11-12 11:04:09'),
(269, 7, NULL, '48b2a251331e3628d105e08b0b97115b84250a054f8e10bfad9f1fb64c5e6dda', '2026-11-12 23:04:18', NULL, '2026-11-12 11:04:18'),
(270, 5, NULL, '223bc297ce51e5b8d7684455a618afd62e5dbd60441a821d0e429834df325fe7', '2026-11-13 14:22:34', NULL, '2026-11-13 02:22:34'),
(271, 7, NULL, 'a5c413842a5cbfd0382d9cd05600191746269546648e0c49f7564f38eb8ef305', '2026-11-13 14:23:01', NULL, '2026-11-13 02:23:01'),
(272, 5, NULL, '91aad7d46ee3680ac617295bb38c328b806d215285fc52c46c87cffa648eb863', '2026-11-13 22:16:30', NULL, '2026-11-13 10:16:30'),
(273, 5, NULL, '8551cb971c19af687a38d045c9b8d038a5746fd3beb80c16413bce92efea43aa', '2026-11-13 22:36:47', NULL, '2026-11-13 10:36:47'),
(274, 5, NULL, '31cdb01cec437424169c27586f8669a6b6edfdd2000e0aff51957042ec032e69', '2026-11-13 22:49:50', NULL, '2026-11-13 10:49:50'),
(275, 7, NULL, '9ac115f244889c9148219d1e1a5df1a05025a20a3ad479b7f2525d9f182f9525', '2026-11-13 22:50:01', NULL, '2026-11-13 10:50:01'),
(276, 5, NULL, '510c22d9eae9fd3e69dc096046de193783adaaa1c076e8f6cd75210c24b723eb', '2026-11-14 18:21:28', NULL, '2026-11-14 06:21:28'),
(277, 5, NULL, '1aa8bed23c866824f840265fbac86bbec9e6eb3df7f67482b7a4541bae704812', '2026-11-14 18:28:06', NULL, '2026-11-14 06:28:06'),
(278, 5, NULL, '26b19e9feb8bb35f6071bd6bc336b0746aefba1382c1dbf9577b22434cc6c745', '2026-11-14 18:34:23', NULL, '2026-11-14 06:34:23'),
(279, 5, NULL, '940393002d39a14b9c7644a188aa3be10ead9cf4da36ac43da0df6ee54bd76e6', '2026-11-14 18:46:45', NULL, '2026-11-14 06:46:45'),
(280, 5, NULL, '17f550fb3fda536a5448e4731a0ac79db1103e5b79bff3ad6121a2f6596da74d', '2026-11-14 18:57:13', NULL, '2026-11-14 06:57:13'),
(281, 5, NULL, '95396cb652a8fe882c211eac0446a5f96b7e074353006307359ab832dd5265fe', '2026-11-14 19:08:09', NULL, '2026-11-14 07:08:09'),
(282, 5, NULL, 'ed187d8e189378488e47580065991ad319a1235c8b37f78b473050cdcdf4d0b0', '2026-11-14 19:49:56', NULL, '2026-11-14 07:49:56'),
(283, 5, NULL, 'b40e00027c4c36833f6fe720f905b29354a613496877d83f325fbf291939c0ee', '2026-11-14 20:28:26', NULL, '2026-11-14 08:28:26'),
(284, 5, NULL, '3502cac40734469cbc95a61f77c05c3600dd617a733dc2c56c33236e08ca50a6', '2026-11-14 20:29:13', NULL, '2026-11-14 08:29:13'),
(285, 5, NULL, '8a9369fe0db2ff606123b58d5b697ae4fdf08a4f4a006c5e63b47a36ae0695ba', '2026-11-14 23:07:58', NULL, '2026-11-14 11:07:58'),
(286, 5, NULL, '24edaa970c75d2697b3888611931584e22743529e14419c5381031f84a1a7055', '2026-11-16 14:21:31', NULL, '2026-11-16 02:21:31'),
(287, 5, NULL, '7449920521e0c574eea4c7373283249a1582564697541b84970f936654b87a38', '2026-11-16 17:58:58', NULL, '2026-11-16 05:58:58'),
(288, 5, NULL, '9644f1bfc5aa4779c95707a7f352de945c49b77ee5d27db9959325e36f02a7fb', '2026-11-16 21:51:48', NULL, '2026-11-16 09:51:48'),
(289, 1, NULL, '9f743ace56670a59142da1201e835e31221c40c4dfe8ef5da5b04a7dcb0178bd', '2026-11-16 22:13:23', NULL, '2026-11-16 10:13:23'),
(290, 7, NULL, '0da2203f235231526e4c78c93df2406607a2e903078ee2f2e066bb6b09f7bb19', '2026-11-16 22:47:38', NULL, '2026-11-16 10:47:38'),
(291, 5, NULL, 'de3bb4668039f5b5f935fa06276650a259915abb40237b8d1dbe3a7901f37e5e', '2026-11-17 14:58:18', '2026-11-17 03:12:53', '2026-11-17 02:58:18'),
(292, 5, NULL, '961e6c0222ce8a07dcb78b41a23b7670900b6bd34154df8fbb8abe3763d0cbfe', '2026-11-17 15:13:04', NULL, '2026-11-17 03:13:04'),
(293, 5, NULL, '048e07fe7d7a8e79202513022ae8a73fec9e7ff0c7fb717f75c769e2654683f1', '2026-11-17 15:22:03', NULL, '2026-11-17 03:22:03'),
(294, 7, NULL, '0e26722b3ca04cb52f7916e3012ed4a2a7e273d11aa8709e553189232d38bbe5', '2026-11-17 15:27:52', NULL, '2026-11-17 03:27:52'),
(295, 5, NULL, 'a72cd75a544540d0ecfcb5f2b5b808f573b70bca486ee5072ae98c133ed0997b', '2026-11-17 16:37:06', NULL, '2026-11-17 04:37:06'),
(296, 7, NULL, 'c360acb59d1f4613547dcc0fa4d4e83a7ff6852cb074bb8f90f10ab7b784559f', '2026-11-17 18:22:04', NULL, '2026-11-17 06:22:04'),
(297, 5, NULL, 'cd95b30803302aea2923dd78df29b56fe0315eb7aaf31de9f1eb741ff1a3561e', '2026-11-17 18:54:53', NULL, '2026-11-17 06:54:53'),
(298, 5, NULL, '94790cd04b0aee297d34a95469cb8cd0557bbcd9fed3780787708f3b8b168090', '2026-11-17 19:01:06', NULL, '2026-11-17 07:01:06'),
(299, 5, NULL, '70c6a19031e4c1c7bc07ea7efacefa25364bdf7988481de51a7380f70dea510d', '2026-11-17 19:16:23', NULL, '2026-11-17 07:16:23'),
(300, 5, NULL, '8f90e2be8081d1eb6016195c798a66dca72b6792a0cb233fa53ab6fb6266e4c5', '2026-11-18 15:03:43', NULL, '2026-11-18 03:03:43'),
(301, 5, NULL, 'eb7661f348fbeba26bdf4839c96dc82e2792b008e6cecc0720b621acd3011533', '2026-11-18 18:00:49', NULL, '2026-11-18 06:00:49'),
(302, 5, NULL, '1b0b73571908ca61290c9d19c2e22985f160b06b99af7ee2f64d319ab2b8a21c', '2026-11-18 18:40:44', NULL, '2026-11-18 06:40:44'),
(303, 7, NULL, 'b4cad9c98b6175404191587bc1aeac9c1c6837dc05271cb8de743ca1dbbbec01', '2026-11-18 21:04:23', NULL, '2026-11-18 09:04:23'),
(304, 7, NULL, '2a319b7266153d945225a0806f30e88f70194ed429c833361f9331812b754d99', '2026-11-18 21:35:43', NULL, '2026-11-18 09:35:43'),
(305, 5, NULL, '535e456f4b988fa3d2d11f32da60be645c0e15c41e95d0eba4d35cb10e25da16', '2026-11-18 22:53:16', NULL, '2026-11-18 10:53:16'),
(306, 5, NULL, '59b2d5ed24fcf238f5580e1a14ac71ac44e8ef697f8b06ab8384fa0c17392882', '2026-11-19 13:49:30', NULL, '2026-11-19 01:49:30'),
(307, 7, NULL, '8c73cc506db25de7cf7053b21e5e21fac40b91e07f2ef78029d9afea7844ab9e', '2026-11-19 13:49:51', NULL, '2026-11-19 01:49:51'),
(308, 5, NULL, '5e237fdd4cfafd7bbdcc00a31e213b85762cdeca345ee294d2216c0f2330da83', '2026-11-19 16:47:27', NULL, '2026-11-19 04:47:27'),
(309, 7, NULL, 'ae8f465f55c505ad5036fa022d3c8e3f09bd45de632a4600598a3b3a844afebe', '2026-11-19 16:48:08', NULL, '2026-11-19 04:48:08'),
(310, 5, NULL, 'aaaedab0599432917e28d3f03d631d7ab2bc9bd1b0dba2ca73a628b74c0756b2', '2026-11-19 17:59:14', NULL, '2026-11-19 05:59:14'),
(311, 7, NULL, 'e91ff2c4b545202bc5e7526f6e1747f9250d6dc2ee1adfc26ee134beb34db5d9', '2026-11-19 17:59:25', NULL, '2026-11-19 05:59:25'),
(312, 5, NULL, 'd72c7615aa8bbbd7e6d47d6a229f01049ab3b4ed310a98abbf5c85b740c7e4bc', '2026-11-19 18:04:28', NULL, '2026-11-19 06:04:28'),
(313, 5, NULL, 'a7cba796febef84f4cc51fdc831ceb766c5255dc796fd8f736976f4cac4aa83d', '2026-11-19 18:55:58', NULL, '2026-11-19 06:55:58'),
(314, 5, NULL, 'de26ff0cd56420f6434e51358697afde01369b79be4ac387e95bf50b5e54109e', '2026-11-19 20:28:53', NULL, '2026-11-19 08:28:53'),
(315, 5, NULL, '43df346f11219c230830a845608a389d4b9a3c1975fd9545a0a5213502013d6b', '2026-11-20 14:10:06', NULL, '2026-11-20 02:10:06'),
(316, 5, NULL, '1eb27497d9eb9f4998c5069c4fb126d9fb385c36457716b36fc3325c6b883381', '2026-11-20 14:26:04', NULL, '2026-11-20 02:26:04'),
(317, 1, NULL, '38f792c9df91632f8a07eab8b2be5ff595adea9a89f698b98369ca235bce9e51', '2026-11-20 16:30:51', NULL, '2026-11-20 04:30:51'),
(318, 7, NULL, '946a62f7568f40b3e5106222744922c9708ea1ffa1d06e419a527a1e4f044e00', '2026-11-20 16:32:05', NULL, '2026-11-20 04:32:05'),
(319, 5, NULL, 'efc973c84de15d77d6872de209095f1800426ddf62d04d59f25d91dc27e94ab5', '2026-11-20 18:19:00', NULL, '2026-11-20 06:19:00'),
(320, 1, NULL, '194bf32042d8afb4125640fdb63a4140410d33082e0057ff4127096f5e39371f', '2026-11-20 19:00:31', '2026-11-20 07:51:25', '2026-11-20 07:00:31'),
(321, 5, NULL, '300c014d8860da0967599a82fe5c50d0ed72af8de4453592e5ce1862942b1fdd', '2026-11-20 19:02:55', NULL, '2026-11-20 07:02:55'),
(322, 7, NULL, 'a1848e3fcbca3c6296e116e4557542dd8972bba083e495f990a2a6d1372eea5a', '2026-11-20 19:03:11', NULL, '2026-11-20 07:03:11'),
(323, 5, NULL, '2e3dde695a1f478b68030d53c750e143567b0f00ea1198ccb1f114cc46a58e9c', '2026-11-20 21:03:41', NULL, '2026-11-20 09:03:41'),
(324, 5, NULL, 'ec23c521d8fe3708100b50d297da554abe7c6c727ec9c34b74310864bc6a8213', '2026-11-20 21:12:47', NULL, '2026-11-20 09:12:47'),
(325, 5, NULL, 'c0e097c666dc38b92771433fcf9de429643c0b80874720e12bdde93964d819bb', '2026-11-20 21:30:23', NULL, '2026-11-20 09:30:23'),
(326, 5, NULL, '69456c799439927b4e373ea33d2078bdc7dadb354e80434a11d8a7246df33ace', '2026-11-21 13:46:34', NULL, '2026-11-21 01:46:34'),
(327, 7, NULL, 'cbe3d6eb07562b5f30bcb8904fb072e8778ba084fcbe84392c794f59acb5bc1d', '2026-11-21 15:03:04', NULL, '2026-11-21 03:03:04'),
(328, 5, NULL, 'd026b6fff8d27826e886b0e988a68ffa9b69ff30cf97728c51600d88912c2d06', '2026-11-21 17:48:23', NULL, '2026-11-21 05:48:23'),
(329, 5, NULL, 'ddc3ffe7b58941e20cdd1e9c1d1e2bbc634c5cf4b76dc7f99526358f03eb1c61', '2026-11-21 18:59:57', '2026-11-21 07:07:04', '2026-11-21 06:59:57'),
(330, 5, NULL, '13b2715c6282d9047511a872018551489d6653d39dcd7bd8c5f879ad349dae04', '2026-11-21 19:12:43', '2026-11-21 07:26:51', '2026-11-21 07:12:43'),
(331, 5, NULL, '63b2e82c2d514fdb88f120f161726e9cae3087dffd8229bc048f963dbfb794e7', '2026-11-21 19:37:56', NULL, '2026-11-21 07:37:56'),
(332, 5, NULL, '7acce2bbaa8d47188556e6e5afd0400d0caca5f50c68d184ba78f74db0850894', '2026-11-21 19:58:48', NULL, '2026-11-21 07:58:48'),
(333, 5, NULL, 'dc568da19deeb5edddee1fa0737c41dfe174d44f3198bb59d7704963345830b4', '2026-11-21 22:45:58', NULL, '2026-11-21 10:45:58'),
(334, 5, NULL, 'e06c54795186ab663d9037a2f777f89f58d7fd0859f3ab5bb67b76c9c70cecac', '2026-11-22 17:42:00', NULL, '2026-11-22 05:42:00'),
(335, 5, NULL, '2b88d3834961339a80cacb9c5f9a617105509530936a48654b71d9be9643862a', '2026-11-23 14:25:37', NULL, '2026-11-23 02:25:37'),
(336, 5, NULL, '1d3cbf4618058e2de2018c3e8b5a8ea5746c5d54e772c59f7c50e014bad61f41', '2026-11-23 15:48:27', NULL, '2026-11-23 03:48:27'),
(337, 7, NULL, '9461d35ff68d45a5909e955876d7844516361761ab77ee7e178f928616f33334', '2026-11-23 15:49:04', NULL, '2026-11-23 03:49:04'),
(338, 7, NULL, '69c1dc67ca0b387537ffcf96fac84f74ddb8d3a252585a9671809a5d44fff9d3', '2026-11-23 15:56:52', NULL, '2026-11-23 03:56:52'),
(339, 1, NULL, '8a0512edc398253a5ef6bf2378ccc3d2279f3d21a47c8b149fa8dc9ea3195bea', '2026-11-23 19:47:37', NULL, '2026-11-23 07:47:37'),
(340, 5, NULL, 'ec3aa39366ddd2b7bc1824a8b365093ab7806e705642e99044a0aa33d6e11433', '2026-11-23 21:15:12', NULL, '2026-11-23 09:15:12'),
(341, 7, NULL, '40b0a1f55ce6d4aa3ad5b2c22699d8b6657f25d3e1eea450b1f1cc85d6ec6215', '2026-11-23 21:16:40', NULL, '2026-11-23 09:16:40'),
(342, 7, NULL, 'f696cbc19f25daceae20e42bdecc4e55827dc56d1790aaef9ab368f32c9a8964', '2026-11-23 21:19:23', NULL, '2026-11-23 09:19:23'),
(343, 7, NULL, 'd998f9370664e7de043d7b286e46987ea02b458f26479d054d7a8fa8ce8be62a', '2026-11-23 23:48:03', NULL, '2026-11-23 11:48:03'),
(344, 7, NULL, 'b4be9db27f39c9947e3bb8cbd11e6ed0e7b1a3c7660a658a49f9299c9409ceb5', '2026-11-24 00:04:20', NULL, '2026-11-23 12:04:20'),
(345, 7, NULL, '2101337d5bebd6ae5dd497da93027b86954619c855f592b3ab763289caa3ad94', '2026-11-24 00:27:24', NULL, '2026-11-23 12:27:24'),
(346, 7, NULL, 'b3e36c5669e8517df57c06650b7412c979078857aafde0d1392b031aa55e6044', '2026-11-24 13:45:32', NULL, '2026-11-24 01:45:32'),
(347, 5, NULL, '411be6e490474d0677fcb10b01e87234edb90187b3f9b6f38d96524d88e6a327', '2026-11-24 13:59:52', NULL, '2026-11-24 01:59:52'),
(348, 5, NULL, '1a05521b122a4990c7cc63644ba2941fb9b231ae36136fefb6417dddc09b9e55', '2026-11-24 15:23:50', NULL, '2026-11-24 03:23:50'),
(349, 5, NULL, '78aaff85c1c86d9163be258f24688c66c48d1a6d00aba75ff04a1be0a987047b', '2026-11-24 16:56:58', NULL, '2026-11-24 04:56:58'),
(350, 7, NULL, 'c4654a6bf43186b79feec18e3c8b353a5f8131d92da3caffc689f6102a686cd3', '2026-11-24 17:26:49', NULL, '2026-11-24 05:26:49'),
(351, 1, NULL, 'bcc4c0024bb721d113cf6c56030a9fc1809e57ea07f9f083a032602db275fcf8', '2026-11-24 18:25:20', '2026-11-24 06:33:11', '2026-11-24 06:25:20'),
(352, 1, NULL, '0a4bf900420d53cf6bb17d3e4ea9f0b1803dab8b0148a84f92a9f158f3229cb4', '2026-11-24 18:33:50', '2026-11-24 06:34:11', '2026-11-24 06:33:50'),
(353, 30, NULL, 'e57d2a90508563684e7748d84b1dd5ff2e5f72fcdb098a688f90234a060152fe', '2026-11-24 18:34:19', '2026-11-24 07:19:25', '2026-11-24 06:34:19'),
(354, 1, NULL, '7a8ca4e4b61aef3561737736c1fe247c7b87c1de934b6b265ae46e6a90d82025', '2026-11-24 19:19:33', NULL, '2026-11-24 07:19:33'),
(355, 5, NULL, '267f84a207b41d0e45b066cfac647c33f15b92c6c1b7af680055d767d61fba0a', '2026-11-25 15:00:04', NULL, '2026-11-25 03:00:04'),
(356, 7, NULL, '93576e5f42c615b201bf8fff97e24d7ee400407c80c7b7bd6607c357e198aa42', '2026-11-25 15:00:25', NULL, '2026-11-25 03:00:25'),
(357, 5, NULL, 'c28996f5d1a1f69c11ffa872f901c8b2e40552d82cddbbb22e935f16c0dbdf87', '2026-11-25 15:09:16', NULL, '2026-11-25 03:09:16'),
(358, 7, NULL, '078c5a10d7c4b74b42b7ea6fa9fe2a78db3e70cdf877320b6cf0ad1119475bc0', '2026-11-25 15:10:59', NULL, '2026-11-25 03:10:59'),
(359, 5, NULL, '1257bbac3e80ff21e7676f83b8ee1f785e91187a48bb4d559b51783b716d4d7a', '2026-11-25 15:18:12', NULL, '2026-11-25 03:18:12'),
(360, 5, NULL, '8a839294f7d5ae2aa17d7addb6543c889aac9077813e5c44a182c77954d77e2a', '2026-11-25 15:20:36', NULL, '2026-11-25 03:20:36'),
(361, 7, NULL, '0c5e5a5bfb488bc54e2fca8ccf8a1133ba4602c3b0b762b3cc4473b317bcc7e0', '2026-11-25 15:47:49', NULL, '2026-11-25 03:47:49'),
(362, 7, NULL, '1a5f5d26cf74c808cecc4b79c9aaeff74f530ce5fa1958672cd58dd1fa567f55', '2026-11-25 15:57:19', NULL, '2026-11-25 03:57:19'),
(363, 5, NULL, '78ae266d430c02330b95b6f2bb2e2aa45e561d124ba175905217d0ae7ddf63a3', '2026-11-25 16:38:30', NULL, '2026-11-25 04:38:30'),
(364, 7, NULL, '6083d8fad0cb15a1f5874c23ab5b905da70653a0e81edfe36bf6d1b3c7d13a1c', '2026-11-25 22:47:39', NULL, '2026-11-25 10:47:39'),
(365, 1, NULL, '6b654c01c936f3cc3fb0d8ce33c4d28148d80157a29f16a74aeb4c57d9d814d8', '2026-11-26 13:58:59', '2026-11-26 01:59:40', '2026-11-26 01:58:59'),
(366, 3, NULL, 'c876e049db5c8f82b1df85e0ccedfb397e7c6417006365b92b08acbb6a2b5c8b', '2026-11-26 13:59:52', '2026-11-26 02:00:09', '2026-11-26 01:59:52'),
(367, 3, NULL, '8d0b1f1ccd2aa838128ea43bf9db1165f17000401075613db1c14efa744d67f8', '2026-11-26 14:03:46', '2026-11-26 02:03:46', '2026-11-26 02:03:46'),
(368, 6, NULL, '4f96ccd32de653b6370d5328f0100c88d2328387ccf9d66c8a2c8cd7d581771f', '2026-11-26 14:08:34', '2026-11-26 03:44:10', '2026-11-26 02:08:34'),
(369, 7, NULL, 'c8581416acf32160e6804548dd235de1f7b65d859be75247247fcb8d8f67c8dc', '2026-11-26 14:11:47', NULL, '2026-11-26 02:11:47'),
(370, 6, NULL, '51cdc5ac925c9ab14138bd26f733cfff67caabba28f3b2dba9b5ac6d1d00babe', '2026-11-26 15:44:19', '2026-11-26 03:44:57', '2026-11-26 03:44:19'),
(371, 1, NULL, 'c6892bfbfefa01f5f98dd8be64f5ba26e012aea996972a8ab85d25176f403a91', '2026-11-26 15:45:28', NULL, '2026-11-26 03:45:28'),
(372, 1, NULL, '7cba3a9d062822ff7039b9f03fa648256e9847f14686076c4bff63d37a655a0c', '2026-11-26 16:06:39', NULL, '2026-11-26 04:06:39'),
(373, 5, NULL, 'a0cfbcd5fe892d8fdae98ea03579be234090adfaf8cce128c24b8e63093b8dd8', '2026-11-26 17:03:33', NULL, '2026-11-26 05:03:33'),
(374, 1, NULL, '373f9dfe6a2316d3dd6c40344bf9dba1cde4d6334b5b0aa70d6021f5c9bf7317', '2026-11-26 17:23:40', NULL, '2026-11-26 05:23:40'),
(375, 1, NULL, '8bc3c95782761bcf6d5b0039139aab078e8d8296a6f7acc2ddb31d772cc39764', '2026-11-26 17:35:46', NULL, '2026-11-26 05:35:46'),
(376, 6, NULL, '82bc0f6ffb2031e035b07be28e00333a425ca4cfc21afd4a879970dd4a3acbe0', '2026-11-26 17:36:48', '2026-11-26 05:37:05', '2026-11-26 05:36:48'),
(377, 5, NULL, '06c4f7caa58bd6741c297cd66a822990bb021ba3cd76f3735b825af9668a98f4', '2026-11-26 20:51:51', NULL, '2026-11-26 08:51:51'),
(378, 1, NULL, '244ed6937ad0808bb5b727eb7b6772d8cd66eea4844f05c7e031d7dbda6cf09c', '2026-11-26 21:20:23', '2026-11-26 09:55:06', '2026-11-26 09:20:23'),
(379, 5, NULL, 'b78f54eefc033abdf2eeba72c0a6cec288cd18d552a98e904fede463222ba8c8', '2026-11-27 13:50:03', NULL, '2026-11-27 01:50:03'),
(380, 5, NULL, '9b77a0655164f1099ae5d195c638e99d519c55ef4f953b239071a9b1df7f21b7', '2026-11-27 15:24:11', NULL, '2026-11-27 03:24:11'),
(381, 5, NULL, 'a8b0b26e45b3ba831bc519ebc8b9c359040bf320f3b280c2216b3ac13195e60a', '2026-11-27 15:24:16', NULL, '2026-11-27 03:24:16'),
(382, 5, NULL, 'c9cce09d9dda4850c2c72d53330c9241a73720416ed9ae0a674d600565e15866', '2026-11-27 15:24:18', NULL, '2026-11-27 03:24:18'),
(383, 5, 'CLB', '9bcbe2113fa80e838c20bdcac221375e1c58ab97053f9aa36b7c35d4778821fd', '2026-11-27 15:40:00', NULL, '2026-11-27 03:40:00'),
(384, 5, 'CLB', '98c2b2be3a581c4fc61620e7d431ef32059a0a67a2ab9c28787e0e9f28c3dcf6', '2026-11-27 17:13:22', NULL, '2026-11-27 05:13:22'),
(385, 30, 'NAV', '0368aadfb17702f09e8bf99e0753d8248108133e57caedb25066ee3a046f94e1', '2026-11-27 17:20:29', '2026-11-27 09:47:06', '2026-11-27 05:20:29'),
(386, 5, 'CLB', '62780b13355797841aa4cfcd2bb42c1a710b592343bc061e06d29e78665c18c8', '2026-11-27 17:24:11', NULL, '2026-11-27 05:24:11'),
(387, 5, 'CLB', '94fec614463985ea06148d7796bf6e917a1289935c8bde7a380f7b9a0ab920f4', '2026-11-27 17:40:22', NULL, '2026-11-27 05:40:22'),
(388, 5, 'CLB', '9c65cec2b4cadcf89916c435e94fd9063167064585ca63012d94a321ca18eb66', '2026-11-27 17:56:50', NULL, '2026-11-27 05:56:50'),
(389, 5, 'CLB', 'ea98cc4fdf3688a5391bbee752c73439c343cf1e0357ae977a311fcc01243820', '2026-11-27 18:04:43', NULL, '2026-11-27 06:04:43'),
(390, 1, 'CEO', 'bc45a5bae92ad0e57638a67fde18e0cc40d7f41e8ff5856a1d6fee7f7e71fbfc', '2026-11-27 21:47:14', NULL, '2026-11-27 09:47:14'),
(391, 5, 'CLB', 'fa7198c4adad904d47cd8ff7db1374dc4d0accfd1cb876ddc76c3e4c05d1f3d4', '2026-11-30 18:27:27', NULL, '2026-11-30 06:27:27'),
(392, 5, 'CLB', '032c84a7597b51f413a5812170cadb1415622a4ab2d1b42bb157fe0923e56d3a', '2026-11-30 19:36:41', NULL, '2026-11-30 07:36:41'),
(393, 1, 'CEO', '3435ee9c60eedc7b9073e43ed3b3f59dc688bd996c0d9f91f817cafe8ca5b4e9', '2026-11-30 20:03:20', NULL, '2026-11-30 08:03:20'),
(394, 5, 'CLB', '7f495c8903f1c734e6692f080d8e839fbae0464799eb5057f013c8b32039834c', '2026-11-30 21:13:42', NULL, '2026-11-30 09:13:42'),
(395, 5, 'CLB', '7dc61af61b807695588ac1e92daf427ecc4daa710e4dc2f6097d0253f88f8a65', '2026-11-30 21:28:41', NULL, '2026-11-30 09:28:41'),
(396, 5, 'CLB', '41dc94e7a8c921e5ec7b88b55f617288d544e7c3e6832a5dabad27b3315b9408', '2026-11-30 23:05:52', NULL, '2026-11-30 11:05:52'),
(397, 7, 'CLP', 'e46ff2adbe561be4141340fdae277baab159973de9cd324094409e35f1eb501a', '2026-11-30 23:27:15', NULL, '2026-11-30 11:27:15'),
(398, 5, 'CLB', 'e889181d6de1c25137375a5a866361b3392b610a3a24ca73834d44d3a43218f5', '2026-11-30 23:29:22', NULL, '2026-11-30 11:29:22'),
(399, 5, 'CLB', '825e5859ebec63348344165ca6ec2517c258c851d2e6817fea4f5cea788a5f69', '2026-12-01 13:38:17', NULL, '2026-12-01 01:38:17'),
(400, 5, 'CLB', 'a4c762bf58b7188750af5e4f6cc5a6debdf32fda6f812391310b85256acabd5b', '2026-12-01 14:22:03', NULL, '2026-12-01 02:22:03'),
(401, 5, 'CLB', '715da17ae2a66cc263814a2af4de6ea99b4f72be4d899bf0a3f0d79b37696845', '2026-12-01 14:42:37', NULL, '2026-12-01 02:42:37'),
(402, 5, 'CLB', 'a91efe92b763290b3491cc14fc0a44d9c2c03f5c743e395a5496e80efb255a01', '2026-12-01 19:18:42', NULL, '2026-12-01 07:18:42'),
(403, 7, 'CLP', 'b83934f42985165315fc7b1be26e826488f76af22d72cd32e83c497c81c9bfba', '2026-12-01 19:41:13', NULL, '2026-12-01 07:41:13'),
(404, 5, 'CLB', '59aaf48fc1517467b2c450d269d336635aeee746719abff05eda920d9511eebe', '2026-12-01 20:59:55', NULL, '2026-12-01 08:59:55'),
(405, 5, 'CLB', '5a57c4f43504abae08a3c540dde5c48599b896c0f385e4e053ecc2b38b00337e', '2026-12-01 22:24:26', NULL, '2026-12-01 10:24:26'),
(406, 7, 'CLP', 'd587c9e2eea6e0d8cfaf6de4b5610ffac368ad67fb372d5fd8c30f7ced999083', '2026-12-01 22:24:36', NULL, '2026-12-01 10:24:36'),
(407, 5, 'CLB', '2b8cb1c470c384ac262488c8d6e8e1f3845aab61fbe47c75c867e11cf81e5bd1', '2026-12-02 14:47:50', NULL, '2026-12-02 02:47:50'),
(408, 7, 'CLP', '7d90d02721b5dd26b6c35d7368d2cd15c9e4e00f3925a3f42e327b0de06dba37', '2026-12-02 14:48:15', NULL, '2026-12-02 02:48:15'),
(409, 5, 'CLB', '45368e02e7611cfc28a0f4c5bc467f4f4decfc84fa93ef55d33450a2900303a4', '2026-12-02 15:24:13', NULL, '2026-12-02 03:24:13'),
(410, 5, 'CLB', '5c83fe7df4d6a9625f5efeaaeaa0566829e77158857624b67bb6bc83a6577320', '2026-12-02 16:20:33', NULL, '2026-12-02 04:20:33'),
(411, 7, 'CLP', '894c14ca1fbf255daf1723b4f0e09a5557732c1ee6419b31fed51cfdcce492ec', '2026-12-02 16:40:19', NULL, '2026-12-02 04:40:19'),
(412, 5, 'CLB', '2fdb82f9892d8cfafe5263f8acab4e6f8b2fc018a7862f2b285b743a3f70a8dd', '2026-12-02 18:45:55', NULL, '2026-12-02 06:45:55'),
(413, 7, 'CLP', '4dfa6d5ae95b64e74971db0b22e0aef74f99bc02a52d12df4005e3a74aa01d5d', '2026-12-02 18:46:08', NULL, '2026-12-02 06:46:08'),
(414, 5, 'CLB', 'c1e2bb2f2c0a3fe6722ab006bc81df372f972726b941f3640c52f5b973b759df', '2026-12-02 21:26:22', NULL, '2026-12-02 09:26:22'),
(415, 7, 'CLP', '83eef24ad2642d98da844941d73b2ffc6b20fd1ef02a616e3e4d62140f84fe40', '2026-12-02 21:26:29', NULL, '2026-12-02 09:26:29'),
(416, 5, 'CLB', 'c270ccff59be0b196473be76cb80112644e84590c40aae7adf52cf0161f890a2', '2026-12-02 21:45:26', NULL, '2026-12-02 09:45:26'),
(417, 7, 'CLP', 'ddf7bee67609729a6d142022b58af48118d0e6d3543db4741e99db8da993cda7', '2026-12-02 21:45:35', NULL, '2026-12-02 09:45:35'),
(418, 5, 'CLB', 'dec77cee1d64610e09822bd4cb7f6a4d90af77f143a200c663e5e4612d641377', '2026-12-02 22:54:30', NULL, '2026-12-02 10:54:30'),
(419, 7, 'CLP', 'c34d25fac03b6675efe895d096add18f6f8b6860d764da7f19971962357e0c61', '2026-12-02 22:54:42', NULL, '2026-12-02 10:54:42'),
(420, 5, 'CLB', 'cf8aa3c190412e6f0517d9ac29104672903c244bff65a714a4557dc8e7f1ddca', '2026-12-03 15:15:34', NULL, '2026-12-03 03:15:34'),
(421, 7, 'CLP', '854ec6bdb2a2f181dc5603aec00d82ef281eddfec3951531d8bb9065e79c31ea', '2026-12-03 15:15:59', NULL, '2026-12-03 03:15:59'),
(422, 30, 'NAV', 'd62ade67e80c6e96527e83471c27c578e986e5c891a0ee2ea2accbe78c0a75c0', '2026-12-03 17:51:37', '2026-12-03 05:53:23', '2026-12-03 05:51:37'),
(423, 5, 'CLB', '7f77d80b726c73affd551c8fd32e47eff0b8a2d97bb1d6c8681e49725586c25b', '2026-12-03 19:44:50', NULL, '2026-12-03 07:44:50'),
(424, 7, 'CLP', '4151a2a7b8ee01810bde8444e4707958e5b50292d10c75acf8cf45b7f70b7dba', '2026-12-03 19:45:20', NULL, '2026-12-03 07:45:20'),
(425, 7, 'CLP', '7a5492085ae3162c24f0ab9a7a77b611152c98b71288e486bc82c809c8f2e195', '2026-12-03 21:22:55', NULL, '2026-12-03 09:22:55'),
(426, 5, 'CLB', '1c86c0a30fc0f259303a6f4e0d83f744281721846ed287c7f4c463462f0d5a73', '2026-12-03 21:23:00', NULL, '2026-12-03 09:23:00'),
(427, 5, 'CLB', 'fc8ff8b02949deca4ec5d26a5773935fd30486ef49a3a450d4240da2bbc0cce5', '2026-12-03 22:18:49', NULL, '2026-12-03 10:18:49'),
(428, 5, 'CLB', '2911c3870b03b410dae65a797c56eaa1fdcd45360e280055c40055a3214fa5fe', '2026-12-03 22:56:18', NULL, '2026-12-03 10:56:18'),
(429, 5, 'CLB', 'ae47b735c052885aad8e44456cfa751d5efa526f4f6bb288858edc18da0ee8a3', '2026-12-04 14:14:44', NULL, '2026-12-04 02:14:44'),
(430, 5, 'CLB', '4377557d9e8f62571918c7ce6837840f912b4e7e682c079b26cc2249388f4a67', '2026-12-04 18:07:22', NULL, '2026-12-04 06:07:22'),
(431, 5, 'CLB', 'd5c1e16246d5009e5cf5df9337e9cbb1a1d2e2a2c2d4c46fad4c56cb966abfe4', '2026-12-04 19:28:08', NULL, '2026-12-04 07:28:08'),
(432, 7, 'CLP', 'a98d40a33143e526a606cd14bfc5a3d0484d02a6f63d065d7b36d05c7efc5313', '2026-12-04 19:28:15', NULL, '2026-12-04 07:28:15'),
(433, 5, 'CLB', 'a58f3b0101bd611a2e06f1d4c13a1776cd7915d8bea774526cc82b6c66d571f0', '2026-12-04 20:26:43', NULL, '2026-12-04 08:26:43'),
(434, 7, 'CLP', '49089a13035d2aaf935c154acba925053d2b720b395d8b79ed93e917fa355b7c', '2026-12-04 20:26:52', NULL, '2026-12-04 08:26:52'),
(435, 5, 'CLB', 'c6f71e3ba0dd916dddfe94cd4f20889ab1ca3a0bbeab0cb59b4b04753509ff55', '2026-12-05 15:35:11', NULL, '2026-12-05 03:35:11'),
(436, 7, 'CLP', '72fb0bae26e36f0df176941cb5418cfb8cec5b0bffa8fa2b0d7fce2d3152b177', '2026-12-05 15:35:30', NULL, '2026-12-05 03:35:30'),
(437, 5, 'CLB', 'e2a21deaa19f9fa47f714845a70b2c1cd608315031509ef3993ea7b2ea19ad63', '2026-12-05 16:25:21', NULL, '2026-12-05 04:25:21'),
(438, 7, 'CLP', 'b4968db817e31ec2ce11f314f579825bde33ed957a44238c16e9e5a753183c80', '2026-12-05 16:46:04', NULL, '2026-12-05 04:46:04'),
(439, 5, 'CLB', '16bd792742a0726ee15bf02e7913e31a8b19e82727971198bf31b045d9295d33', '2026-12-05 21:35:22', NULL, '2026-12-05 09:35:22'),
(440, 7, 'CLP', '834f5cfa300501b45081ee5fef7e98b06953d2d6ab072dd4f508d5c82fc29a81', '2026-12-05 21:35:30', NULL, '2026-12-05 09:35:30'),
(441, 5, 'CLB', '158a2a5d55622da2f0edfd2900e968f1d2154e0b7dda244bde44469b51ffa78d', '2026-12-06 15:23:06', NULL, '2026-12-06 03:23:06'),
(442, 5, 'CLB', '22201d3ee538941499cc923bef37e1d51038ee0dcca959f8b2be46aff048e911', '2026-12-06 15:25:04', NULL, '2026-12-06 03:25:04'),
(443, 7, 'CLP', 'e7e5dfd81d5170052f396c8bc6000f88f93e789b1bd777c073c6f92383e29586', '2026-12-06 15:25:36', NULL, '2026-12-06 03:25:36'),
(444, 5, 'CLB', '4007fd809115ec0ffc69288e07937667ca8cc68f5d0ddd7f360d7130f76f48ec', '2026-12-07 14:03:45', NULL, '2026-12-07 02:03:45'),
(445, 7, 'CLP', '0c52f1f9e7abbfac90a6bded131be6a4907d4fbd9a66ef11a813eb529d3a22f5', '2026-12-07 14:03:49', NULL, '2026-12-07 02:03:49'),
(446, 1, 'CEO', 'a134f152d71704f9e6579f9db4a33a97003660975730876b8f0e44c6e28abeb3', '2026-12-07 14:10:43', NULL, '2026-12-07 02:10:43'),
(447, 1, 'CEO', '0f14e801c2bf6fa0c599b3dbefd3b08d26344cbaa1dc6bc5a083cf523122de74', '2026-12-07 15:25:59', NULL, '2026-12-07 03:25:59'),
(448, 1, 'CEO', 'f1ec748bcb178bcff3ccf012c4e6e1f460b9af40e2024710fca45b7e2adf89e2', '2026-12-07 16:08:07', '2026-12-07 04:15:34', '2026-12-07 04:08:07'),
(449, 31, 'CLB', '9a42a4e1b208fe42f8a08ea9111846c4d9ae08a59b4595762311a4caf2b6d254', '2026-12-07 16:12:39', NULL, '2026-12-07 04:12:39'),
(450, 30, 'NAV', '8a4d23dd5821204f39d0810828b40008030a8c9a09ab6c5387b6e786b3a2dad2', '2026-12-07 16:15:44', NULL, '2026-12-07 04:15:44'),
(451, 1, 'CEO', '78f9523413e59ac153dfa0fee59bae7713a872701d89d764ef5f551758a75603', '2026-12-07 16:50:58', NULL, '2026-12-07 04:50:58'),
(452, 31, 'CLB', '42a81fb906024e0ea8a069839cab9ab8173c3f288ae875daa9e941baa9fabce6', '2026-12-07 18:25:51', NULL, '2026-12-07 06:25:51'),
(453, 31, 'CLB', 'd73c9374dbb20ba98fd8bf7a86f83e55041b949f778e4aaa1e3778da62d3a6d2', '2026-12-07 18:28:12', NULL, '2026-12-07 06:28:12'),
(454, 1, 'CEO', '8cf6e618dbb8117152fd6d9a01929ebd6187ff286d616b3b23f627a825800be1', '2026-12-07 18:32:41', '2026-12-07 06:34:44', '2026-12-07 06:32:41'),
(455, 5, 'CLB', 'fc93d0e8c578a18f15b5fb8d159eb1ce00bfb3298cc99c3c8d40e63cca453ab7', '2026-12-07 18:35:24', NULL, '2026-12-07 06:35:24'),
(456, 7, 'CLP', '0b4797f0b6e0b2ac2207da2c431dba330f98cfc53b28547f6ddc9ea0aff149c4', '2026-12-07 18:36:55', NULL, '2026-12-07 06:36:55'),
(457, 5, 'CLB', 'be84f21638492fa60224bb5f1fbca06df2cd54b66e5be27fac40850395a5491b', '2026-12-07 21:07:39', NULL, '2026-12-07 09:07:39'),
(458, 5, 'CLB', '2bea34a11b1f7593643b956cdf4ea36748776480a040122e5a431e2c8602484d', '2026-12-07 21:13:53', NULL, '2026-12-07 09:13:53'),
(459, 5, 'CLB', '7eccf53c9d7bde196d66a4386b0849f3cae9342588f10faad572775145ca15cc', '2026-12-07 21:17:29', '2026-12-07 09:19:02', '2026-12-07 09:17:29'),
(460, 5, 'CLB', '03f41eeaa3691cddafb44d9a6d5abd1e99d0d12194c68569325583740a21d0b5', '2026-12-07 21:36:35', NULL, '2026-12-07 09:36:35'),
(461, 5, 'CLB', '2742afdf960ad77468977f449931ad2d26748096d61265878f578961206bae8d', '2026-12-07 21:46:06', NULL, '2026-12-07 09:46:06'),
(462, 7, 'CLP', 'a50cb003bb139e45dbefb88e33ebce8a28592d9f3fe98c0f06e3cb62939c6584', '2026-12-07 21:49:30', NULL, '2026-12-07 09:49:30'),
(463, 5, 'CLB', 'ae9a8126111a75a0e7bdbdc7908cd0d4ef9ffb3727a22279295f5d97cba628ba', '2026-12-07 22:32:52', NULL, '2026-12-07 10:32:52'),
(464, 7, 'CLP', 'a5afff2de348dec1994ed7ad8765efeeb2d0b5bea97fe709feb7802b9ce724d8', '2026-12-07 22:34:58', NULL, '2026-12-07 10:34:58');
INSERT INTO `auth_sessions` (`id`, `user_id`, `active_role`, `token_hash`, `expires_at`, `revoked_at`, `created_at`) VALUES
(465, 7, 'CLP', '328449710a235d0a743b305284aeee46eb8d9bbc51fe5150c94b9e5864e1e5e8', '2026-12-08 14:50:56', NULL, '2026-12-08 02:50:56'),
(466, 5, 'CLB', 'e5d9aec75eb70ce63e64e3ce6786870e541b11fd322651ba853c7cbff9970061', '2026-12-08 14:51:02', NULL, '2026-12-08 02:51:02'),
(467, 5, 'CLB', 'f517877c07ae1373811e7ad543bb442666740fca98c446bee79ad7df8f2da2bb', '2026-12-08 18:39:17', NULL, '2026-12-08 06:39:17'),
(468, 7, 'CLP', 'df3fd126d99983cd7e59beb325ac9ad5c01f0473be689f9186b7a98f2dc34487', '2026-12-08 18:40:20', NULL, '2026-12-08 06:40:20'),
(469, 5, 'CLB', '74e249d92edb87a798de979435d01c190070210fa8f574efd4da61676c1e4a85', '2026-12-09 14:11:01', NULL, '2026-12-09 02:11:01'),
(470, 7, 'CLP', '401b3e55e418fc2d5ff54ce8e5f9a98ca1751bc2dd0a798bb05b505f31d6e20b', '2026-12-09 14:15:10', NULL, '2026-12-09 02:15:10'),
(471, 5, 'CLB', '4091bd16766324ebf8ac52faa54461e6a80ac4d66f922dbc6e8eea4d1a46cee4', '2026-12-09 15:27:26', '2026-12-09 06:35:16', '2026-12-09 03:27:26'),
(472, 1, 'CEO', 'ddc20a00cbc47bdb8aa2687293f24663749ec571183122e684fd119655bcc6a1', '2026-12-09 18:32:37', NULL, '2026-12-09 06:32:37'),
(473, 33, 'CLB', '10a57581bb09b52ed8ee8ee24884668d350caef3761118adef75b4835524e6ab', '2026-12-09 18:36:28', '2026-12-09 06:42:28', '2026-12-09 06:36:28'),
(474, 5, 'CLB', 'da1c5866c9f95acb0eed7cfbe8c9e916466c81a9f647b9d3cba79ee7267fac08', '2026-12-09 18:42:35', '2026-12-09 06:55:20', '2026-12-09 06:42:35'),
(475, 33, 'CLB', 'd43f273f88eb01e6dcabcdb926137ab5a68948442ccdbe6dcce1b6e558e5ca4f', '2026-12-09 18:56:20', '2026-12-09 07:06:04', '2026-12-09 06:56:20'),
(476, 30, 'NAV', '5b2fd3c6f336761b75d267ec14aa6ef02e5794b2def3f02b9e02306a67ba2428', '2026-12-09 19:07:02', NULL, '2026-12-09 07:07:02'),
(477, 5, 'CLP', 'f9f6b85944999c37e17cc28b4b75b4b1f49eaf8ac32867e70dd13dc1adc709ca', '2026-12-09 19:09:21', '2026-12-09 07:09:46', '2026-12-09 07:09:21'),
(478, 5, 'CLB', '45998ae84e39de0234f6ef3501329ff13f8fc85f5039c5e51f1fac03cfa75d79', '2026-12-09 19:09:54', NULL, '2026-12-09 07:09:54'),
(479, 7, 'CLP', 'c9249996c7b93c9e27b2688cf277a97763909173297185c3f6fd85ce8966d7fc', '2026-12-09 23:01:27', NULL, '2026-12-09 11:01:27'),
(480, 5, 'CLB', '0fcee782b2ae8084755ed2c179690abfc52c0b9d89b8519f8ca82fffb2fc2f04', '2026-12-10 14:34:15', NULL, '2026-12-10 02:34:15'),
(481, 7, 'CLP', 'ed1b1caa62cfa321baca8c6da7a3f6fe95821995766c05f72e566fd6cb36cd9f', '2026-12-10 14:35:25', NULL, '2026-12-10 02:35:25'),
(482, 5, 'CLB', '411b7817c3ffb8cbcad3cb858fc7df47d2daf0c0672779b9ff093854f201dbc6', '2026-12-10 18:19:47', NULL, '2026-12-10 06:19:47'),
(483, 7, 'CLP', '16e29ded277390b2415c08dd1f098457cd87480a2dd8d0d10ffdbb66a0df9db9', '2026-12-10 19:41:57', NULL, '2026-12-10 07:41:57'),
(484, 5, 'CLB', '29329a0f892049723652c1fdf79e03e7af576dc5e6d7c50be2dfe9337bfd8459', '2026-12-11 14:21:19', NULL, '2026-12-11 02:21:19'),
(485, 7, 'CLP', '2123fdba9959abc005b0b80d82109d906a85f94f8b064d9c9d4e6aa26443b6fc', '2026-12-11 14:21:29', NULL, '2026-12-11 02:21:29'),
(486, 5, 'CLB', 'a3e4185c0ddd566f6f628cc5ed1b4b2d84fe7a669d5e425ed66b8bc97176809b', '2026-12-11 17:08:32', NULL, '2026-12-11 05:08:32'),
(487, 1, 'CEO', '51a51a4af15ca6548a0b214a57ed29184e643d418c81d7e2b5e6b8d4d5a2ff44', '2026-12-11 17:53:01', '2026-12-11 05:53:08', '2026-12-11 05:53:01'),
(488, 1, 'CEO', 'd7817f93495369ee8d884f00bb06ee003c489a7f38854f05a836a27f49f71383', '2026-12-11 18:03:55', '2026-12-11 06:04:00', '2026-12-11 06:03:55'),
(489, 5, 'CLB', '861b6ebff19f2a064bb25491344097cb25d5d592364998b3be4483ec717b6272', '2026-12-11 18:31:54', NULL, '2026-12-11 06:31:54'),
(490, 1, 'CEO', '4d3ab25b3f3aa15468f67cf62ad0131d827d81acc40115cfe9fd4006bb0aaf22', '2026-12-11 18:41:29', NULL, '2026-12-11 06:41:29'),
(491, 1, 'CEO', '3b831cf0f9d90a8c323e7e065f8cb9ce3e03e0c1e782375dc908343ff53d6a49', '2026-12-11 19:08:07', '2026-12-11 07:08:08', '2026-12-11 07:08:07'),
(492, 1, 'CEO', 'ebe58c9643fbda0fdaa36e80093e556278066e08d3ca9289f3ec67960fb8b549', '2026-12-11 19:08:19', '2026-12-11 07:08:21', '2026-12-11 07:08:19'),
(493, 1, 'CEO', 'b74de9c050cd01930f83980461ddba30b39ed828e47a7c07577171c7da33bc7d', '2026-12-11 21:43:21', NULL, '2026-12-11 09:43:21'),
(494, 1, 'CEO', 'a5ba39eba7839a36b15e9e7fd72230f00d21b85a432e52053b09f7a42d3415f6', '2026-12-12 14:43:55', NULL, '2026-12-12 02:43:55'),
(495, 7, 'CLP', '414834dbe72de937cf628d7cd7b79a51bb6c269be1b624249e7b2c9b48ed6078', '2026-12-12 20:34:51', NULL, '2026-12-12 08:34:51'),
(496, 7, 'CLP', '4dd833c7717194ecf00567413761267beb8402d06d42d010a397cd3c255e9b93', '2026-12-12 20:35:21', NULL, '2026-12-12 08:35:21'),
(497, 5, 'CLB', 'fa0231436c8b4d514bc48742b44e82216c8ebb22c3b02425663bfbaf7e720e61', '2026-12-12 20:40:48', NULL, '2026-12-12 08:40:48'),
(498, 5, 'CLB', '86c69d47d4ea95c2ddbc62b96472e1c6f609b8da4ea8d7f541df5686e0ad2ed4', '2026-12-14 14:08:46', NULL, '2026-12-14 02:08:46'),
(499, 7, 'CLP', '12366016a057c767be03787aa4b0ea0ea85488d1c3eb59f610d7406ea0b8f92f', '2026-12-14 14:09:49', NULL, '2026-12-14 02:09:49'),
(500, 1, 'CEO', 'b46965984196aa3303d11666548fd82b57618c2d2ffbd6574431df9c15d3237c', '2026-12-14 14:11:08', NULL, '2026-12-14 02:11:08'),
(501, 1, 'CEO', 'eec7b075892ae72d65844b0609ed682d0524b92c2ba6a75d5619e150446568ad', '2026-12-14 14:53:27', NULL, '2026-12-14 02:53:27'),
(502, 1, 'CEO', '0c38e4c990bb3c524596700ba49fc6a244816528b96634cb98a7949c1e599240', '2026-12-14 16:52:40', '2026-12-14 04:52:50', '2026-12-14 04:52:40'),
(503, 1, 'CEO', 'd1af6dbedb49659940cbb7d24a3352fcee2ebb757275f687aae73359e87f240c', '2026-12-14 16:52:56', '2026-12-14 04:53:20', '2026-12-14 04:52:56');

-- --------------------------------------------------------

--
-- Table structure for table `bank_accounts`
--

CREATE TABLE `bank_accounts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `financial_account_id` bigint(20) UNSIGNED DEFAULT NULL,
  `bank_name` varchar(120) NOT NULL,
  `account_name` varchar(160) NOT NULL,
  `account_number_masked` varchar(64) NOT NULL,
  `currency` char(3) NOT NULL,
  `status` enum('Active','Closed') NOT NULL DEFAULT 'Active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bank_reconciliations`
--

CREATE TABLE `bank_reconciliations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `bank_account_id` bigint(20) UNSIGNED NOT NULL,
  `statement_reference` varchar(100) NOT NULL,
  `statement_balance` decimal(18,2) NOT NULL,
  `ledger_balance` decimal(18,2) NOT NULL,
  `discrepancy` decimal(18,2) NOT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `reconciled_by` bigint(20) UNSIGNED NOT NULL,
  `reconciled_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bnk_debts`
--

CREATE TABLE `bnk_debts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `reference` varchar(64) NOT NULL,
  `creditor` varchar(160) NOT NULL,
  `debtor` varchar(160) NOT NULL,
  `principal` decimal(18,2) NOT NULL,
  `currency` char(3) NOT NULL,
  `interest_rate` decimal(7,4) NOT NULL DEFAULT 0.0000,
  `due_date` date DEFAULT NULL,
  `status` enum('Pending','Active','Partially Paid','Paid','Overdue','Written Off') NOT NULL DEFAULT 'Active',
  `created_by` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `commuter_profiles`
--

CREATE TABLE `commuter_profiles` (
  `user_id` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `commuter_profiles`
--

INSERT INTO `commuter_profiles` (`user_id`) VALUES
(5),
(31),
(33);

-- --------------------------------------------------------

--
-- Table structure for table `commuter_saved_places`
--

CREATE TABLE `commuter_saved_places` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(80) NOT NULL,
  `label` varchar(255) NOT NULL,
  `latitude` decimal(10,7) NOT NULL,
  `longitude` decimal(10,7) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `commuter_saved_places`
--

INSERT INTO `commuter_saved_places` (`id`, `user_id`, `name`, `label`, `latitude`, `longitude`, `created_at`, `updated_at`) VALUES
(43, 5, 'Home', 'P. Cabantan Street, Cebu City, Central Visayas', 10.3197499, 123.9089662, '2026-11-21 04:52:09', '2026-11-21 04:52:09');

-- --------------------------------------------------------

--
-- Table structure for table `conversations`
--

CREATE TABLE `conversations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `commuter_user_id` bigint(20) UNSIGNED NOT NULL,
  `rider_user_id` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `conversations`
--

INSERT INTO `conversations` (`id`, `commuter_user_id`, `rider_user_id`, `created_at`) VALUES
(1, 5, 7, '2026-11-24 06:17:14');

-- --------------------------------------------------------

--
-- Table structure for table `conversation_messages`
--

CREATE TABLE `conversation_messages` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `conversation_id` bigint(20) UNSIGNED NOT NULL,
  `sender_user_id` bigint(20) UNSIGNED NOT NULL,
  `body` varchar(1000) NOT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `conversation_messages`
--

INSERT INTO `conversation_messages` (`id`, `conversation_id`, `sender_user_id`, `body`, `photo_path`, `created_at`) VALUES
(1, 1, 5, 'Sir asa naka?', NULL, '2026-11-02 08:14:05'),
(2, 1, 5, 'sir?', NULL, '2026-11-02 08:14:43'),
(3, 1, 7, 'Dong', NULL, '2026-11-02 08:53:31'),
(4, 1, 5, 'Yes yot?', NULL, '2026-11-02 09:26:12'),
(5, 1, 5, '?', NULL, '2026-11-02 09:26:21'),
(6, 1, 5, 'Yot?', NULL, '2026-11-02 09:30:07'),
(7, 1, 7, 'Dong?', NULL, '2026-11-02 10:34:52'),
(8, 1, 5, 'Yes', NULL, '2026-11-02 10:35:00'),
(9, 1, 7, '', 'uploads/messages/bea1bb9be05c0c4b6b8266338fb40efd.jpg', '2026-11-02 10:35:17'),
(10, 1, 7, 'Eyyyy', NULL, '2026-11-04 01:53:04'),
(11, 1, 5, 'yot?', NULL, '2026-11-04 02:51:47'),
(12, 1, 5, 'Doy?', NULL, '2026-11-04 02:52:07'),
(13, 1, 7, 'Gwapo ka?', NULL, '2026-11-04 02:52:37'),
(14, 1, 7, 'Dong?', NULL, '2026-11-04 03:24:18'),
(15, 1, 5, 'Nano man?', NULL, '2026-11-04 03:24:31'),
(16, 1, 7, 'Wala lang', NULL, '2026-11-04 03:25:05'),
(17, 1, 5, 'Sir asa ka?', NULL, '2026-11-06 03:49:40'),
(18, 1, 7, 'Otw na ma\'am', NULL, '2026-11-06 03:49:49'),
(19, 1, 5, '', 'uploads/messages/d2ba656e321c6b34545d01f5cf25f272.jpg', '2026-11-06 03:50:35'),
(20, 1, 7, 'Dong', NULL, '2026-11-17 03:29:23'),
(21, 1, 5, 'ohh', NULL, '2026-11-17 03:29:46'),
(22, 1, 7, 'OTW nako', NULL, '2026-11-17 03:29:53'),
(23, 1, 7, 'Dong?', NULL, '2026-11-20 07:15:37'),
(24, 1, 5, 'Tiyo?', NULL, '2026-11-20 07:15:49'),
(25, 1, 5, '', 'uploads/messages/2fedd7a22c936db0642237fd95307b8d.jpg', '2026-11-20 07:15:58'),
(26, 1, 5, 'Asa naka?', NULL, '2026-11-20 07:16:21'),
(32, 1, 5, 'Dong?', NULL, '2026-11-24 07:51:59'),
(33, 1, 7, 'nano?', NULL, '2026-11-24 08:52:56'),
(34, 1, 7, 'nano?', NULL, '2026-11-24 08:53:09'),
(35, 1, 5, 'ha?', NULL, '2026-11-24 08:53:37'),
(36, 1, 5, 'yot?', NULL, '2026-11-24 09:55:05'),
(37, 1, 7, 'nano', NULL, '2026-11-24 11:09:26'),
(38, 1, 7, 'd lage managad', NULL, '2026-11-24 11:18:03'),
(39, 1, 5, 'Sir Marvin Bayot', NULL, '2026-11-24 11:18:25'),
(40, 1, 5, 'yo', NULL, '2026-11-25 05:07:51');

-- --------------------------------------------------------

--
-- Table structure for table `conversation_message_reads`
--

CREATE TABLE `conversation_message_reads` (
  `conversation_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `last_read_id` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `conversation_message_reads`
--

INSERT INTO `conversation_message_reads` (`conversation_id`, `user_id`, `last_read_id`, `updated_at`) VALUES
(1, 5, 40, '2026-11-25 05:07:51'),
(1, 7, 40, '2026-11-25 05:07:55');

-- --------------------------------------------------------

--
-- Table structure for table `current_locations`
--

CREATE TABLE `current_locations` (
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `latitude` decimal(10,7) NOT NULL,
  `longitude` decimal(10,7) NOT NULL,
  `accuracy_meters` decimal(8,2) DEFAULT NULL,
  `recorded_at` datetime NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `current_locations`
--

INSERT INTO `current_locations` (`user_id`, `latitude`, `longitude`, `accuracy_meters`, `recorded_at`, `updated_at`) VALUES
(5, 10.3116970, 123.8935260, 185.00, '2026-12-14 05:31:47', '2026-12-14 05:31:47'),
(7, 10.3116970, 123.8935260, 185.00, '2026-12-14 05:27:05', '2026-12-14 05:27:05'),
(31, 10.3116970, 123.8935260, 185.00, '2026-12-07 06:36:59', '2026-12-07 06:36:59'),
(33, 10.3116970, 123.8935260, 185.00, '2026-12-09 07:06:03', '2026-12-09 07:06:03');

-- --------------------------------------------------------

--
-- Table structure for table `dashboard_customization_settings`
--

CREATE TABLE `dashboard_customization_settings` (
  `role` varchar(3) NOT NULL,
  `accent_hex` varchar(8) NOT NULL DEFAULT 'FF1D63D8',
  `appearance` varchar(10) NOT NULL DEFAULT 'auto',
  `marker_path` varchar(255) DEFAULT NULL,
  `destination_marker_path` varchar(255) DEFAULT NULL,
  `updated_by` bigint(20) UNSIGNED DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `dashboard_customization_settings`
--

INSERT INTO `dashboard_customization_settings` (`role`, `accent_hex`, `appearance`, `marker_path`, `destination_marker_path`, `updated_by`, `updated_at`) VALUES
('CLB', 'FF1D63D8', 'auto', NULL, NULL, NULL, '2026-12-11 09:52:02'),
('CLP', 'FF1D63D8', 'auto', NULL, NULL, NULL, '2026-12-11 09:52:02');

-- --------------------------------------------------------

--
-- Table structure for table `debt_payments`
--

CREATE TABLE `debt_payments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `debt_id` bigint(20) UNSIGNED NOT NULL,
  `reference` varchar(64) NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `currency` char(3) NOT NULL,
  `payment_date` date NOT NULL,
  `recorded_by` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `financial_accounts`
--

CREATE TABLE `financial_accounts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `owner_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `name` varchar(160) NOT NULL,
  `account_type` enum('BCS','BNK','Organization','External') NOT NULL,
  `currency` char(3) NOT NULL,
  `status` enum('Active','Frozen','Closed') NOT NULL DEFAULT 'Active',
  `approval_threshold` decimal(18,2) NOT NULL DEFAULT 0.00,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `financial_approvals`
--

CREATE TABLE `financial_approvals` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `transaction_id` bigint(20) UNSIGNED NOT NULL,
  `approver_user_id` bigint(20) UNSIGNED NOT NULL,
  `decision` enum('Approved','Rejected') NOT NULL,
  `note` varchar(255) DEFAULT NULL,
  `decided_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `financial_audit_logs`
--

CREATE TABLE `financial_audit_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `actor_user_id` bigint(20) UNSIGNED NOT NULL,
  `action` varchar(100) NOT NULL,
  `transaction_id` bigint(20) UNSIGNED DEFAULT NULL,
  `details` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`details`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `financial_transactions`
--

CREATE TABLE `financial_transactions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `reference` varchar(64) NOT NULL,
  `idempotency_key` varchar(100) NOT NULL,
  `transaction_type` enum('Send','Deposit','Withdrawal') NOT NULL,
  `source_account_id` bigint(20) UNSIGNED NOT NULL,
  `destination_account_id` bigint(20) UNSIGNED NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `currency` char(3) NOT NULL,
  `purpose` varchar(255) NOT NULL,
  `status` enum('Pending Approval','Approved','Processing','Completed','Rejected','Failed','Cancelled') NOT NULL DEFAULT 'Pending Approval',
  `initiated_by` bigint(20) UNSIGNED NOT NULL,
  `approved_by` bigint(20) UNSIGNED DEFAULT NULL,
  `external_reference` varchar(120) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `completed_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `fund_requests`
--

CREATE TABLE `fund_requests` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `reference` varchar(64) NOT NULL,
  `requesting_account_id` bigint(20) UNSIGNED NOT NULL,
  `intended_source_account_id` bigint(20) UNSIGNED NOT NULL,
  `requested_by` bigint(20) UNSIGNED NOT NULL,
  `idempotency_key` varchar(100) NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `currency` char(3) NOT NULL,
  `purpose` varchar(255) NOT NULL,
  `status` enum('Pending','Approved','Rejected','Cancelled','Fulfilled') NOT NULL DEFAULT 'Pending',
  `decided_by` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `decided_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `ledger_entries`
--

CREATE TABLE `ledger_entries` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `transaction_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED NOT NULL,
  `entry_type` enum('Debit','Credit') NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `currency` char(3) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `location_history`
--

CREATE TABLE `location_history` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `latitude` decimal(10,7) NOT NULL,
  `longitude` decimal(10,7) NOT NULL,
  `recorded_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `type` varchar(80) NOT NULL,
  `title` varchar(160) NOT NULL,
  `message` varchar(500) NOT NULL,
  `read_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`id`, `user_id`, `type`, `title`, `message`, `read_at`, `created_at`) VALUES
(22, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-02 08:13:42', '2026-11-02 08:13:22'),
(23, 5, 'ride.accepted', 'Rider assigned', 'A Rider accepted your ride request.', '2026-11-02 08:49:09', '2026-11-02 08:13:29'),
(24, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-11-02 08:49:09', '2026-11-02 08:14:29'),
(25, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-02 08:49:09', '2026-11-02 08:14:56'),
(26, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-02 08:49:09', '2026-11-02 08:15:09'),
(27, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-02 08:49:38', '2026-11-02 08:49:26'),
(28, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-02 09:52:13', '2026-11-02 08:49:30'),
(29, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-02 09:52:13', '2026-11-02 08:49:33'),
(30, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-02 09:52:13', '2026-11-02 08:49:38'),
(31, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-02 08:50:00', '2026-11-02 08:49:51'),
(32, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-02 09:52:13', '2026-11-02 08:49:53'),
(33, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-02 09:52:13', '2026-11-02 08:49:57'),
(34, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-02 09:52:13', '2026-11-02 08:50:00'),
(35, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-02 09:52:09', '2026-11-02 08:53:18'),
(36, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-02 09:52:13', '2026-11-02 08:53:22'),
(37, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-02 09:52:13', '2026-11-02 09:52:02'),
(38, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-02 09:52:13', '2026-11-02 09:52:08'),
(39, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-02 10:35:46', '2026-11-02 10:34:39'),
(40, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-02 10:35:55', '2026-11-02 10:34:44'),
(41, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-02 10:35:55', '2026-11-02 10:35:44'),
(42, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-02 10:35:55', '2026-11-02 10:35:46'),
(43, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-03 08:05:05', '2026-11-03 06:57:20'),
(44, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-04 01:54:13', '2026-11-04 01:52:50'),
(45, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-04 03:16:48', '2026-11-04 01:52:57'),
(46, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-04 03:16:48', '2026-11-04 03:10:10'),
(47, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-04 03:16:48', '2026-11-04 03:16:34'),
(48, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-04 04:11:04', '2026-11-04 03:23:55'),
(49, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-04 04:11:17', '2026-11-04 03:24:09'),
(50, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-04 04:11:17', '2026-11-04 04:11:02'),
(51, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-04 04:11:17', '2026-11-04 04:11:04'),
(52, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-04 04:50:36', '2026-11-04 04:32:50'),
(53, 5, 'ride.rejected', 'Rider declined', 'dsfs declined your ride request. Choose another Rider.', '2026-11-04 04:50:37', '2026-11-04 04:33:46'),
(54, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-04 04:50:36', '2026-11-04 04:46:21'),
(55, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-04 04:50:37', '2026-11-04 04:46:26'),
(56, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-04 04:50:37', '2026-11-04 04:50:23'),
(57, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-04 04:50:37', '2026-11-04 04:50:36'),
(58, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-04 06:44:10', '2026-11-04 06:43:33'),
(59, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-04 06:44:04', '2026-11-04 06:43:39'),
(60, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-04 06:44:04', '2026-11-04 06:43:53'),
(61, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-04 06:44:04', '2026-11-04 06:43:54'),
(62, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-04 07:08:00', '2026-11-04 07:07:45'),
(63, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-04 07:15:55', '2026-11-04 07:07:49'),
(64, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-04 07:15:55', '2026-11-04 07:07:56'),
(65, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-04 07:15:55', '2026-11-04 07:08:00'),
(66, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-04 07:24:11', '2026-11-04 07:18:48'),
(67, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-04 07:19:09', '2026-11-04 07:18:57'),
(68, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Cancelled.', '2026-11-04 07:19:09', '2026-11-04 07:19:07'),
(71, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-04 08:34:47', '2026-11-04 08:33:22'),
(72, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-04 08:34:52', '2026-11-04 08:33:40'),
(73, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-04 08:34:52', '2026-11-04 08:34:36'),
(74, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-04 08:34:52', '2026-11-04 08:34:47'),
(97, 5, 'points.topped_up', 'Points added', '100.00 points added. Reason: Points topped up. New balance: 100.00.', '2026-11-05 03:55:33', '2026-11-05 03:55:14'),
(98, 7, 'points.topped_up', 'Points added', '100.00 points added. Reason: Points topped up. New balance: 100.00.', '2026-11-05 04:43:21', '2026-11-05 04:43:11'),
(99, 7, 'points.reverted', 'Points reversed', 'An administrator reverted entry #14: 100.00 points taken back. Reason: Reverted entry #14. New balance: 0.00.', '2026-11-05 04:50:55', '2026-11-05 04:43:45'),
(100, 7, 'points.topped_up', 'Points added', '100.00 points added. Reason: Points topped up. New balance: 100.00.', '2026-11-05 04:50:55', '2026-11-05 04:45:48'),
(101, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-05 04:50:55', '2026-11-05 04:50:17'),
(102, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-05 04:51:03', '2026-11-05 04:50:48'),
(103, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 95.00.', '2026-11-05 04:51:03', '2026-11-05 04:50:48'),
(104, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 95.00.', '2026-11-05 04:50:55', '2026-11-05 04:50:48'),
(105, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-05 04:51:03', '2026-11-05 04:50:54'),
(106, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-05 04:51:03', '2026-11-05 04:50:55'),
(116, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-05 08:52:06', '2026-11-05 08:51:48'),
(117, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-05 08:52:18', '2026-11-05 08:51:58'),
(118, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 90.00.', '2026-11-05 08:52:18', '2026-11-05 08:51:58'),
(119, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 90.00.', '2026-11-05 08:52:06', '2026-11-05 08:51:59'),
(120, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-05 08:52:18', '2026-11-05 08:52:04'),
(121, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-05 08:52:18', '2026-11-05 08:52:06'),
(122, 5, 'points.topped_up', 'Points added', '10.00 points added. Reason: Points topped up. New balance: 100.00.', '2026-11-06 03:46:56', '2026-11-06 03:46:43'),
(123, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-06 03:47:58', '2026-11-06 03:47:41'),
(124, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-06 03:48:11', '2026-11-06 03:47:46'),
(125, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 95.00.', '2026-11-06 03:48:11', '2026-11-06 03:47:46'),
(126, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 85.00.', '2026-11-06 03:47:58', '2026-11-06 03:47:46'),
(127, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-06 03:48:11', '2026-11-06 03:47:52'),
(128, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-06 03:48:11', '2026-11-06 03:47:58'),
(129, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-06 03:50:50', '2026-11-06 03:49:19'),
(130, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-06 03:51:04', '2026-11-06 03:49:23'),
(131, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 90.00.', '2026-11-06 03:51:04', '2026-11-06 03:49:23'),
(132, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 80.00.', '2026-11-06 03:50:50', '2026-11-06 03:49:23'),
(133, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-06 03:51:04', '2026-11-06 03:50:14'),
(134, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-06 03:51:04', '2026-11-06 03:50:50'),
(135, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-06 05:02:25', '2026-11-06 05:02:01'),
(136, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-06 05:02:31', '2026-11-06 05:02:04'),
(137, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 85.00.', '2026-11-06 05:02:31', '2026-11-06 05:02:04'),
(138, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 75.00.', '2026-11-06 05:02:25', '2026-11-06 05:02:04'),
(139, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-06 05:02:31', '2026-11-06 05:02:20'),
(140, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-06 05:02:31', '2026-11-06 05:02:25'),
(141, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-06 08:27:28', '2026-11-06 08:26:37'),
(142, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-06 08:27:37', '2026-11-06 08:26:42'),
(143, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 80.00.', '2026-11-06 08:27:37', '2026-11-06 08:26:42'),
(144, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 70.00.', '2026-11-06 08:27:28', '2026-11-06 08:26:42'),
(145, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-06 08:27:37', '2026-11-06 08:27:01'),
(146, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-06 08:27:37', '2026-11-06 08:27:28'),
(147, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-06 08:28:07', '2026-11-06 08:28:00'),
(148, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-06 08:28:21', '2026-11-06 08:28:01'),
(149, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 75.00.', '2026-11-06 08:28:21', '2026-11-06 08:28:01'),
(150, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 65.00.', '2026-11-06 08:28:07', '2026-11-06 08:28:01'),
(151, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-06 08:28:21', '2026-11-06 08:28:05'),
(152, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-06 08:28:21', '2026-11-06 08:28:06'),
(153, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-06 08:28:59', '2026-11-06 08:28:45'),
(154, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-06 09:10:47', '2026-11-06 08:28:48'),
(155, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 70.00.', '2026-11-06 09:10:47', '2026-11-06 08:28:48'),
(156, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 60.00.', '2026-11-06 08:28:59', '2026-11-06 08:28:48'),
(157, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-06 09:10:47', '2026-11-06 08:28:53'),
(158, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-06 09:10:47', '2026-11-06 08:28:59'),
(159, 5, 'points.topped_up', 'Points added', '10.00 points added. Reason: Due to your honesty. New balance: 80.00.', '2026-11-06 09:10:47', '2026-11-06 08:30:54'),
(160, 5, 'points.reverted', 'Points reversed', 'An administrator reverted entry #40: 10.00 points taken back. Reason: Reverted entry #40. New balance: 70.00.', '2026-11-06 09:10:47', '2026-11-06 08:31:33'),
(161, 7, 'points.reverted', 'Points reversed', 'An administrator reverted entry #39: 5.00 points returned. Reason: Reverted entry #39. New balance: 65.00.', '2026-11-06 09:10:40', '2026-11-06 08:47:03'),
(162, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-06 09:10:40', '2026-11-06 09:09:45'),
(163, 5, 'ride.rejected', 'Rider declined', 'dsfs declined your ride request. Choose another Rider.', '2026-11-06 09:10:47', '2026-11-06 09:10:00'),
(164, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-06 09:10:40', '2026-11-06 09:10:16'),
(165, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-06 09:10:47', '2026-11-06 09:10:28'),
(166, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 65.00.', '2026-11-06 09:10:47', '2026-11-06 09:10:28'),
(167, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 60.00.', '2026-11-06 09:10:40', '2026-11-06 09:10:28'),
(168, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-06 09:10:47', '2026-11-06 09:10:36'),
(169, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-06 09:10:47', '2026-11-06 09:10:39'),
(170, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-07 07:18:28', '2026-11-07 07:16:59'),
(171, 5, 'ride.rejected', 'Rider declined', 'dsfs declined your ride request. Choose another Rider.', '2026-11-07 07:18:38', '2026-11-07 07:17:10'),
(172, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-07 07:18:28', '2026-11-07 07:17:15'),
(173, 5, 'ride.rejected', 'Rider declined', 'dsfs declined your ride request. Choose another Rider.', '2026-11-07 07:18:38', '2026-11-07 07:17:20'),
(174, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-07 07:18:28', '2026-11-07 07:17:52'),
(175, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-07 07:18:38', '2026-11-07 07:17:58'),
(176, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 60.00.', '2026-11-07 07:18:38', '2026-11-07 07:17:58'),
(177, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 55.00.', '2026-11-07 07:18:28', '2026-11-07 07:17:58'),
(178, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-07 07:18:38', '2026-11-07 07:18:20'),
(179, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-07 07:18:38', '2026-11-07 07:18:28'),
(180, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-07 07:30:24', '2026-11-07 07:23:07'),
(181, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-07 07:30:37', '2026-11-07 07:23:12'),
(182, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 55.00.', '2026-11-07 07:30:37', '2026-11-07 07:23:12'),
(183, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 50.00.', '2026-11-07 07:30:24', '2026-11-07 07:23:12'),
(184, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-07 07:30:37', '2026-11-07 07:23:19'),
(185, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-07 07:30:37', '2026-11-07 07:30:23'),
(186, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-07 07:32:56', '2026-11-07 07:31:24'),
(187, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-07 07:33:09', '2026-11-07 07:31:27'),
(188, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 50.00.', '2026-11-07 07:33:09', '2026-11-07 07:31:27'),
(189, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 45.00.', '2026-11-07 07:32:56', '2026-11-07 07:31:27'),
(190, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-07 07:33:09', '2026-11-07 07:31:40'),
(191, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-07 07:33:09', '2026-11-07 07:32:56'),
(192, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-07 07:45:40', '2026-11-07 07:45:24'),
(193, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-07 07:45:55', '2026-11-07 07:45:33'),
(194, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 45.00.', '2026-11-07 07:45:55', '2026-11-07 07:45:33'),
(195, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 40.00.', '2026-11-07 07:45:40', '2026-11-07 07:45:33'),
(196, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-07 07:45:55', '2026-11-07 07:45:38'),
(197, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-07 07:45:55', '2026-11-07 07:45:40'),
(198, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-07 07:48:19', '2026-11-07 07:48:11'),
(199, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-07 08:24:34', '2026-11-07 07:48:13'),
(200, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 40.00.', '2026-11-07 08:24:34', '2026-11-07 07:48:14'),
(201, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 35.00.', '2026-11-07 07:48:19', '2026-11-07 07:48:14'),
(202, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-07 08:24:34', '2026-11-07 07:48:17'),
(203, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-07 08:24:34', '2026-11-07 07:48:19'),
(204, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Current location.', '2026-11-07 08:18:21', '2026-11-07 08:18:06'),
(205, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-07 08:24:34', '2026-11-07 08:18:09'),
(206, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 35.00.', '2026-11-07 08:24:34', '2026-11-07 08:18:09'),
(207, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 30.00.', '2026-11-07 08:18:21', '2026-11-07 08:18:09'),
(208, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-07 08:24:34', '2026-11-07 08:18:17'),
(209, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-07 08:24:34', '2026-11-07 08:18:21'),
(210, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-07 08:24:26', '2026-11-07 08:24:03'),
(211, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-07 08:24:34', '2026-11-07 08:24:14'),
(212, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 30.00.', '2026-11-07 08:24:34', '2026-11-07 08:24:14'),
(213, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 25.00.', '2026-11-07 08:24:26', '2026-11-07 08:24:14'),
(214, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-07 08:24:34', '2026-11-07 08:24:23'),
(215, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-07 08:24:34', '2026-11-07 08:24:26'),
(216, 7, 'points.topped_up', 'Points added', '5.00 points added. Reason: Points topped up. New balance: 30.00.', '2026-11-07 08:36:01', '2026-11-07 08:26:02'),
(219, 5, 'points.topped_up', 'Points added', '3000.00 points added. Reason: Top-up CS20261109052213395472. New balance: 3030.00.', '2026-11-09 09:17:47', '2026-11-09 09:17:20'),
(220, 5, 'points.topped_up', 'Points added', '3000.00 points added. Reason: Top-up CS20261109094228231470. New balance: 6030.00.', '2026-11-10 02:37:08', '2026-11-09 09:43:22'),
(221, 5, 'points.reverted', 'Points reversed', 'An administrator reverted entry #62: 3000.00 points taken back. Reason: Reverted entry #62. New balance: 3030.00.', '2026-11-10 02:37:08', '2026-11-09 09:44:02'),
(222, 5, 'points.topped_up', 'Points added', '3000.00 points added. Reason: Top-up CS20261109095259996739. New balance: 6030.00.', '2026-11-10 02:37:08', '2026-11-09 09:53:11'),
(223, 5, 'points.reverted', 'Points reversed', 'An administrator reverted entry #64: 3000.00 points taken back. Reason: Reverted entry #64. New balance: 3030.00.', '2026-11-10 02:37:08', '2026-11-09 10:08:52'),
(224, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-09 10:23:58', '2026-11-09 10:23:44'),
(225, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-10 02:37:08', '2026-11-09 10:23:49'),
(226, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 3025.00.', '2026-11-10 02:37:08', '2026-11-09 10:23:49'),
(227, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 25.00.', '2026-11-09 10:23:58', '2026-11-09 10:23:49'),
(228, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-10 02:37:08', '2026-11-09 10:23:55'),
(229, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-10 02:37:08', '2026-11-09 10:23:58'),
(230, 7, 'points.topped_up', 'Points added', '3000.00 points added. Reason: Top-up CS20261109104311264306. New balance: 3025.00.', '2026-11-10 02:37:01', '2026-11-09 10:43:28'),
(231, 7, 'points.reverted', 'Points reversed', 'An administrator reverted entry #68: 3000.00 points taken back. Reason: Reverted entry #68. New balance: 25.00.', '2026-11-10 02:37:01', '2026-11-09 10:48:23'),
(232, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-10 02:37:01', '2026-11-10 02:36:07'),
(233, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-10 02:37:08', '2026-11-10 02:36:23'),
(234, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 3020.00.', '2026-11-10 02:37:08', '2026-11-10 02:36:23'),
(235, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 20.00.', '2026-11-10 02:37:01', '2026-11-10 02:36:23'),
(236, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-10 02:37:08', '2026-11-10 02:36:33'),
(237, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-10 02:37:08', '2026-11-10 02:37:00'),
(238, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-10 02:38:31', '2026-11-10 02:38:02'),
(239, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-10 02:42:20', '2026-11-10 02:38:18'),
(240, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 3015.00.', '2026-11-10 02:42:20', '2026-11-10 02:38:18'),
(241, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 15.00.', '2026-11-10 02:38:31', '2026-11-10 02:38:18'),
(242, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-10 02:42:20', '2026-11-10 02:38:27'),
(243, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-10 02:42:20', '2026-11-10 02:38:30'),
(244, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-10 02:40:30', '2026-11-10 02:39:25'),
(245, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-10 02:42:20', '2026-11-10 02:40:08'),
(246, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 3010.00.', '2026-11-10 02:42:20', '2026-11-10 02:40:08'),
(247, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 10.00.', '2026-11-10 02:40:30', '2026-11-10 02:40:08'),
(248, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-10 02:42:20', '2026-11-10 02:40:27'),
(249, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-10 02:42:20', '2026-11-10 02:40:30'),
(250, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-10 02:42:17', '2026-11-10 02:41:18'),
(251, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-10 02:42:20', '2026-11-10 02:41:58'),
(252, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 3005.00.', '2026-11-10 02:42:20', '2026-11-10 02:41:58'),
(253, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 5.00.', '2026-11-10 02:42:17', '2026-11-10 02:41:58'),
(254, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-10 02:42:20', '2026-11-10 02:42:13'),
(255, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-10 02:42:20', '2026-11-10 02:42:16'),
(256, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-10 02:42:51', '2026-11-10 02:42:34'),
(257, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-10 02:43:05', '2026-11-10 02:42:44'),
(258, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 3000.00.', '2026-11-10 02:43:05', '2026-11-10 02:42:44'),
(259, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 0.00.', '2026-11-10 02:42:51', '2026-11-10 02:42:44'),
(260, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-10 02:43:05', '2026-11-10 02:42:49'),
(261, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-10 02:43:05', '2026-11-10 02:42:51'),
(262, 7, 'points.topped_up', 'Points added', '20.00 points added. Reason: Points topped up. New balance: 20.00.', '2026-11-11 03:46:54', '2026-11-10 02:59:12'),
(263, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-11 03:46:54', '2026-11-11 03:46:09'),
(264, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-11 03:46:56', '2026-11-11 03:46:40'),
(265, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2995.00.', '2026-11-11 03:46:56', '2026-11-11 03:46:40'),
(266, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 15.00.', '2026-11-11 03:46:54', '2026-11-11 03:46:40'),
(267, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-11 03:46:56', '2026-11-11 03:46:52'),
(268, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-11 03:46:56', '2026-11-11 03:46:54'),
(269, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-12 03:01:33', '2026-11-12 03:01:07'),
(270, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-12 03:01:39', '2026-11-12 03:01:23'),
(271, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2990.00.', '2026-11-12 03:01:39', '2026-11-12 03:01:23'),
(272, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 10.00.', '2026-11-12 03:01:33', '2026-11-12 03:01:23'),
(273, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-12 03:01:39', '2026-11-12 03:01:27'),
(274, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-12 03:01:39', '2026-11-12 03:01:32'),
(275, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-12 03:05:48', '2026-11-12 03:05:31'),
(276, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-12 03:13:16', '2026-11-12 03:05:40'),
(277, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2985.00.', '2026-11-12 03:13:16', '2026-11-12 03:05:40'),
(278, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 5.00.', '2026-11-12 03:05:48', '2026-11-12 03:05:40'),
(279, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-12 03:13:16', '2026-11-12 03:05:45'),
(280, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-12 03:13:16', '2026-11-12 03:05:47'),
(281, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-12 07:21:16', '2026-11-12 07:20:39'),
(282, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-12 07:21:24', '2026-11-12 07:20:48'),
(283, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2980.00.', '2026-11-12 07:21:24', '2026-11-12 07:20:48'),
(284, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 0.00.', '2026-11-12 07:21:16', '2026-11-12 07:20:48'),
(285, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-12 07:21:24', '2026-11-12 07:21:03'),
(286, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-12 07:21:24', '2026-11-12 07:21:16'),
(287, 7, 'points.topped_up', 'Points added', '50.00 points added. Reason: Points topped up. New balance: 50.00.', '2026-11-12 07:30:47', '2026-11-12 07:23:54'),
(288, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-12 07:30:47', '2026-11-12 07:30:25'),
(289, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-12 07:30:57', '2026-11-12 07:30:39'),
(290, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2975.00.', '2026-11-12 07:30:57', '2026-11-12 07:30:39'),
(291, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 45.00.', '2026-11-12 07:30:47', '2026-11-12 07:30:39'),
(292, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-12 07:30:57', '2026-11-12 07:30:44'),
(293, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-12 07:30:57', '2026-11-12 07:30:46'),
(294, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-12 08:17:23', '2026-11-12 08:02:26'),
(295, 5, 'ride.rejected', 'Rider declined', 'dsfs declined your ride request. Choose another Rider.', '2026-11-12 08:17:26', '2026-11-12 08:02:30'),
(296, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-12 08:17:23', '2026-11-12 08:16:55'),
(297, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-12 08:17:26', '2026-11-12 08:17:09'),
(298, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2970.00.', '2026-11-12 08:17:26', '2026-11-12 08:17:09'),
(299, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 40.00.', '2026-11-12 08:17:23', '2026-11-12 08:17:09'),
(300, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-12 08:17:26', '2026-11-12 08:17:21'),
(301, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-12 08:17:26', '2026-11-12 08:17:23'),
(302, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-12 08:42:26', '2026-11-12 08:30:56'),
(303, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-12 10:15:48', '2026-11-12 08:31:04'),
(304, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2965.00.', '2026-11-12 10:15:48', '2026-11-12 08:31:04'),
(305, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 35.00.', '2026-11-12 08:42:26', '2026-11-12 08:31:04'),
(306, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-12 10:15:48', '2026-11-12 08:31:21'),
(307, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-12 10:15:48', '2026-11-12 08:42:25'),
(308, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-12 10:06:56', '2026-11-12 09:39:41'),
(309, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-12 10:15:48', '2026-11-12 10:06:48'),
(310, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2960.00.', '2026-11-12 10:15:48', '2026-11-12 10:06:48'),
(311, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 30.00.', '2026-11-12 10:06:56', '2026-11-12 10:06:48'),
(312, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-12 10:15:48', '2026-11-12 10:06:54'),
(313, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-12 10:15:48', '2026-11-12 10:06:56'),
(314, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-12 11:05:17', '2026-11-12 11:04:41'),
(315, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-12 11:05:28', '2026-11-12 11:04:50'),
(316, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2955.00.', '2026-11-12 11:05:28', '2026-11-12 11:04:50'),
(317, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 25.00.', '2026-11-12 11:05:17', '2026-11-12 11:04:50'),
(318, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-12 11:05:28', '2026-11-12 11:05:09'),
(319, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-12 11:05:28', '2026-11-12 11:05:17'),
(320, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-13 02:29:09', '2026-11-13 02:23:33'),
(321, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-13 02:29:18', '2026-11-13 02:23:42'),
(322, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2950.00.', '2026-11-13 02:29:18', '2026-11-13 02:23:42'),
(323, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 20.00.', '2026-11-13 02:29:09', '2026-11-13 02:23:42'),
(324, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-13 02:29:18', '2026-11-13 02:28:44'),
(325, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-13 02:29:18', '2026-11-13 02:29:09'),
(326, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-13 03:00:13', '2026-11-13 02:59:20'),
(327, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-13 03:00:20', '2026-11-13 02:59:24'),
(328, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2945.00.', '2026-11-13 03:00:20', '2026-11-13 02:59:24'),
(329, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 15.00.', '2026-11-13 03:00:13', '2026-11-13 02:59:24'),
(330, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-13 03:00:20', '2026-11-13 02:59:43'),
(331, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-13 03:00:20', '2026-11-13 03:00:13'),
(332, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-13 06:11:26', '2026-11-13 06:10:20'),
(333, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-13 06:11:35', '2026-11-13 06:10:30'),
(334, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2940.00.', '2026-11-13 06:11:35', '2026-11-13 06:10:30'),
(335, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 10.00.', '2026-11-13 06:11:26', '2026-11-13 06:10:30'),
(336, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-13 06:11:35', '2026-11-13 06:10:53'),
(337, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-13 06:11:35', '2026-11-13 06:11:26'),
(338, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-13 06:41:02', '2026-11-13 06:39:48'),
(339, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-13 06:41:05', '2026-11-13 06:39:53'),
(340, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2935.00.', '2026-11-13 06:41:05', '2026-11-13 06:39:53'),
(341, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 5.00.', '2026-11-13 06:41:02', '2026-11-13 06:39:53'),
(342, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-13 06:41:05', '2026-11-13 06:40:35'),
(343, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-13 06:41:05', '2026-11-13 06:41:02'),
(344, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-13 06:59:03', '2026-11-13 06:58:35'),
(345, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-13 06:59:06', '2026-11-13 06:58:41'),
(346, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2930.00.', '2026-11-13 06:59:06', '2026-11-13 06:58:41'),
(347, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 0.00.', '2026-11-13 06:59:03', '2026-11-13 06:58:41'),
(348, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-13 06:59:06', '2026-11-13 06:58:54'),
(349, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-13 06:59:06', '2026-11-13 06:59:03'),
(350, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-13 06:59:51', '2026-11-13 06:59:30'),
(351, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-13 07:00:01', '2026-11-13 06:59:37'),
(352, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2925.00.', '2026-11-13 07:00:01', '2026-11-13 06:59:37'),
(353, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: -5.00.', '2026-11-13 06:59:51', '2026-11-13 06:59:37'),
(354, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-13 07:00:01', '2026-11-13 06:59:44'),
(355, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-13 07:00:01', '2026-11-13 06:59:51'),
(356, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-16 10:53:01', '2026-11-16 10:48:07'),
(357, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-17 03:30:32', '2026-11-17 03:28:27'),
(358, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-17 03:30:43', '2026-11-17 03:28:37'),
(359, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2920.00.', '2026-11-17 03:30:43', '2026-11-17 03:28:37'),
(360, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: -10.00.', '2026-11-17 03:30:32', '2026-11-17 03:28:37'),
(361, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-17 03:30:43', '2026-11-17 03:30:15'),
(362, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-17 03:30:43', '2026-11-17 03:30:32'),
(363, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-17 06:22:44', '2026-11-17 06:21:41'),
(364, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-17 06:22:57', '2026-11-17 06:22:14'),
(365, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2915.00.', '2026-11-17 06:22:57', '2026-11-17 06:22:14'),
(366, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: -15.00.', '2026-11-17 06:22:44', '2026-11-17 06:22:14'),
(367, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-17 06:22:57', '2026-11-17 06:22:23'),
(368, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-17 06:22:57', '2026-11-17 06:22:44'),
(369, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-18 09:24:43', '2026-11-18 09:24:07'),
(370, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-19 02:21:36', '2026-11-19 01:50:46'),
(371, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-19 02:21:36', '2026-11-19 02:19:08'),
(372, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-19 02:21:39', '2026-11-19 02:19:32'),
(373, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2910.00.', '2026-11-19 02:21:39', '2026-11-19 02:19:32'),
(374, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: -20.00.', '2026-11-19 02:21:36', '2026-11-19 02:19:32'),
(375, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-19 02:21:39', '2026-11-19 02:21:18'),
(376, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-19 02:21:39', '2026-11-19 02:21:36'),
(377, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-19 04:49:28', '2026-11-19 04:48:30'),
(378, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-19 04:49:31', '2026-11-19 04:48:53'),
(379, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2905.00.', '2026-11-19 04:49:31', '2026-11-19 04:48:53'),
(380, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: -25.00.', '2026-11-19 04:49:28', '2026-11-19 04:48:53'),
(381, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-19 04:49:31', '2026-11-19 04:49:13'),
(382, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-19 04:49:31', '2026-11-19 04:49:28'),
(383, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-20 07:20:29', '2026-11-19 06:54:46'),
(384, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-20 07:20:29', '2026-11-20 02:58:20'),
(385, 7, 'points.topped_up', 'Points added', '10.00 points added. Reason: nindot kay performance. New balance: -15.00.', '2026-11-20 07:20:29', '2026-11-20 04:32:22'),
(386, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-20 07:20:29', '2026-11-20 07:15:05'),
(387, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-20 07:18:00', '2026-11-20 07:15:15'),
(388, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2900.00.', '2026-11-20 07:18:00', '2026-11-20 07:15:15'),
(389, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: -20.00.', '2026-11-20 07:20:29', '2026-11-20 07:15:15'),
(390, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-20 07:20:36', '2026-11-20 07:20:27'),
(391, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-20 07:20:36', '2026-11-20 07:20:29'),
(392, 7, 'points.topped_up', 'Points added', '3000.00 points added. Reason: Top-up CS20261120072923418416. New balance: 2980.00.', '2026-11-21 03:05:40', '2026-11-20 07:29:51'),
(393, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-21 03:05:40', '2026-11-21 03:04:02'),
(394, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-21 03:05:40', '2026-11-21 03:04:48'),
(395, 5, 'ride.accepted', 'Rider assigned', 'dsfs accepted your ride request.', '2026-11-21 03:05:49', '2026-11-21 03:05:01'),
(396, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2895.00.', '2026-11-21 03:05:49', '2026-11-21 03:05:01'),
(397, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2975.00.', '2026-11-21 03:05:40', '2026-11-21 03:05:01'),
(398, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-21 03:05:49', '2026-11-21 03:05:13'),
(399, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-21 03:05:49', '2026-11-21 03:05:39');
INSERT INTO `notifications` (`id`, `user_id`, `type`, `title`, `message`, `read_at`, `created_at`) VALUES
(400, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 02:00:46', '2026-11-22 07:10:18'),
(401, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 02:00:46', '2026-11-22 07:28:35'),
(402, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 02:00:46', '2026-11-24 02:00:11'),
(403, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-24 02:00:57', '2026-11-24 02:00:24'),
(404, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2890.00.', '2026-11-24 02:00:57', '2026-11-24 02:00:24'),
(405, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2970.00.', '2026-11-24 02:00:46', '2026-11-24 02:00:24'),
(406, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-24 02:00:57', '2026-11-24 02:00:37'),
(407, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-24 02:00:57', '2026-11-24 02:00:46'),
(408, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 02:20:24', '2026-11-24 02:11:59'),
(409, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 02:20:24', '2026-11-24 02:12:15'),
(410, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 02:20:24', '2026-11-24 02:20:07'),
(411, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-24 02:20:37', '2026-11-24 02:20:11'),
(412, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2885.00.', '2026-11-24 02:20:37', '2026-11-24 02:20:11'),
(413, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2965.00.', '2026-11-24 02:20:24', '2026-11-24 02:20:11'),
(414, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-24 02:20:37', '2026-11-24 02:20:21'),
(415, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-24 02:20:37', '2026-11-24 02:20:24'),
(416, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 05:29:49', '2026-11-24 05:29:16'),
(417, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-24 05:30:02', '2026-11-24 05:29:22'),
(418, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2880.00.', '2026-11-24 05:30:02', '2026-11-24 05:29:22'),
(419, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2960.00.', '2026-11-24 05:29:49', '2026-11-24 05:29:22'),
(420, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-24 05:30:02', '2026-11-24 05:29:32'),
(421, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-24 05:30:02', '2026-11-24 05:29:49'),
(422, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 05:31:40', '2026-11-24 05:30:51'),
(423, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 05:31:40', '2026-11-24 05:31:02'),
(424, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-24 05:31:52', '2026-11-24 05:31:07'),
(425, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2875.00.', '2026-11-24 05:31:52', '2026-11-24 05:31:07'),
(426, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2955.00.', '2026-11-24 05:31:40', '2026-11-24 05:31:07'),
(427, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-24 05:31:52', '2026-11-24 05:31:37'),
(428, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-24 05:31:52', '2026-11-24 05:31:39'),
(429, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 07:24:31', '2026-11-24 06:12:18'),
(430, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 07:24:31', '2026-11-24 06:12:55'),
(431, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-24 07:47:06', '2026-11-24 06:13:14'),
(432, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2870.00.', '2026-11-24 07:47:06', '2026-11-24 06:13:14'),
(433, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2950.00.', '2026-11-24 07:24:31', '2026-11-24 06:13:14'),
(434, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-24 07:47:06', '2026-11-24 07:22:32'),
(435, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-24 07:47:06', '2026-11-24 07:22:32'),
(436, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 07:46:52', '2026-11-24 07:37:20'),
(437, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-24 07:47:06', '2026-11-24 07:37:30'),
(438, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2865.00.', '2026-11-24 07:47:06', '2026-11-24 07:37:30'),
(439, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2945.00.', '2026-11-24 07:46:52', '2026-11-24 07:37:30'),
(440, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-24 07:47:06', '2026-11-24 07:37:41'),
(441, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-24 07:47:06', '2026-11-24 07:46:51'),
(442, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-24 11:13:39', '2026-11-24 11:12:51'),
(443, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-24 11:13:51', '2026-11-24 11:13:02'),
(444, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2860.00.', '2026-11-24 11:13:51', '2026-11-24 11:13:02'),
(445, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2940.00.', '2026-11-24 11:13:39', '2026-11-24 11:13:02'),
(446, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-24 11:13:51', '2026-11-24 11:13:20'),
(447, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-24 11:13:51', '2026-11-24 11:13:38'),
(448, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-26 05:04:21', '2026-11-26 05:03:53'),
(449, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-26 05:04:24', '2026-11-26 05:03:58'),
(450, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2855.00.', '2026-11-26 05:04:24', '2026-11-26 05:03:58'),
(451, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2935.00.', '2026-11-26 05:04:21', '2026-11-26 05:03:58'),
(452, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-26 05:04:24', '2026-11-26 05:04:15'),
(453, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-26 05:04:24', '2026-11-26 05:04:20'),
(454, 7, 'points.topped_up', 'Points added', '100.00 points added. Reason: Top-up CS20261126035318950187. New balance: 3035.00.', '2026-11-26 06:41:59', '2026-11-26 05:14:28'),
(455, 7, 'points.reverted', 'Points reversed', 'An administrator reverted entry #142: 100.00 points taken back. Reason: Reverted by administrator. New balance: 2935.00.', '2026-11-26 06:41:59', '2026-11-26 05:14:39'),
(456, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-26 06:41:59', '2026-11-26 06:39:22'),
(457, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-26 06:42:08', '2026-11-26 06:39:26'),
(458, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2850.00.', '2026-11-26 06:42:08', '2026-11-26 06:39:26'),
(459, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2930.00.', '2026-11-26 06:41:59', '2026-11-26 06:39:26'),
(460, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-26 06:42:08', '2026-11-26 06:41:50'),
(461, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-26 06:42:08', '2026-11-26 06:41:59'),
(462, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-26 06:52:38', '2026-11-26 06:48:56'),
(463, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-26 06:52:42', '2026-11-26 06:49:01'),
(464, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2845.00.', '2026-11-26 06:52:42', '2026-11-26 06:49:01'),
(465, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2925.00.', '2026-11-26 06:52:38', '2026-11-26 06:49:01'),
(466, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-26 06:52:42', '2026-11-26 06:52:30'),
(467, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-26 06:52:42', '2026-11-26 06:52:38'),
(468, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-26 07:01:19', '2026-11-26 07:00:55'),
(469, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-26 07:01:26', '2026-11-26 07:01:04'),
(470, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2840.00.', '2026-11-26 07:01:26', '2026-11-26 07:01:04'),
(471, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2920.00.', '2026-11-26 07:01:19', '2026-11-26 07:01:04'),
(472, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-26 07:01:26', '2026-11-26 07:01:14'),
(473, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-26 07:01:26', '2026-11-26 07:01:19'),
(474, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-26 07:05:09', '2026-11-26 07:04:21'),
(475, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-26 07:05:22', '2026-11-26 07:04:49'),
(476, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2835.00.', '2026-11-26 07:05:22', '2026-11-26 07:04:49'),
(477, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2915.00.', '2026-11-26 07:05:09', '2026-11-26 07:04:49'),
(478, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-26 07:05:22', '2026-11-26 07:04:54'),
(479, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-26 07:05:22', '2026-11-26 07:05:09'),
(480, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-26 07:24:06', '2026-11-26 07:14:51'),
(481, 5, 'ride.rejected', 'Rider declined', 'Boyet declined your ride request. Choose another Rider.', '2026-11-26 07:24:08', '2026-11-26 07:15:18'),
(482, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-26 07:24:06', '2026-11-26 07:23:43'),
(483, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-26 07:24:08', '2026-11-26 07:23:49'),
(484, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2830.00.', '2026-11-26 07:24:08', '2026-11-26 07:23:49'),
(485, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2910.00.', '2026-11-26 07:24:06', '2026-11-26 07:23:49'),
(486, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-26 07:24:08', '2026-11-26 07:24:00'),
(487, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-26 07:24:08', '2026-11-26 07:24:06'),
(488, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from J. Llorente Street, Cebu City, Central Visayas.', '2026-11-26 07:30:44', '2026-11-26 07:29:06'),
(489, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-11-26 07:30:47', '2026-11-26 07:29:23'),
(490, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2825.00.', '2026-11-26 07:30:47', '2026-11-26 07:29:23'),
(491, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged for the Motorcycle ride. Balance: 2905.00.', '2026-11-26 07:30:44', '2026-11-26 07:29:23'),
(492, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-11-26 07:30:47', '2026-11-26 07:29:32'),
(493, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-11-26 07:30:47', '2026-11-26 07:30:43'),
(494, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-01 09:30:12', '2026-12-01 09:13:49'),
(495, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-01 09:16:09', '2026-12-01 09:14:03'),
(496, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2820.00.', '2026-12-01 09:16:09', '2026-12-01 09:14:03'),
(497, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2900.00.', '2026-12-01 09:30:12', '2026-12-01 09:14:03'),
(498, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-01 09:30:15', '2026-12-01 09:28:40'),
(499, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-01 09:30:15', '2026-12-01 09:30:12'),
(500, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-01 09:38:19', '2026-12-01 09:33:02'),
(501, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-01 09:38:23', '2026-12-01 09:33:06'),
(502, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2815.00.', '2026-12-01 09:38:23', '2026-12-01 09:33:06'),
(503, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2895.00.', '2026-12-01 09:38:19', '2026-12-01 09:33:06'),
(504, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-01 09:38:23', '2026-12-01 09:38:09'),
(505, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-01 09:38:23', '2026-12-01 09:38:18'),
(506, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-01 10:25:36', '2026-12-01 10:25:03'),
(507, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-01 10:25:39', '2026-12-01 10:25:09'),
(508, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2810.00.', '2026-12-01 10:25:39', '2026-12-01 10:25:09'),
(509, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2890.00.', '2026-12-01 10:25:36', '2026-12-01 10:25:09'),
(510, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-01 10:25:39', '2026-12-01 10:25:33'),
(511, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-01 10:25:39', '2026-12-01 10:25:36'),
(512, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 03:05:06', '2026-12-02 02:48:39'),
(513, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 03:05:10', '2026-12-02 02:48:44'),
(514, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2805.00.', '2026-12-02 03:05:10', '2026-12-02 02:48:44'),
(515, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2885.00.', '2026-12-02 03:05:06', '2026-12-02 02:48:44'),
(516, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 03:05:10', '2026-12-02 03:05:03'),
(517, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 03:05:10', '2026-12-02 03:05:05'),
(518, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 04:44:48', '2026-12-02 04:40:57'),
(519, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 04:44:48', '2026-12-02 04:41:00'),
(520, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2800.00.', '2026-12-02 04:44:48', '2026-12-02 04:41:00'),
(521, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2880.00.', '2026-12-02 04:44:48', '2026-12-02 04:41:00'),
(522, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 04:44:48', '2026-12-02 04:44:40'),
(523, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 04:44:48', '2026-12-02 04:44:48'),
(524, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 05:55:04', '2026-12-02 05:54:30'),
(525, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 05:55:07', '2026-12-02 05:54:33'),
(526, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2795.00.', '2026-12-02 05:55:07', '2026-12-02 05:54:33'),
(527, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2875.00.', '2026-12-02 05:55:04', '2026-12-02 05:54:33'),
(528, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 05:55:07', '2026-12-02 05:55:02'),
(529, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 05:55:07', '2026-12-02 05:55:03'),
(530, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 06:55:00', '2026-12-02 06:51:04'),
(531, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 06:55:02', '2026-12-02 06:51:07'),
(532, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2790.00.', '2026-12-02 06:55:02', '2026-12-02 06:51:07'),
(533, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2870.00.', '2026-12-02 06:55:00', '2026-12-02 06:51:07'),
(534, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 06:55:02', '2026-12-02 06:54:57'),
(535, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 06:55:02', '2026-12-02 06:55:00'),
(536, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 07:46:31', '2026-12-02 07:45:54'),
(537, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 07:46:35', '2026-12-02 07:46:00'),
(538, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2785.00.', '2026-12-02 07:46:35', '2026-12-02 07:46:00'),
(539, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2865.00.', '2026-12-02 07:46:31', '2026-12-02 07:46:00'),
(540, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 07:46:35', '2026-12-02 07:46:29'),
(541, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 07:46:35', '2026-12-02 07:46:31'),
(542, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 08:03:19', '2026-12-02 08:01:27'),
(543, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 08:03:23', '2026-12-02 08:01:33'),
(544, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2780.00.', '2026-12-02 08:03:23', '2026-12-02 08:01:33'),
(545, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2860.00.', '2026-12-02 08:03:19', '2026-12-02 08:01:33'),
(546, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 08:03:23', '2026-12-02 08:02:58'),
(547, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 08:03:23', '2026-12-02 08:03:19'),
(548, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 08:39:43', '2026-12-02 08:38:08'),
(549, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 08:39:44', '2026-12-02 08:38:13'),
(550, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2775.00.', '2026-12-02 08:39:44', '2026-12-02 08:38:13'),
(551, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2855.00.', '2026-12-02 08:39:43', '2026-12-02 08:38:13'),
(552, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 08:39:44', '2026-12-02 08:38:46'),
(553, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 08:39:44', '2026-12-02 08:39:43'),
(554, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 09:03:39', '2026-12-02 08:59:25'),
(555, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 09:03:42', '2026-12-02 08:59:30'),
(556, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2770.00.', '2026-12-02 09:03:42', '2026-12-02 08:59:30'),
(557, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2850.00.', '2026-12-02 09:03:39', '2026-12-02 08:59:30'),
(558, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 09:03:42', '2026-12-02 08:59:53'),
(559, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 09:03:42', '2026-12-02 09:03:39'),
(560, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 09:32:52', '2026-12-02 09:27:07'),
(561, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 09:32:53', '2026-12-02 09:27:11'),
(562, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2765.00.', '2026-12-02 09:32:53', '2026-12-02 09:27:11'),
(563, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2845.00.', '2026-12-02 09:32:52', '2026-12-02 09:27:11'),
(564, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 09:32:53', '2026-12-02 09:27:29'),
(565, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 09:32:53', '2026-12-02 09:32:51'),
(566, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 09:48:41', '2026-12-02 09:46:03'),
(567, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 09:48:44', '2026-12-02 09:46:09'),
(568, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2760.00.', '2026-12-02 09:48:44', '2026-12-02 09:46:09'),
(569, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2840.00.', '2026-12-02 09:48:41', '2026-12-02 09:46:09'),
(570, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-02 09:48:44', '2026-12-02 09:46:19'),
(571, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 09:48:44', '2026-12-02 09:46:23'),
(572, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 09:48:44', '2026-12-02 09:48:40'),
(573, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 09:58:49', '2026-12-02 09:58:02'),
(574, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 09:58:53', '2026-12-02 09:58:06'),
(575, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2755.00.', '2026-12-02 09:58:53', '2026-12-02 09:58:06'),
(576, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2835.00.', '2026-12-02 09:58:49', '2026-12-02 09:58:06'),
(577, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 09:58:53', '2026-12-02 09:58:13'),
(578, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 09:58:53', '2026-12-02 09:58:49'),
(579, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 10:02:31', '2026-12-02 10:02:16'),
(580, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 10:02:32', '2026-12-02 10:02:20'),
(581, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2750.00.', '2026-12-02 10:02:32', '2026-12-02 10:02:20'),
(582, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2830.00.', '2026-12-02 10:02:31', '2026-12-02 10:02:20'),
(583, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 10:02:32', '2026-12-02 10:02:23'),
(584, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 10:02:32', '2026-12-02 10:02:31'),
(585, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-02 10:55:08', '2026-12-02 10:54:59'),
(586, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-02 10:55:10', '2026-12-02 10:55:03'),
(587, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2745.00.', '2026-12-02 10:55:10', '2026-12-02 10:55:03'),
(588, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2825.00.', '2026-12-02 10:55:08', '2026-12-02 10:55:03'),
(589, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-02 10:55:10', '2026-12-02 10:55:06'),
(590, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-02 10:55:10', '2026-12-02 10:55:08'),
(591, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-03 03:28:20', '2026-12-03 03:16:18'),
(592, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-03 03:28:24', '2026-12-03 03:16:22'),
(593, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2740.00.', '2026-12-03 03:28:24', '2026-12-03 03:16:22'),
(594, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2820.00.', '2026-12-03 03:28:20', '2026-12-03 03:16:22'),
(595, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-03 03:28:24', '2026-12-03 03:27:59'),
(596, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-03 03:28:24', '2026-12-03 03:28:20'),
(597, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-03 03:38:06', '2026-12-03 03:35:07'),
(598, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-03 03:38:08', '2026-12-03 03:35:11'),
(599, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2735.00.', '2026-12-03 03:38:08', '2026-12-03 03:35:11'),
(600, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2815.00.', '2026-12-03 03:38:06', '2026-12-03 03:35:11'),
(601, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-03 03:38:08', '2026-12-03 03:35:21'),
(602, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-03 03:38:08', '2026-12-03 03:38:06'),
(603, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-03 04:39:05', '2026-12-03 04:34:54'),
(604, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-03 04:39:06', '2026-12-03 04:34:58'),
(605, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2730.00.', '2026-12-03 04:39:06', '2026-12-03 04:34:58'),
(606, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2810.00.', '2026-12-03 04:39:05', '2026-12-03 04:34:58'),
(607, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-03 04:39:06', '2026-12-03 04:35:07'),
(608, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-03 04:39:06', '2026-12-03 04:39:05'),
(609, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-03 04:59:42', '2026-12-03 04:58:50'),
(610, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-03 04:59:45', '2026-12-03 04:58:55'),
(611, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2725.00.', '2026-12-03 04:59:45', '2026-12-03 04:58:55'),
(612, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2805.00.', '2026-12-03 04:59:42', '2026-12-03 04:58:55'),
(613, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-03 04:59:45', '2026-12-03 04:59:10'),
(614, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-03 04:59:45', '2026-12-03 04:59:42'),
(615, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-03 05:07:23', '2026-12-03 05:05:49'),
(616, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-03 05:07:25', '2026-12-03 05:05:52'),
(617, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2720.00.', '2026-12-03 05:07:25', '2026-12-03 05:05:52'),
(618, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2800.00.', '2026-12-03 05:07:23', '2026-12-03 05:05:52'),
(619, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-03 05:07:25', '2026-12-03 05:05:58'),
(620, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-03 05:07:25', '2026-12-03 05:07:22'),
(621, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-03 05:17:25', '2026-12-03 05:13:46'),
(622, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-03 05:17:28', '2026-12-03 05:13:50'),
(623, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2715.00.', '2026-12-03 05:17:28', '2026-12-03 05:13:50'),
(624, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2795.00.', '2026-12-03 05:17:25', '2026-12-03 05:13:50'),
(625, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-03 05:17:28', '2026-12-03 05:13:58'),
(626, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-03 05:17:28', '2026-12-03 05:17:25'),
(627, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-03 05:30:14', '2026-12-03 05:29:17'),
(628, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-03 05:30:18', '2026-12-03 05:29:20'),
(629, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2710.00.', '2026-12-03 05:30:18', '2026-12-03 05:29:20'),
(630, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2790.00.', '2026-12-03 05:30:14', '2026-12-03 05:29:20'),
(631, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-03 05:30:18', '2026-12-03 05:29:34'),
(632, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-03 05:30:18', '2026-12-03 05:30:14'),
(633, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-03 05:49:48', '2026-12-03 05:49:22'),
(634, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-03 05:49:49', '2026-12-03 05:49:25'),
(635, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2705.00.', '2026-12-03 05:49:49', '2026-12-03 05:49:25'),
(636, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2785.00.', '2026-12-03 05:49:48', '2026-12-03 05:49:25'),
(637, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-03 05:49:49', '2026-12-03 05:49:32'),
(638, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-03 05:49:49', '2026-12-03 05:49:47'),
(639, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-03 07:47:22', '2026-12-03 07:45:34'),
(640, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-03 07:47:25', '2026-12-03 07:45:42'),
(641, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2700.00.', '2026-12-03 07:47:25', '2026-12-03 07:45:42'),
(642, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2780.00.', '2026-12-03 07:47:22', '2026-12-03 07:45:42'),
(643, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-03 07:47:25', '2026-12-03 07:45:56'),
(644, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-03 07:47:25', '2026-12-03 07:47:22'),
(645, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-03 09:23:59', '2026-12-03 09:23:27'),
(646, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-03 09:24:03', '2026-12-03 09:23:32'),
(647, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2695.00.', '2026-12-03 09:24:03', '2026-12-03 09:23:32'),
(648, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2775.00.', '2026-12-03 09:23:59', '2026-12-03 09:23:32'),
(649, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-03 09:24:03', '2026-12-03 09:23:37'),
(650, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-03 09:24:03', '2026-12-03 09:23:59'),
(651, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-04 07:58:17', '2026-12-04 07:57:21'),
(652, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-04 07:58:21', '2026-12-04 07:57:27'),
(653, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2690.00.', '2026-12-04 07:58:21', '2026-12-04 07:57:27'),
(654, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2770.00.', '2026-12-04 07:58:17', '2026-12-04 07:57:27'),
(655, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-04 07:58:21', '2026-12-04 07:58:10'),
(656, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-04 07:58:21', '2026-12-04 07:58:17'),
(657, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-04 10:01:15', '2026-12-04 08:22:43'),
(658, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-04 09:35:29', '2026-12-04 08:22:48'),
(659, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2685.00.', '2026-12-04 09:35:29', '2026-12-04 08:22:48'),
(660, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2765.00.', '2026-12-04 10:01:15', '2026-12-04 08:22:48'),
(661, 5, 'ride.cancelled', 'Ride cancelled', 'Rider Boyet cancelled your ride.', '2026-12-04 09:35:29', '2026-12-04 08:23:56'),
(662, 7, 'ride.cancelled', 'Ride cancelled', 'You cancelled your ride with Khamyr.', '2026-12-04 10:01:15', '2026-12-04 08:23:56'),
(663, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-04 10:01:15', '2026-12-04 08:27:25'),
(664, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-04 09:35:29', '2026-12-04 08:27:29'),
(665, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2680.00.', '2026-12-04 09:35:29', '2026-12-04 08:27:29'),
(666, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2760.00.', '2026-12-04 10:01:15', '2026-12-04 08:27:29'),
(667, 5, 'ride.cancelled', 'Ride cancelled', 'Rider Boyet cancelled your ride.', '2026-12-04 09:35:29', '2026-12-04 08:27:34'),
(668, 7, 'ride.cancelled', 'Ride cancelled', 'You cancelled your ride with Khamyr.', '2026-12-04 10:01:15', '2026-12-04 08:27:34'),
(669, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-04 10:01:15', '2026-12-04 09:49:43'),
(670, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-04 10:01:15', '2026-12-04 09:49:47'),
(671, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2675.00.', '2026-12-04 10:01:15', '2026-12-04 09:49:47'),
(672, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2755.00.', '2026-12-04 10:01:15', '2026-12-04 09:49:47'),
(673, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-04 10:01:15', '2026-12-04 10:01:00'),
(674, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-04 10:01:15', '2026-12-04 10:01:14'),
(675, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-05 03:35:44', '2026-12-05 03:35:36'),
(676, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-05 03:35:47', '2026-12-05 03:35:38'),
(677, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2670.00.', '2026-12-05 03:35:47', '2026-12-05 03:35:38'),
(678, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2750.00.', '2026-12-05 03:35:44', '2026-12-05 03:35:38'),
(679, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-05 03:35:47', '2026-12-05 03:35:41'),
(680, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-05 03:35:47', '2026-12-05 03:35:43'),
(681, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-05 03:45:26', '2026-12-05 03:45:19'),
(682, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-05 03:45:30', '2026-12-05 03:45:22'),
(683, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2665.00.', '2026-12-05 03:45:30', '2026-12-05 03:45:22'),
(684, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2745.00.', '2026-12-05 03:45:26', '2026-12-05 03:45:22'),
(685, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-05 03:45:30', '2026-12-05 03:45:24'),
(686, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-05 03:45:30', '2026-12-05 03:45:26'),
(687, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-05 04:24:38', '2026-12-05 04:24:24'),
(688, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-05 04:24:40', '2026-12-05 04:24:30'),
(689, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2660.00.', '2026-12-05 04:24:40', '2026-12-05 04:24:30'),
(690, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2740.00.', '2026-12-05 04:24:38', '2026-12-05 04:24:30'),
(691, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-05 04:24:40', '2026-12-05 04:24:33'),
(692, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-05 04:24:40', '2026-12-05 04:24:38'),
(693, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-05 04:46:29', '2026-12-05 04:46:18'),
(694, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-05 04:46:30', '2026-12-05 04:46:21'),
(695, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2655.00.', '2026-12-05 04:46:30', '2026-12-05 04:46:21'),
(696, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2735.00.', '2026-12-05 04:46:29', '2026-12-05 04:46:21'),
(697, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-05 04:46:30', '2026-12-05 04:46:27'),
(698, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-05 04:46:30', '2026-12-05 04:46:29'),
(699, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-05 04:50:45', '2026-12-05 04:50:37'),
(700, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-05 04:50:48', '2026-12-05 04:50:39'),
(701, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2650.00.', '2026-12-05 04:50:48', '2026-12-05 04:50:39'),
(702, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2730.00.', '2026-12-05 04:50:45', '2026-12-05 04:50:39'),
(703, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-05 04:50:48', '2026-12-05 04:50:43'),
(704, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-05 04:50:48', '2026-12-05 04:50:45'),
(705, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-05 05:04:31', '2026-12-05 05:04:20'),
(706, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-05 05:04:32', '2026-12-05 05:04:24'),
(707, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2645.00.', '2026-12-05 05:04:32', '2026-12-05 05:04:24'),
(708, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2725.00.', '2026-12-05 05:04:31', '2026-12-05 05:04:24'),
(709, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-05 05:04:32', '2026-12-05 05:04:27'),
(710, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-05 05:04:32', '2026-12-05 05:04:31'),
(711, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-05 05:06:24', '2026-12-05 05:05:30'),
(712, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-05 05:15:05', '2026-12-05 05:05:36'),
(713, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2640.00.', '2026-12-05 05:15:05', '2026-12-05 05:05:36'),
(714, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2720.00.', '2026-12-05 05:06:24', '2026-12-05 05:05:36'),
(715, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-05 05:15:05', '2026-12-05 05:14:49'),
(716, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-05 05:15:05', '2026-12-05 05:14:58'),
(717, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-05 07:35:28', '2026-12-05 07:19:49'),
(718, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-05 07:35:31', '2026-12-05 07:19:58'),
(719, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2635.00.', '2026-12-05 07:35:31', '2026-12-05 07:19:58'),
(720, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2715.00.', '2026-12-05 07:35:28', '2026-12-05 07:19:58'),
(721, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-05 07:35:31', '2026-12-05 07:35:19'),
(722, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-05 07:35:31', '2026-12-05 07:35:21'),
(723, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-05 07:35:31', '2026-12-05 07:35:28'),
(724, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-05 09:38:52', '2026-12-05 09:38:02'),
(725, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-05 09:38:54', '2026-12-05 09:38:08');
INSERT INTO `notifications` (`id`, `user_id`, `type`, `title`, `message`, `read_at`, `created_at`) VALUES
(726, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2630.00.', '2026-12-05 09:38:54', '2026-12-05 09:38:08'),
(727, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2710.00.', '2026-12-05 09:38:52', '2026-12-05 09:38:08'),
(728, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-05 09:38:54', '2026-12-05 09:38:17'),
(729, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-05 09:38:54', '2026-12-05 09:38:28'),
(730, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-05 09:38:54', '2026-12-05 09:38:52'),
(731, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-05 09:45:45', '2026-12-05 09:39:51'),
(732, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-05 09:45:47', '2026-12-05 09:40:14'),
(733, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2625.00.', '2026-12-05 09:45:47', '2026-12-05 09:40:14'),
(734, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2705.00.', '2026-12-05 09:45:45', '2026-12-05 09:40:14'),
(735, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-05 09:45:47', '2026-12-05 09:45:11'),
(736, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-05 09:45:47', '2026-12-05 09:45:16'),
(737, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-05 09:45:47', '2026-12-05 09:45:45'),
(738, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-06 03:27:33', '2026-12-06 03:26:11'),
(739, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-06 03:27:37', '2026-12-06 03:26:18'),
(740, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2620.00.', '2026-12-06 03:27:37', '2026-12-06 03:26:18'),
(741, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2700.00.', '2026-12-06 03:27:33', '2026-12-06 03:26:18'),
(742, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-06 03:27:37', '2026-12-06 03:26:21'),
(743, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-06 03:27:37', '2026-12-06 03:26:24'),
(744, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-06 03:27:37', '2026-12-06 03:27:33'),
(745, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-06 03:36:14', '2026-12-06 03:32:51'),
(746, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-06 03:36:17', '2026-12-06 03:32:58'),
(747, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2615.00.', '2026-12-06 03:36:17', '2026-12-06 03:32:58'),
(748, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2695.00.', '2026-12-06 03:36:14', '2026-12-06 03:32:58'),
(749, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-06 03:36:17', '2026-12-06 03:34:47'),
(750, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-06 03:36:17', '2026-12-06 03:35:03'),
(751, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-06 03:36:17', '2026-12-06 03:36:14'),
(752, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-06 03:48:46', '2026-12-06 03:46:13'),
(753, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-06 03:48:49', '2026-12-06 03:46:16'),
(754, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2610.00.', '2026-12-06 03:48:49', '2026-12-06 03:46:16'),
(755, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2690.00.', '2026-12-06 03:48:46', '2026-12-06 03:46:16'),
(756, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-06 03:48:49', '2026-12-06 03:46:19'),
(757, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-06 03:48:49', '2026-12-06 03:46:28'),
(758, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-06 03:48:49', '2026-12-06 03:48:46'),
(759, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-06 06:25:22', '2026-12-06 06:12:24'),
(760, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-06 06:25:26', '2026-12-06 06:12:32'),
(761, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2605.00.', '2026-12-06 06:25:26', '2026-12-06 06:12:32'),
(762, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2685.00.', '2026-12-06 06:25:22', '2026-12-06 06:12:32'),
(763, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-06 06:25:26', '2026-12-06 06:13:35'),
(764, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-06 06:25:26', '2026-12-06 06:13:40'),
(765, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-06 06:25:26', '2026-12-06 06:25:22'),
(766, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-06 07:01:53', '2026-12-06 07:01:32'),
(767, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-06 07:01:57', '2026-12-06 07:01:35'),
(768, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2600.00.', '2026-12-06 07:01:57', '2026-12-06 07:01:35'),
(769, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2680.00.', '2026-12-06 07:01:53', '2026-12-06 07:01:35'),
(770, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-06 07:01:57', '2026-12-06 07:01:40'),
(771, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-06 07:01:57', '2026-12-06 07:01:52'),
(772, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-07 02:09:52', '2026-12-07 02:09:25'),
(773, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-07 02:09:56', '2026-12-07 02:09:31'),
(774, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2595.00.', '2026-12-07 02:09:56', '2026-12-07 02:09:31'),
(775, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2675.00.', '2026-12-07 02:09:52', '2026-12-07 02:09:31'),
(776, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-07 02:09:56', '2026-12-07 02:09:37'),
(777, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-07 02:09:56', '2026-12-07 02:09:52'),
(778, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-07 04:10:12', '2026-12-07 04:05:53'),
(779, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-07 04:10:19', '2026-12-07 04:05:59'),
(780, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2590.00.', '2026-12-07 04:10:19', '2026-12-07 04:05:59'),
(781, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2670.00.', '2026-12-07 04:10:12', '2026-12-07 04:05:59'),
(782, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-07 04:10:19', '2026-12-07 04:10:08'),
(783, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-07 04:10:19', '2026-12-07 04:10:10'),
(784, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-07 04:10:19', '2026-12-07 04:10:12'),
(785, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-07 06:42:41', '2026-12-07 06:37:36'),
(786, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-07 06:42:43', '2026-12-07 06:37:40'),
(787, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2585.00.', '2026-12-07 06:42:43', '2026-12-07 06:37:40'),
(788, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2665.00.', '2026-12-07 06:42:41', '2026-12-07 06:37:40'),
(789, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-07 06:42:43', '2026-12-07 06:42:22'),
(790, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-07 06:42:43', '2026-12-07 06:42:40'),
(791, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-07 09:54:13', '2026-12-07 09:49:37'),
(792, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-07 09:54:14', '2026-12-07 09:49:41'),
(793, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2580.00.', '2026-12-07 09:54:14', '2026-12-07 09:49:41'),
(794, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2660.00.', '2026-12-07 09:54:13', '2026-12-07 09:49:41'),
(795, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-07 09:54:14', '2026-12-07 09:53:52'),
(796, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-07 09:54:14', '2026-12-07 09:53:56'),
(797, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-07 09:54:14', '2026-12-07 09:54:13'),
(798, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-07 10:00:45', '2026-12-07 09:59:35'),
(799, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-07 10:00:47', '2026-12-07 09:59:40'),
(800, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2575.00.', '2026-12-07 10:00:47', '2026-12-07 09:59:40'),
(801, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2655.00.', '2026-12-07 10:00:45', '2026-12-07 09:59:40'),
(802, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-07 10:00:47', '2026-12-07 10:00:26'),
(803, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-07 10:00:47', '2026-12-07 10:00:45'),
(804, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-07 10:04:19', '2026-12-07 10:01:02'),
(805, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-07 10:04:22', '2026-12-07 10:01:05'),
(806, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2570.00.', '2026-12-07 10:04:22', '2026-12-07 10:01:05'),
(807, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2650.00.', '2026-12-07 10:04:19', '2026-12-07 10:01:05'),
(808, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-07 10:04:22', '2026-12-07 10:01:09'),
(809, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-07 10:04:22', '2026-12-07 10:01:10'),
(810, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-07 10:04:22', '2026-12-07 10:04:19'),
(811, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-07 10:13:02', '2026-12-07 10:12:14'),
(812, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-07 10:13:04', '2026-12-07 10:12:17'),
(813, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2565.00.', '2026-12-07 10:13:04', '2026-12-07 10:12:17'),
(814, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2645.00.', '2026-12-07 10:13:02', '2026-12-07 10:12:17'),
(815, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-07 10:13:04', '2026-12-07 10:12:46'),
(816, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-07 10:13:04', '2026-12-07 10:12:48'),
(817, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-07 10:13:04', '2026-12-07 10:13:02'),
(818, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-07 10:31:29', '2026-12-07 10:25:35'),
(819, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-07 10:31:31', '2026-12-07 10:25:42'),
(820, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2560.00.', '2026-12-07 10:31:31', '2026-12-07 10:25:42'),
(821, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2640.00.', '2026-12-07 10:31:29', '2026-12-07 10:25:42'),
(822, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-07 10:31:31', '2026-12-07 10:25:49'),
(823, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-07 10:31:31', '2026-12-07 10:25:50'),
(824, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-07 10:31:31', '2026-12-07 10:31:29'),
(825, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-07 10:35:47', '2026-12-07 10:35:17'),
(826, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-07 10:35:48', '2026-12-07 10:35:20'),
(827, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2555.00.', '2026-12-07 10:35:48', '2026-12-07 10:35:20'),
(828, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2635.00.', '2026-12-07 10:35:47', '2026-12-07 10:35:20'),
(829, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-07 10:35:48', '2026-12-07 10:35:23'),
(830, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-07 10:35:48', '2026-12-07 10:35:44'),
(831, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-07 10:35:48', '2026-12-07 10:35:46'),
(832, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-07 10:41:14', '2026-12-07 10:38:37'),
(833, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-07 10:41:18', '2026-12-07 10:38:40'),
(834, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2550.00.', '2026-12-07 10:41:18', '2026-12-07 10:38:40'),
(835, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2630.00.', '2026-12-07 10:41:14', '2026-12-07 10:38:40'),
(836, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-07 10:41:18', '2026-12-07 10:41:11'),
(837, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-07 10:41:18', '2026-12-07 10:41:14'),
(838, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-07 10:45:01', '2026-12-07 10:44:29'),
(839, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-07 10:45:04', '2026-12-07 10:44:36'),
(840, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2545.00.', '2026-12-07 10:45:04', '2026-12-07 10:44:36'),
(841, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2625.00.', '2026-12-07 10:45:01', '2026-12-07 10:44:36'),
(842, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-07 10:45:04', '2026-12-07 10:44:41'),
(843, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-07 10:45:04', '2026-12-07 10:44:42'),
(844, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-07 10:45:04', '2026-12-07 10:45:01'),
(845, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 02:57:37', '2026-12-08 02:51:51'),
(846, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-08 02:57:38', '2026-12-08 02:51:56'),
(847, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2540.00.', '2026-12-08 02:57:38', '2026-12-08 02:51:56'),
(848, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2620.00.', '2026-12-08 02:57:37', '2026-12-08 02:51:56'),
(849, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-08 02:57:38', '2026-12-08 02:52:00'),
(850, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-08 02:57:38', '2026-12-08 02:57:37'),
(851, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 02:58:25', '2026-12-08 02:57:59'),
(852, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-08 02:58:25', '2026-12-08 02:58:02'),
(853, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2535.00.', '2026-12-08 02:58:25', '2026-12-08 02:58:02'),
(854, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2615.00.', '2026-12-08 02:58:25', '2026-12-08 02:58:02'),
(855, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-08 02:58:25', '2026-12-08 02:58:07'),
(856, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-08 02:58:25', '2026-12-08 02:58:25'),
(857, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 03:10:55', '2026-12-08 02:58:44'),
(858, 5, 'ride.rejected', 'Rider declined', 'Boyet declined your ride request. Choose another Rider.', '2026-12-08 03:10:57', '2026-12-08 02:59:09'),
(859, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 03:10:55', '2026-12-08 03:10:16'),
(860, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-08 03:10:57', '2026-12-08 03:10:43'),
(861, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2530.00.', '2026-12-08 03:10:57', '2026-12-08 03:10:43'),
(862, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2610.00.', '2026-12-08 03:10:55', '2026-12-08 03:10:43'),
(863, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-08 03:10:57', '2026-12-08 03:10:47'),
(864, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-08 03:10:57', '2026-12-08 03:10:55'),
(865, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 03:20:16', '2026-12-08 03:17:26'),
(866, 5, 'ride.rejected', 'Rider declined', 'Boyet declined your ride request. Choose another Rider.', '2026-12-08 03:20:18', '2026-12-08 03:17:30'),
(867, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 03:20:16', '2026-12-08 03:19:16'),
(868, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-08 03:20:18', '2026-12-08 03:19:35'),
(869, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2525.00.', '2026-12-08 03:20:18', '2026-12-08 03:19:35'),
(870, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2605.00.', '2026-12-08 03:20:16', '2026-12-08 03:19:35'),
(871, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-08 03:20:18', '2026-12-08 03:19:41'),
(872, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-08 03:20:18', '2026-12-08 03:19:45'),
(873, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-08 03:20:18', '2026-12-08 03:20:16'),
(874, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 04:57:51', '2026-12-08 04:57:30'),
(875, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-08 04:57:51', '2026-12-08 04:57:40'),
(876, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2520.00.', '2026-12-08 04:57:51', '2026-12-08 04:57:40'),
(877, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2600.00.', '2026-12-08 04:57:51', '2026-12-08 04:57:40'),
(878, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-08 04:57:51', '2026-12-08 04:57:46'),
(879, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-08 04:57:51', '2026-12-08 04:57:51'),
(880, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 06:41:15', '2026-12-08 06:40:31'),
(881, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-08 06:41:18', '2026-12-08 06:40:57'),
(882, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2515.00.', '2026-12-08 06:41:18', '2026-12-08 06:40:57'),
(883, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2595.00.', '2026-12-08 06:41:15', '2026-12-08 06:40:57'),
(884, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-08 06:41:18', '2026-12-08 06:41:05'),
(885, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-08 06:41:18', '2026-12-08 06:41:07'),
(886, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-08 06:41:18', '2026-12-08 06:41:15'),
(887, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Fuente, Cebu City, Central Visayas.', '2026-12-08 08:57:57', '2026-12-08 07:06:35'),
(888, 5, 'ride.rejected', 'Rider declined', 'Boyet declined your ride request. Choose another Rider.', '2026-12-08 08:57:59', '2026-12-08 07:06:58'),
(889, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 08:57:57', '2026-12-08 07:21:36'),
(890, 5, 'ride.rejected', 'Rider declined', 'Boyet declined your ride request. Choose another Rider.', '2026-12-08 08:57:59', '2026-12-08 07:21:55'),
(891, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 08:57:57', '2026-12-08 07:32:20'),
(892, 5, 'ride.rejected', 'Rider declined', 'Boyet declined your ride request. Choose another Rider.', '2026-12-08 08:57:59', '2026-12-08 07:32:49'),
(893, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 08:57:57', '2026-12-08 07:52:52'),
(894, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 08:57:57', '2026-12-08 07:53:52'),
(895, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 08:57:57', '2026-12-08 08:09:32'),
(896, 5, 'ride.rejected', 'Rider declined', 'Boyet declined your ride request. Choose another Rider.', '2026-12-08 08:57:59', '2026-12-08 08:09:59'),
(897, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 08:57:57', '2026-12-08 08:44:44'),
(898, 5, 'ride.rejected', 'Rider declined', 'Boyet declined your ride request. Choose another Rider.', '2026-12-08 08:57:59', '2026-12-08 08:45:08'),
(899, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-08 08:57:57', '2026-12-08 08:54:58'),
(900, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-08 08:57:59', '2026-12-08 08:55:04'),
(901, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2510.00.', '2026-12-08 08:57:59', '2026-12-08 08:55:04'),
(902, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2590.00.', '2026-12-08 08:57:57', '2026-12-08 08:55:04'),
(903, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-08 08:57:59', '2026-12-08 08:55:49'),
(904, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-08 08:57:59', '2026-12-08 08:55:51'),
(905, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-08 08:57:59', '2026-12-08 08:57:57'),
(906, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 03:57:57', '2026-12-09 03:52:37'),
(907, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 03:57:58', '2026-12-09 03:52:44'),
(908, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2505.00.', '2026-12-09 03:57:58', '2026-12-09 03:52:44'),
(909, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2585.00.', '2026-12-09 03:57:57', '2026-12-09 03:52:44'),
(910, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-09 03:57:58', '2026-12-09 03:55:40'),
(911, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 03:57:58', '2026-12-09 03:55:42'),
(912, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 03:57:58', '2026-12-09 03:57:57'),
(913, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 04:09:52', '2026-12-09 04:04:29'),
(914, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 04:09:52', '2026-12-09 04:04:34'),
(915, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2500.00.', '2026-12-09 04:09:52', '2026-12-09 04:04:34'),
(916, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2580.00.', '2026-12-09 04:09:52', '2026-12-09 04:04:34'),
(917, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 04:09:52', '2026-12-09 04:09:45'),
(918, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 04:09:52', '2026-12-09 04:09:51'),
(919, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 04:21:08', '2026-12-09 04:14:24'),
(920, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 04:21:10', '2026-12-09 04:14:29'),
(921, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2495.00.', '2026-12-09 04:21:10', '2026-12-09 04:14:29'),
(922, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2575.00.', '2026-12-09 04:21:08', '2026-12-09 04:14:29'),
(923, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 04:21:10', '2026-12-09 04:20:59'),
(924, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 04:21:10', '2026-12-09 04:21:07'),
(925, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 05:21:53', '2026-12-09 04:21:30'),
(926, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 05:21:54', '2026-12-09 04:21:34'),
(927, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2490.00.', '2026-12-09 05:21:54', '2026-12-09 04:21:34'),
(928, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2570.00.', '2026-12-09 05:21:53', '2026-12-09 04:21:34'),
(929, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-09 05:21:54', '2026-12-09 04:21:51'),
(930, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 05:21:54', '2026-12-09 04:21:54'),
(931, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 05:21:54', '2026-12-09 05:21:53'),
(932, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 05:24:16', '2026-12-09 05:23:27'),
(933, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 05:24:18', '2026-12-09 05:23:38'),
(934, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2485.00.', '2026-12-09 05:24:18', '2026-12-09 05:23:38'),
(935, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2565.00.', '2026-12-09 05:24:16', '2026-12-09 05:23:38'),
(936, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-09 05:24:18', '2026-12-09 05:23:48'),
(937, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 05:24:18', '2026-12-09 05:24:05'),
(938, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 05:24:18', '2026-12-09 05:24:16'),
(939, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 05:39:04', '2026-12-09 05:38:52'),
(940, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 05:39:07', '2026-12-09 05:38:56'),
(941, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2480.00.', '2026-12-09 05:39:07', '2026-12-09 05:38:56'),
(942, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2560.00.', '2026-12-09 05:39:04', '2026-12-09 05:38:56'),
(943, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-09 05:39:07', '2026-12-09 05:38:58'),
(944, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 05:39:07', '2026-12-09 05:38:59'),
(945, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 05:39:07', '2026-12-09 05:39:04'),
(946, 33, 'points.topped_up', 'Points added', '500.00 points added to your Commuter wallet. Reason: test. New balance: 500.00.', '2026-12-09 06:59:12', '2026-12-09 06:37:22'),
(947, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 07:20:18', '2026-12-09 06:45:09'),
(948, 7, 'ride.requested', 'Ride request', 'RBV requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 07:20:18', '2026-12-09 06:57:17'),
(949, 33, 'ride.rejected', 'Rider declined', 'Boyet declined your ride request. Choose another Rider.', '2026-12-09 06:59:12', '2026-12-09 06:57:41'),
(950, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 07:20:18', '2026-12-09 07:16:09'),
(951, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 07:20:21', '2026-12-09 07:16:21'),
(952, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2475.00.', '2026-12-09 07:20:21', '2026-12-09 07:16:21'),
(953, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2555.00.', '2026-12-09 07:20:18', '2026-12-09 07:16:21'),
(954, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 07:20:21', '2026-12-09 07:20:16'),
(955, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 07:20:21', '2026-12-09 07:20:18'),
(956, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 07:30:22', '2026-12-09 07:26:29'),
(957, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 07:30:22', '2026-12-09 07:26:51'),
(958, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 07:30:26', '2026-12-09 07:27:06'),
(959, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2470.00.', '2026-12-09 07:30:26', '2026-12-09 07:27:06'),
(960, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2550.00.', '2026-12-09 07:30:22', '2026-12-09 07:27:06'),
(961, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-09 07:30:26', '2026-12-09 07:30:16'),
(962, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 07:30:26', '2026-12-09 07:30:19'),
(963, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 07:30:26', '2026-12-09 07:30:22'),
(964, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 07:41:10', '2026-12-09 07:36:05'),
(965, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 07:41:16', '2026-12-09 07:36:13'),
(966, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2465.00.', '2026-12-09 07:41:16', '2026-12-09 07:36:13'),
(967, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2545.00.', '2026-12-09 07:41:10', '2026-12-09 07:36:13'),
(968, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 07:41:16', '2026-12-09 07:41:08'),
(969, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 07:41:16', '2026-12-09 07:41:10'),
(970, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 07:50:36', '2026-12-09 07:44:11'),
(971, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 07:50:36', '2026-12-09 07:44:35'),
(972, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 07:50:37', '2026-12-09 07:44:42'),
(973, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2460.00.', '2026-12-09 07:50:37', '2026-12-09 07:44:42'),
(974, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2540.00.', '2026-12-09 07:50:36', '2026-12-09 07:44:42'),
(975, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-09 07:50:37', '2026-12-09 07:50:15'),
(976, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 07:50:37', '2026-12-09 07:50:28'),
(977, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 07:50:37', '2026-12-09 07:50:35'),
(978, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 08:18:14', '2026-12-09 07:58:30'),
(979, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 08:18:14', '2026-12-09 07:59:07'),
(980, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 08:18:18', '2026-12-09 07:59:13'),
(981, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2455.00.', '2026-12-09 08:18:18', '2026-12-09 07:59:13'),
(982, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2535.00.', '2026-12-09 08:18:14', '2026-12-09 07:59:13'),
(983, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-09 08:18:18', '2026-12-09 08:18:10'),
(984, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 08:18:18', '2026-12-09 08:18:12'),
(985, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 08:18:18', '2026-12-09 08:18:14'),
(986, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 09:05:24', '2026-12-09 08:20:32'),
(987, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 09:05:29', '2026-12-09 08:20:35'),
(988, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2450.00.', '2026-12-09 09:05:29', '2026-12-09 08:20:35'),
(989, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2530.00.', '2026-12-09 09:05:24', '2026-12-09 08:20:35'),
(990, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 09:05:29', '2026-12-09 09:05:22'),
(991, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 09:05:29', '2026-12-09 09:05:24'),
(992, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 11:10:25', '2026-12-09 11:01:31'),
(993, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 11:10:27', '2026-12-09 11:01:35'),
(994, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2445.00.', '2026-12-09 11:10:27', '2026-12-09 11:01:35'),
(995, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2525.00.', '2026-12-09 11:10:25', '2026-12-09 11:01:35'),
(996, 7, 'ride.cancelled', 'Ride cancelled', 'Commuter Khamyr cancelled your ride.', '2026-12-09 11:10:25', '2026-12-09 11:03:25'),
(997, 5, 'ride.cancelled', 'Ride cancelled', 'You cancelled your ride with Boyet.', '2026-12-09 11:10:27', '2026-12-09 11:03:25'),
(998, 7, 'ride.requested', 'Scheduled ride request', 'Khamyr scheduled a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-09 11:10:25', '2026-12-09 11:03:59'),
(999, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-09 11:10:27', '2026-12-09 11:04:03'),
(1000, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2440.00.', '2026-12-09 11:10:27', '2026-12-09 11:04:03'),
(1001, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2520.00.', '2026-12-09 11:10:25', '2026-12-09 11:04:03'),
(1002, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-09 11:10:27', '2026-12-09 11:10:17'),
(1003, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-09 11:10:27', '2026-12-09 11:10:25'),
(1004, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-10 07:43:19', '2026-12-10 07:42:21'),
(1005, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-10 07:43:22', '2026-12-10 07:42:32'),
(1006, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2435.00.', '2026-12-10 07:43:22', '2026-12-10 07:42:32'),
(1007, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2515.00.', '2026-12-10 07:43:19', '2026-12-10 07:42:32'),
(1008, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-10 07:43:22', '2026-12-10 07:42:47'),
(1009, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-10 07:43:22', '2026-12-10 07:43:19'),
(1010, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-10 08:17:46', '2026-12-10 08:17:26'),
(1011, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-10 08:17:47', '2026-12-10 08:17:30'),
(1012, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2430.00.', '2026-12-10 08:17:47', '2026-12-10 08:17:30'),
(1013, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2510.00.', '2026-12-10 08:17:46', '2026-12-10 08:17:30'),
(1014, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-10 08:17:47', '2026-12-10 08:17:38'),
(1015, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-10 08:17:47', '2026-12-10 08:17:46'),
(1016, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-12 09:01:35', '2026-12-12 09:00:05'),
(1017, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-12 09:01:37', '2026-12-12 09:00:20'),
(1018, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2425.00.', '2026-12-12 09:01:37', '2026-12-12 09:00:20'),
(1019, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2505.00.', '2026-12-12 09:01:35', '2026-12-12 09:00:20'),
(1020, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-12 09:01:37', '2026-12-12 09:00:30'),
(1021, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-12 09:01:37', '2026-12-12 09:00:31'),
(1022, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-12 09:01:37', '2026-12-12 09:01:35'),
(1023, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-12 10:15:24', '2026-12-12 10:14:22'),
(1024, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-12 10:15:28', '2026-12-12 10:14:43'),
(1025, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2420.00.', '2026-12-12 10:15:28', '2026-12-12 10:14:43'),
(1026, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2500.00.', '2026-12-12 10:15:24', '2026-12-12 10:14:43'),
(1027, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-12 10:15:28', '2026-12-12 10:15:14'),
(1028, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-12 10:15:28', '2026-12-12 10:15:16'),
(1029, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-12 10:15:28', '2026-12-12 10:15:24'),
(1030, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-12 10:18:03', '2026-12-12 10:15:55'),
(1031, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-12 10:18:06', '2026-12-12 10:16:03'),
(1032, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2415.00.', '2026-12-12 10:18:06', '2026-12-12 10:16:03'),
(1033, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2495.00.', '2026-12-12 10:18:03', '2026-12-12 10:16:03'),
(1034, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-12 10:18:06', '2026-12-12 10:16:09'),
(1035, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-12 10:18:06', '2026-12-12 10:16:12'),
(1036, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-12 10:18:06', '2026-12-12 10:18:02'),
(1037, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-12 10:34:49', '2026-12-12 10:33:00'),
(1038, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-12 10:34:52', '2026-12-12 10:33:04'),
(1039, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2410.00.', '2026-12-12 10:34:52', '2026-12-12 10:33:04'),
(1040, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2490.00.', '2026-12-12 10:34:49', '2026-12-12 10:33:04'),
(1041, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-12 10:34:52', '2026-12-12 10:33:07'),
(1042, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-12 10:34:52', '2026-12-12 10:33:09'),
(1043, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-12 10:34:52', '2026-12-12 10:34:49'),
(1044, 7, 'ride.requested', 'Ride request', 'Khamyr requested a ride from Europa Pension Inn, Cebu City, Central Visayas.', '2026-12-12 11:00:07', '2026-12-12 10:45:58'),
(1045, 5, 'ride.accepted', 'Rider assigned', 'Boyet accepted your ride request.', '2026-12-12 11:00:09', '2026-12-12 10:46:03'),
(1046, 5, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Commuter wallet for the Motorcycle ride. Balance: 2405.00.', '2026-12-12 11:00:09', '2026-12-12 10:46:03'),
(1047, 7, 'ride.charged', 'Ride commission charged', '5.00 points charged to your Rider wallet for the Motorcycle ride. Balance: 2485.00.', '2026-12-12 11:00:07', '2026-12-12 10:46:03'),
(1048, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Arriving.', '2026-12-12 11:00:09', '2026-12-12 10:46:14'),
(1049, 5, 'ride.status', 'Ride status updated', 'Your ride status is now In Progress.', '2026-12-12 11:00:09', '2026-12-12 10:46:16'),
(1050, 5, 'ride.status', 'Ride status updated', 'Your ride status is now Completed.', '2026-12-12 11:00:09', '2026-12-12 11:00:07');
INSERT INTO `notifications` (`id`, `user_id`, `type`, `title`, `message`, `read_at`, `created_at`) VALUES
(1051, 5, 'points.topped_up', 'Points added', '40.00 points added to your Commuter wallet. Reason: Points topped up. New balance: 2445.00.', NULL, '2026-12-14 02:11:48'),
(1052, 5, 'points.topped_up', 'Points added', '5.00 points added to your Commuter wallet. Reason: Points topped up. New balance: 2450.00.', NULL, '2026-12-14 02:36:57'),
(1053, 7, 'points.topped_up', 'Points added', '5.00 points added to your Rider wallet. Reason: Points topped up. New balance: 2490.00.', '2026-12-14 05:16:37', '2026-12-14 02:37:20'),
(1054, 7, 'points.topped_up', 'Points added', '5.00 points added to your Rider wallet. Reason: Points topped up. New balance: 2495.00.', '2026-12-14 05:16:37', '2026-12-14 02:37:34'),
(1055, 5, 'points.topped_up', 'Points added', '20.00 points added to your Commuter wallet. Reason: Top-up CS20261214023857739839. New balance: 2470.00.', NULL, '2026-12-14 02:39:16');

-- --------------------------------------------------------

--
-- Table structure for table `organizational_units`
--

CREATE TABLE `organizational_units` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `organization_id` bigint(20) UNSIGNED NOT NULL,
  `parent_unit_id` bigint(20) UNSIGNED DEFAULT NULL,
  `name` varchar(160) NOT NULL,
  `status` enum('Active','Disabled') NOT NULL DEFAULT 'Active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `organizational_units`
--

INSERT INTO `organizational_units` (`id`, `organization_id`, `parent_unit_id`, `name`, `status`, `created_at`) VALUES
(1, 1, NULL, 'Raymart Calipay', 'Active', '2026-10-29 03:44:59'),
(2, 1, NULL, 'Raymart Calipay', 'Active', '2026-10-29 03:50:50'),
(3, 1, NULL, 'dsfdsf dfsgfdsg', 'Active', '2026-11-24 06:33:05'),
(4, 1, NULL, 'sdsada sdfsdfs', 'Active', '2026-12-07 06:34:37');

-- --------------------------------------------------------

--
-- Table structure for table `organizations`
--

CREATE TABLE `organizations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(160) NOT NULL,
  `status` enum('Active','Disabled') NOT NULL DEFAULT 'Active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `organizations`
--

INSERT INTO `organizations` (`id`, `name`, `status`, `created_at`) VALUES
(1, 'IBS-RIDES', 'Active', '2026-10-29 03:44:59');

-- --------------------------------------------------------

--
-- Table structure for table `permissions`
--

CREATE TABLE `permissions` (
  `id` smallint(5) UNSIGNED NOT NULL,
  `name` varchar(80) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `permissions`
--

INSERT INTO `permissions` (`id`, `name`) VALUES
(1, 'accounts.create'),
(2, 'accounts.list'),
(3, 'accounts.status'),
(14, 'banking.manage'),
(15, 'banking.reconcile'),
(16, 'debts.manage'),
(12, 'finance.approve'),
(11, 'finance.manage'),
(13, 'finance.report'),
(10, 'locations.nearby_requests'),
(9, 'locations.nearby_riders'),
(8, 'locations.update'),
(6, 'rides.accept'),
(4, 'rides.manage'),
(5, 'rides.request'),
(7, 'rides.track');

-- --------------------------------------------------------

--
-- Table structure for table `point_balances`
--

CREATE TABLE `point_balances` (
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `account_role` varchar(3) NOT NULL DEFAULT 'CLB',
  `balance` decimal(18,2) NOT NULL DEFAULT 0.00,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `point_balances`
--

INSERT INTO `point_balances` (`user_id`, `account_role`, `balance`, `updated_at`) VALUES
(5, 'CLB', 2470.00, '2026-12-14 02:39:16'),
(7, 'CLP', 2495.00, '2026-12-14 02:37:33'),
(33, 'CLB', 500.00, '2026-12-09 06:37:22');

-- --------------------------------------------------------

--
-- Table structure for table `point_transactions`
--

CREATE TABLE `point_transactions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `account_role` varchar(3) NOT NULL DEFAULT 'CLB',
  `entry_type` enum('Credit','Debit') NOT NULL,
  `kind` enum('Top-up','Ride commission','Reversal') NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `balance_after` decimal(18,2) NOT NULL,
  `ride_id` bigint(20) UNSIGNED DEFAULT NULL,
  `reverts_transaction_id` bigint(20) UNSIGNED DEFAULT NULL,
  `vehicle_type` varchar(80) DEFAULT NULL,
  `created_by` bigint(20) UNSIGNED DEFAULT NULL,
  `note` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `point_transactions`
--

INSERT INTO `point_transactions` (`id`, `user_id`, `account_role`, `entry_type`, `kind`, `amount`, `balance_after`, `ride_id`, `reverts_transaction_id`, `vehicle_type`, `created_by`, `note`, `created_at`) VALUES
(13, 5, 'CLB', 'Credit', 'Top-up', 100.00, 100.00, NULL, NULL, NULL, 1, 'Points topped up', '2026-11-05 03:55:14'),
(14, 7, 'CLP', 'Credit', 'Top-up', 100.00, 100.00, NULL, NULL, NULL, 1, 'Points topped up', '2026-11-05 04:43:11'),
(15, 7, 'CLP', 'Debit', 'Reversal', 100.00, 0.00, NULL, 14, NULL, 1, 'Reverted entry #14', '2026-11-05 04:43:45'),
(16, 7, 'CLP', 'Credit', 'Top-up', 100.00, 100.00, NULL, NULL, NULL, 1, 'Points topped up', '2026-11-05 04:45:48'),
(17, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 95.00, 31, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-05 04:50:48'),
(18, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 95.00, 31, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-05 04:50:48'),
(25, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 90.00, 35, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-05 08:51:58'),
(26, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 90.00, 35, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-05 08:51:58'),
(27, 5, 'CLB', 'Credit', 'Top-up', 10.00, 100.00, NULL, NULL, NULL, 1, 'Points topped up', '2026-11-06 03:46:43'),
(28, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 95.00, 37, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 03:47:46'),
(29, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 85.00, 37, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 03:47:46'),
(30, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 90.00, 38, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 03:49:23'),
(31, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 80.00, 38, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 03:49:23'),
(32, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 85.00, 39, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 05:02:04'),
(33, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 75.00, 39, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 05:02:04'),
(34, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 80.00, 40, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 08:26:42'),
(35, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 70.00, 40, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 08:26:42'),
(36, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 75.00, 41, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 08:28:01'),
(37, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 65.00, 41, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 08:28:01'),
(38, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 70.00, 42, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 08:28:48'),
(39, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 60.00, 42, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 08:28:48'),
(40, 5, 'CLB', 'Credit', 'Top-up', 10.00, 80.00, NULL, NULL, NULL, 1, 'Due to your honesty', '2026-11-06 08:30:54'),
(41, 5, 'CLB', 'Debit', 'Reversal', 10.00, 70.00, NULL, 40, NULL, 1, 'Reverted entry #40', '2026-11-06 08:31:33'),
(42, 7, 'CLP', 'Credit', 'Reversal', 5.00, 65.00, NULL, 39, NULL, 1, 'Reverted entry #39', '2026-11-06 08:47:03'),
(43, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 65.00, 43, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 09:10:28'),
(44, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 60.00, 43, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-06 09:10:28'),
(45, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 60.00, 44, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 07:17:58'),
(46, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 55.00, 44, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 07:17:58'),
(47, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 55.00, 45, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 07:23:12'),
(48, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 50.00, 45, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 07:23:12'),
(49, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 50.00, 46, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 07:31:27'),
(50, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 45.00, 46, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 07:31:27'),
(51, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 45.00, 47, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 07:45:33'),
(52, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 40.00, 47, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 07:45:33'),
(53, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 40.00, 48, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 07:48:13'),
(54, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 35.00, 48, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 07:48:14'),
(55, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 35.00, 49, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 08:18:09'),
(56, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 30.00, 49, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 08:18:09'),
(57, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 30.00, 50, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 08:24:14'),
(58, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 25.00, 50, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-07 08:24:14'),
(59, 7, 'CLP', 'Credit', 'Top-up', 5.00, 30.00, NULL, NULL, NULL, 1, 'Points topped up', '2026-11-07 08:26:02'),
(61, 5, 'CLB', 'Credit', 'Top-up', 3000.00, 3030.00, NULL, NULL, NULL, 1, 'Top-up CS20261109052213395472', '2026-11-09 09:17:20'),
(62, 5, 'CLB', 'Credit', 'Top-up', 3000.00, 6030.00, NULL, NULL, NULL, 1, 'Top-up CS20261109094228231470', '2026-11-09 09:43:22'),
(63, 5, 'CLB', 'Debit', 'Reversal', 3000.00, 3030.00, NULL, 62, NULL, 1, 'Reverted entry #62', '2026-11-09 09:44:02'),
(64, 5, 'CLB', 'Credit', 'Top-up', 3000.00, 6030.00, NULL, NULL, NULL, 1, 'Top-up CS20261109095259996739', '2026-11-09 09:53:11'),
(65, 5, 'CLB', 'Debit', 'Reversal', 3000.00, 3030.00, NULL, 64, NULL, 1, 'Reverted entry #64', '2026-11-09 10:08:52'),
(66, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 3025.00, 51, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-09 10:23:49'),
(67, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 25.00, 51, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-09 10:23:49'),
(68, 7, 'CLP', 'Credit', 'Top-up', 3000.00, 3025.00, NULL, NULL, NULL, 1, 'Top-up CS20261109104311264306', '2026-11-09 10:43:28'),
(69, 7, 'CLP', 'Debit', 'Reversal', 3000.00, 25.00, NULL, 68, NULL, 1, 'Reverted entry #68', '2026-11-09 10:48:23'),
(70, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 3020.00, 52, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-10 02:36:23'),
(71, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 20.00, 52, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-10 02:36:23'),
(72, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 3015.00, 53, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-10 02:38:18'),
(73, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 15.00, 53, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-10 02:38:18'),
(74, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 3010.00, 54, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-10 02:40:08'),
(75, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 10.00, 54, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-10 02:40:08'),
(76, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 3005.00, 55, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-10 02:41:58'),
(77, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 5.00, 55, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-10 02:41:58'),
(78, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 3000.00, 56, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-10 02:42:44'),
(79, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 0.00, 56, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-10 02:42:44'),
(80, 7, 'CLP', 'Credit', 'Top-up', 20.00, 20.00, NULL, NULL, NULL, 1, 'Points topped up', '2026-11-10 02:59:12'),
(81, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2995.00, 57, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-11 03:46:40'),
(82, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 15.00, 57, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-11 03:46:40'),
(83, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2990.00, 58, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 03:01:23'),
(84, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 10.00, 58, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 03:01:23'),
(85, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2985.00, 59, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 03:05:40'),
(86, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 5.00, 59, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 03:05:40'),
(87, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2980.00, 60, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 07:20:48'),
(88, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 0.00, 60, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 07:20:48'),
(89, 7, 'CLP', 'Credit', 'Top-up', 50.00, 50.00, NULL, NULL, NULL, 1, 'Points topped up', '2026-11-12 07:23:54'),
(90, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2975.00, 61, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 07:30:39'),
(91, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 45.00, 61, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 07:30:39'),
(92, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2970.00, 62, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 08:17:09'),
(93, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 40.00, 62, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 08:17:09'),
(94, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2965.00, 63, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 08:31:04'),
(95, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 35.00, 63, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 08:31:04'),
(96, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2960.00, 64, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 10:06:48'),
(97, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 30.00, 64, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 10:06:48'),
(98, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2955.00, 65, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 11:04:50'),
(99, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 25.00, 65, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-12 11:04:50'),
(100, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2950.00, 66, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 02:23:42'),
(101, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 20.00, 66, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 02:23:42'),
(102, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2945.00, 67, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 02:59:24'),
(103, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 15.00, 67, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 02:59:24'),
(104, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2940.00, 68, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 06:10:30'),
(105, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 10.00, 68, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 06:10:30'),
(106, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2935.00, 69, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 06:39:53'),
(107, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 5.00, 69, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 06:39:53'),
(108, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2930.00, 70, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 06:58:41'),
(109, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 0.00, 70, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 06:58:41'),
(110, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2925.00, 71, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 06:59:37'),
(111, 7, 'CLP', 'Debit', 'Ride commission', 5.00, -5.00, 71, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-13 06:59:37'),
(112, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2920.00, 72, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-17 03:28:37'),
(113, 7, 'CLP', 'Debit', 'Ride commission', 5.00, -10.00, 72, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-17 03:28:37'),
(114, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2915.00, 73, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-17 06:22:14'),
(115, 7, 'CLP', 'Debit', 'Ride commission', 5.00, -15.00, 73, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-17 06:22:14'),
(116, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2910.00, 74, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-19 02:19:32'),
(117, 7, 'CLP', 'Debit', 'Ride commission', 5.00, -20.00, 74, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-19 02:19:32'),
(118, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2905.00, 75, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-19 04:48:53'),
(119, 7, 'CLP', 'Debit', 'Ride commission', 5.00, -25.00, 75, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-19 04:48:53'),
(120, 7, 'CLP', 'Credit', 'Top-up', 10.00, -15.00, NULL, NULL, NULL, 1, 'nindot kay performance', '2026-11-20 04:32:22'),
(121, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2900.00, 76, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-20 07:15:15'),
(122, 7, 'CLP', 'Debit', 'Ride commission', 5.00, -20.00, 76, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-20 07:15:15'),
(123, 7, 'CLP', 'Credit', 'Top-up', 3000.00, 2980.00, NULL, NULL, NULL, 1, 'Top-up CS20261120072923418416', '2026-11-20 07:29:51'),
(124, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2895.00, 77, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-21 03:05:01'),
(125, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2975.00, 77, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-21 03:05:01'),
(126, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2890.00, 78, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 02:00:24'),
(127, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2970.00, 78, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 02:00:24'),
(128, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2885.00, 79, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 02:20:11'),
(129, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2965.00, 79, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 02:20:11'),
(130, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2880.00, 80, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 05:29:22'),
(131, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2960.00, 80, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 05:29:22'),
(132, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2875.00, 81, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 05:31:07'),
(133, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2955.00, 81, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 05:31:07'),
(134, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2870.00, 82, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 06:13:14'),
(135, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2950.00, 82, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 06:13:14'),
(136, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2865.00, 83, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 07:37:30'),
(137, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2945.00, 83, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 07:37:30'),
(138, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2860.00, 84, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 11:13:02'),
(139, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2940.00, 84, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-24 11:13:02'),
(140, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2855.00, 85, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 05:03:58'),
(141, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2935.00, 85, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 05:03:58'),
(142, 7, 'CLP', 'Credit', 'Top-up', 100.00, 3035.00, NULL, NULL, NULL, 1, 'Top-up CS20261126035318950187', '2026-11-26 05:14:28'),
(143, 7, 'CLP', 'Debit', 'Reversal', 100.00, 2935.00, NULL, 142, NULL, 1, 'Reverted by administrator', '2026-11-26 05:14:39'),
(144, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2850.00, 86, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 06:39:26'),
(145, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2930.00, 86, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 06:39:26'),
(146, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2845.00, 87, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 06:49:01'),
(147, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2925.00, 87, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 06:49:01'),
(148, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2840.00, 88, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 07:01:04'),
(149, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2920.00, 88, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 07:01:04'),
(150, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2835.00, 89, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 07:04:49'),
(151, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2915.00, 89, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 07:04:49'),
(152, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2830.00, 90, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 07:23:49'),
(153, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2910.00, 90, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 07:23:49'),
(154, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2825.00, 91, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 07:29:23'),
(155, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2905.00, 91, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-11-26 07:29:23'),
(156, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2820.00, 92, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-01 09:14:03'),
(157, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2900.00, 92, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-01 09:14:03'),
(158, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2815.00, 93, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-01 09:33:06'),
(159, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2895.00, 93, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-01 09:33:06'),
(160, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2810.00, 94, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-01 10:25:09'),
(161, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2890.00, 94, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-01 10:25:09'),
(162, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2805.00, 95, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 02:48:44'),
(163, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2885.00, 95, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 02:48:44'),
(164, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2800.00, 96, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 04:41:00'),
(165, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2880.00, 96, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 04:41:00'),
(166, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2795.00, 97, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 05:54:33'),
(167, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2875.00, 97, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 05:54:33'),
(168, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2790.00, 98, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 06:51:07'),
(169, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2870.00, 98, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 06:51:07'),
(170, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2785.00, 99, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 07:46:00'),
(171, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2865.00, 99, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 07:46:00'),
(172, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2780.00, 100, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 08:01:33'),
(173, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2860.00, 100, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 08:01:33'),
(174, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2775.00, 101, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 08:38:13'),
(175, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2855.00, 101, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 08:38:13'),
(176, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2770.00, 102, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 08:59:30'),
(177, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2850.00, 102, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 08:59:30'),
(178, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2765.00, 103, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 09:27:11'),
(179, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2845.00, 103, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 09:27:11'),
(180, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2760.00, 104, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 09:46:09'),
(181, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2840.00, 104, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 09:46:09'),
(182, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2755.00, 105, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 09:58:06'),
(183, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2835.00, 105, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 09:58:06'),
(184, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2750.00, 106, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 10:02:20'),
(185, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2830.00, 106, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 10:02:20'),
(186, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2745.00, 107, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 10:55:03'),
(187, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2825.00, 107, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-02 10:55:03'),
(188, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2740.00, 108, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 03:16:22'),
(189, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2820.00, 108, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 03:16:22'),
(190, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2735.00, 109, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 03:35:11'),
(191, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2815.00, 109, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 03:35:11'),
(192, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2730.00, 110, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 04:34:58'),
(193, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2810.00, 110, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 04:34:58'),
(194, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2725.00, 111, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 04:58:55'),
(195, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2805.00, 111, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 04:58:55'),
(196, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2720.00, 112, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 05:05:52'),
(197, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2800.00, 112, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 05:05:52'),
(198, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2715.00, 113, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 05:13:50'),
(199, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2795.00, 113, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 05:13:50'),
(200, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2710.00, 114, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 05:29:20'),
(201, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2790.00, 114, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 05:29:20'),
(202, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2705.00, 115, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 05:49:25'),
(203, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2785.00, 115, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 05:49:25'),
(204, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2700.00, 116, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 07:45:42'),
(205, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2780.00, 116, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 07:45:42'),
(206, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2695.00, 117, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 09:23:32'),
(207, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2775.00, 117, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-03 09:23:32'),
(208, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2690.00, 118, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-04 07:57:27'),
(209, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2770.00, 118, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-04 07:57:27'),
(210, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2685.00, 119, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-04 08:22:48'),
(211, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2765.00, 119, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-04 08:22:48'),
(212, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2680.00, 120, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-04 08:27:29'),
(213, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2760.00, 120, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-04 08:27:29'),
(214, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2675.00, 121, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-04 09:49:47'),
(215, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2755.00, 121, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-04 09:49:47'),
(216, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2670.00, 122, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 03:35:38'),
(217, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2750.00, 122, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 03:35:38'),
(218, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2665.00, 123, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 03:45:22'),
(219, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2745.00, 123, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 03:45:22'),
(220, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2660.00, 124, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 04:24:30'),
(221, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2740.00, 124, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 04:24:30'),
(222, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2655.00, 125, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 04:46:21'),
(223, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2735.00, 125, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 04:46:21'),
(224, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2650.00, 126, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 04:50:39'),
(225, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2730.00, 126, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 04:50:39'),
(226, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2645.00, 127, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 05:04:24'),
(227, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2725.00, 127, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 05:04:24'),
(228, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2640.00, 128, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 05:05:36'),
(229, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2720.00, 128, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 05:05:36'),
(230, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2635.00, 129, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 07:19:58'),
(231, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2715.00, 129, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 07:19:58'),
(232, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2630.00, 130, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 09:38:08'),
(233, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2710.00, 130, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 09:38:08'),
(234, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2625.00, 131, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 09:40:14'),
(235, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2705.00, 131, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-05 09:40:14'),
(236, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2620.00, 132, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-06 03:26:18'),
(237, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2700.00, 132, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-06 03:26:18'),
(238, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2615.00, 133, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-06 03:32:58'),
(239, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2695.00, 133, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-06 03:32:58'),
(240, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2610.00, 134, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-06 03:46:16'),
(241, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2690.00, 134, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-06 03:46:16'),
(242, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2605.00, 135, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-06 06:12:32'),
(243, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2685.00, 135, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-06 06:12:32'),
(244, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2600.00, 136, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-06 07:01:35'),
(245, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2680.00, 136, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-06 07:01:35'),
(246, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2595.00, 137, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 02:09:31'),
(247, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2675.00, 137, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 02:09:31'),
(248, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2590.00, 138, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 04:05:59'),
(249, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2670.00, 138, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 04:05:59'),
(250, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2585.00, 139, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 06:37:40'),
(251, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2665.00, 139, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 06:37:40'),
(252, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2580.00, 140, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 09:49:41'),
(253, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2660.00, 140, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 09:49:41'),
(254, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2575.00, 141, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 09:59:40'),
(255, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2655.00, 141, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 09:59:40'),
(256, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2570.00, 142, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:01:05'),
(257, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2650.00, 142, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:01:05'),
(258, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2565.00, 143, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:12:17'),
(259, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2645.00, 143, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:12:17'),
(260, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2560.00, 144, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:25:42'),
(261, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2640.00, 144, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:25:42'),
(262, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2555.00, 145, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:35:20'),
(263, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2635.00, 145, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:35:20'),
(264, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2550.00, 146, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:38:40'),
(265, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2630.00, 146, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:38:40'),
(266, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2545.00, 147, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:44:36'),
(267, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2625.00, 147, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-07 10:44:36'),
(268, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2540.00, 148, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 02:51:56'),
(269, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2620.00, 148, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 02:51:56'),
(270, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2535.00, 149, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 02:58:02'),
(271, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2615.00, 149, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 02:58:02'),
(272, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2530.00, 150, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 03:10:43'),
(273, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2610.00, 150, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 03:10:43'),
(274, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2525.00, 151, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 03:19:35'),
(275, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2605.00, 151, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 03:19:35'),
(276, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2520.00, 152, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 04:57:40'),
(277, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2600.00, 152, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 04:57:40'),
(278, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2515.00, 153, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 06:40:57'),
(279, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2595.00, 153, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 06:40:57'),
(280, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2510.00, 154, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 08:55:04'),
(281, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2590.00, 154, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-08 08:55:04'),
(282, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2505.00, 155, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 03:52:44'),
(283, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2585.00, 155, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 03:52:44'),
(284, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2500.00, 156, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 04:04:34'),
(285, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2580.00, 156, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 04:04:34'),
(286, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2495.00, 157, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 04:14:29'),
(287, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2575.00, 157, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 04:14:29'),
(288, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2490.00, 158, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 04:21:34'),
(289, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2570.00, 158, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 04:21:34'),
(290, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2485.00, 159, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 05:23:38'),
(291, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2565.00, 159, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 05:23:38'),
(292, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2480.00, 160, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 05:38:56'),
(293, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2560.00, 160, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 05:38:56'),
(294, 33, 'CLB', 'Credit', 'Top-up', 500.00, 500.00, NULL, NULL, NULL, 1, 'test', '2026-12-09 06:37:22'),
(295, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2475.00, 161, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 07:16:21'),
(296, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2555.00, 161, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 07:16:21'),
(297, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2470.00, 162, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 07:27:06'),
(298, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2550.00, 162, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 07:27:06'),
(299, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2465.00, 163, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 07:36:13'),
(300, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2545.00, 163, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 07:36:13'),
(301, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2460.00, 164, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 07:44:42'),
(302, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2540.00, 164, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 07:44:42'),
(303, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2455.00, 165, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 07:59:13'),
(304, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2535.00, 165, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 07:59:13'),
(305, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2450.00, 166, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 08:20:35'),
(306, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2530.00, 166, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 08:20:35'),
(307, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2445.00, 167, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 11:01:35'),
(308, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2525.00, 167, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 11:01:35'),
(309, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2440.00, 168, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 11:04:03'),
(310, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2520.00, 168, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-09 11:04:03'),
(311, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2435.00, 169, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-10 07:42:32'),
(312, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2515.00, 169, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-10 07:42:32'),
(313, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2430.00, 170, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-10 08:17:30'),
(314, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2510.00, 170, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-10 08:17:30'),
(315, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2425.00, 171, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-12 09:00:20'),
(316, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2505.00, 171, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-12 09:00:20'),
(317, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2420.00, 172, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-12 10:14:43'),
(318, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2500.00, 172, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-12 10:14:43'),
(319, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2415.00, 173, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-12 10:16:03'),
(320, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2495.00, 173, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-12 10:16:03'),
(321, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2410.00, 174, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-12 10:33:04'),
(322, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2490.00, 174, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-12 10:33:04'),
(323, 5, 'CLB', 'Debit', 'Ride commission', 5.00, 2405.00, 175, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-12 10:46:03'),
(324, 7, 'CLP', 'Debit', 'Ride commission', 5.00, 2485.00, 175, NULL, 'Motorcycle', NULL, 'Motorcycle ride commission', '2026-12-12 10:46:03'),
(325, 5, 'CLB', 'Credit', 'Top-up', 40.00, 2445.00, NULL, NULL, NULL, 1, 'Points topped up', '2026-12-14 02:11:48'),
(326, 5, 'CLB', 'Credit', 'Top-up', 5.00, 2450.00, NULL, NULL, NULL, 1, 'Points topped up', '2026-12-14 02:36:57'),
(327, 7, 'CLP', 'Credit', 'Top-up', 5.00, 2490.00, NULL, NULL, NULL, 1, 'Points topped up', '2026-12-14 02:37:20'),
(328, 7, 'CLP', 'Credit', 'Top-up', 5.00, 2495.00, NULL, NULL, NULL, 1, 'Points topped up', '2026-12-14 02:37:34'),
(329, 5, 'CLB', 'Credit', 'Top-up', 20.00, 2470.00, NULL, NULL, NULL, 1, 'Top-up CS20261214023857739839', '2026-12-14 02:39:16');

-- --------------------------------------------------------

--
-- Table structure for table `rider_profiles`
--

CREATE TABLE `rider_profiles` (
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `approved_at` datetime DEFAULT NULL,
  `approved_by` bigint(20) UNSIGNED DEFAULT NULL,
  `online` tinyint(1) NOT NULL DEFAULT 0,
  `available` tinyint(1) NOT NULL DEFAULT 0,
  `service_area_id` bigint(20) UNSIGNED DEFAULT NULL,
  `drivers_license_number` varchar(80) DEFAULT NULL,
  `drivers_license_valid_until` date DEFAULT NULL,
  `franchise_number` varchar(80) DEFAULT NULL,
  `franchise_valid_until` date DEFAULT NULL,
  `primary_service` varchar(80) DEFAULT NULL,
  `secondary_services` varchar(255) DEFAULT NULL,
  `passenger_count` smallint(5) UNSIGNED DEFAULT NULL,
  `fare_type` varchar(32) DEFAULT NULL,
  `ringtone_path` varchar(255) DEFAULT NULL,
  `ringtone_upload_path` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rider_profiles`
--

INSERT INTO `rider_profiles` (`user_id`, `approved_at`, `approved_by`, `online`, `available`, `service_area_id`, `drivers_license_number`, `drivers_license_valid_until`, `franchise_number`, `franchise_valid_until`, `primary_service`, `secondary_services`, `passenger_count`, `fare_type`, `ringtone_path`, `ringtone_upload_path`) VALUES
(5, '2026-11-27 08:25:28', 30, 1, 1, NULL, 'sfgdfg', '2027-12-20', 'dfgdfg', '2027-12-20', 'Car Taxi', 'Motory Taxi', 1, 'Open Rate', NULL, NULL),
(7, '2026-10-30 06:57:27', 1, 1, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'uploads/rider-ringtones/85b041d96dce91fb179ebd57e2c60a40.mp3', 'uploads/rider-ringtones/85b041d96dce91fb179ebd57e2c60a40.mp3');

-- --------------------------------------------------------

--
-- Table structure for table `rider_registration_applications`
--

CREATE TABLE `rider_registration_applications` (
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `application_address` varchar(255) DEFAULT NULL,
  `application_age` tinyint(3) UNSIGNED DEFAULT NULL,
  `application_phone` varchar(32) DEFAULT NULL,
  `status` enum('Pending','Approved','Rejected') NOT NULL DEFAULT 'Pending',
  `vehicle_type` varchar(80) NOT NULL,
  `vehicle_make` varchar(80) NOT NULL,
  `vehicle_model` varchar(80) NOT NULL,
  `year_model` smallint(5) UNSIGNED NOT NULL,
  `plate_number` varchar(32) NOT NULL,
  `registration_valid_until` date NOT NULL,
  `drivers_license_number` varchar(80) NOT NULL,
  `drivers_license_valid_until` date NOT NULL,
  `franchise_number` varchar(80) NOT NULL,
  `franchise_valid_until` date NOT NULL,
  `primary_service` varchar(80) NOT NULL,
  `secondary_services` varchar(255) DEFAULT NULL,
  `passenger_count` smallint(5) UNSIGNED NOT NULL,
  `fare_type` varchar(32) NOT NULL DEFAULT 'Open Rate',
  `photo_front_path` varchar(255) NOT NULL,
  `photo_left_path` varchar(255) NOT NULL,
  `photo_right_path` varchar(255) NOT NULL,
  `photo_back_path` varchar(255) NOT NULL,
  `reviewed_by` bigint(20) UNSIGNED DEFAULT NULL,
  `reviewed_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rider_registration_applications`
--

INSERT INTO `rider_registration_applications` (`user_id`, `application_address`, `application_age`, `application_phone`, `status`, `vehicle_type`, `vehicle_make`, `vehicle_model`, `year_model`, `plate_number`, `registration_valid_until`, `drivers_license_number`, `drivers_license_valid_until`, `franchise_number`, `franchise_valid_until`, `primary_service`, `secondary_services`, `passenger_count`, `fare_type`, `photo_front_path`, `photo_left_path`, `photo_right_path`, `photo_back_path`, `reviewed_by`, `reviewed_at`, `created_at`, `updated_at`) VALUES
(5, 'Poblacion, Madridejos, Cebu', 23, '09638271271', 'Approved', 'Motorcycle', 'jsdkasdas', 'dkasfjsdkfj', 2021, 'SLDFKLSDKFSD', '2027-12-22', 'sfgdfg', '2027-12-20', 'dfgdfg', '2027-12-20', 'Car Taxi', 'Motory Taxi', 1, 'Open Rate', 'uploads/vehicles/dd7b59a6386c3b7ab56f911b1100d51d.jpg', 'uploads/vehicles/f5299a04006f20498e9efc6d8063e936.jpg', 'uploads/vehicles/75e2e5da395ab76544d5308069d9d8d6.jpg', 'uploads/vehicles/deb357234d21b5f2b06f7745f63afe22.jpg', 30, '2026-11-27 08:25:28', '2026-11-27 08:09:10', '2026-11-27 08:25:28'),
(31, 'Poblacion, Madridejos, Cebu.', 43, '09999999999', 'Pending', 'Car/Taxi', 'sdfsdf', 'sdfsdfsd', 2023, 'DFGDFGFDG', '2030-12-25', 'sdfdsf', '2030-12-07', 'dsfdsf', '2030-12-07', 'Car Taxi', 'Motorcycle', 1, 'Open Rate', 'uploads/vehicles/17542776f0d5b5682bbf64e6ea83f458.jpg', 'uploads/vehicles/fb49ae968668ae845d9e6d83a0429333.jpg', 'uploads/vehicles/527916996be4f4d3b5d6db3f40a2ad05.jpg', 'uploads/vehicles/dcc840a8293aaeb6720e4d14de65cab8.jpg', NULL, NULL, '2026-12-07 04:15:20', '2026-12-07 04:15:20');

-- --------------------------------------------------------

--
-- Table structure for table `rider_request_rejections`
--

CREATE TABLE `rider_request_rejections` (
  `ride_request_id` bigint(20) UNSIGNED NOT NULL,
  `rider_user_id` bigint(20) UNSIGNED NOT NULL,
  `rejected_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rider_request_rejections`
--

INSERT INTO `rider_request_rejections` (`ride_request_id`, `rider_user_id`, `rejected_at`) VALUES
(38, 7, '2026-11-04 04:33:46'),
(62, 7, '2026-11-06 09:10:00'),
(69, 7, '2026-11-07 07:17:10'),
(70, 7, '2026-11-07 07:17:20'),
(105, 7, '2026-11-12 08:02:30'),
(170, 7, '2026-11-26 07:15:18'),
(231, 7, '2026-12-08 02:59:09'),
(233, 7, '2026-12-08 03:17:30'),
(237, 7, '2026-12-08 07:06:58'),
(238, 7, '2026-12-08 07:21:55'),
(239, 7, '2026-12-08 07:32:49'),
(242, 7, '2026-12-08 08:09:59'),
(243, 7, '2026-12-08 08:45:08'),
(252, 7, '2026-12-09 06:57:41');

-- --------------------------------------------------------

--
-- Table structure for table `rides`
--

CREATE TABLE `rides` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `request_id` bigint(20) UNSIGNED NOT NULL,
  `commuter_user_id` bigint(20) UNSIGNED NOT NULL,
  `rider_user_id` bigint(20) UNSIGNED NOT NULL,
  `status` enum('Accepted','Arriving','In Progress','Completed','Cancelled') NOT NULL DEFAULT 'Accepted',
  `fare_amount` decimal(10,2) DEFAULT NULL,
  `accepted_at` datetime NOT NULL,
  `started_at` datetime DEFAULT NULL,
  `completed_at` datetime DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rides`
--

INSERT INTO `rides` (`id`, `request_id`, `commuter_user_id`, `rider_user_id`, `status`, `fare_amount`, `accepted_at`, `started_at`, `completed_at`, `cancelled_at`, `created_at`) VALUES
(15, 28, 5, 7, 'Completed', NULL, '2026-11-02 08:13:29', '2026-11-02 08:14:56', '2026-11-02 08:15:09', NULL, '2026-11-02 08:13:29'),
(16, 29, 5, 7, 'Completed', NULL, '2026-11-02 08:49:30', '2026-11-02 08:49:33', '2026-11-02 08:49:38', NULL, '2026-11-02 08:49:30'),
(17, 30, 5, 7, 'Completed', NULL, '2026-11-02 08:49:53', '2026-11-02 08:49:57', '2026-11-02 08:50:00', NULL, '2026-11-02 08:49:53'),
(18, 32, 5, 7, 'Completed', NULL, '2026-11-02 08:53:22', '2026-11-02 09:52:02', '2026-11-02 09:52:08', NULL, '2026-11-02 08:53:22'),
(19, 33, 5, 7, 'Completed', NULL, '2026-11-02 10:34:44', '2026-11-02 10:35:44', '2026-11-02 10:35:46', NULL, '2026-11-02 10:34:44'),
(20, 35, 5, 7, 'Completed', NULL, '2026-11-04 01:52:57', '2026-11-04 03:10:10', '2026-11-04 03:16:34', NULL, '2026-11-04 01:52:57'),
(21, 36, 5, 7, 'Completed', NULL, '2026-11-04 03:24:09', '2026-11-04 04:11:02', '2026-11-04 04:11:04', NULL, '2026-11-04 03:24:09'),
(22, 39, 5, 7, 'Completed', NULL, '2026-11-04 04:46:26', '2026-11-04 04:50:23', '2026-11-04 04:50:36', NULL, '2026-11-04 04:46:26'),
(23, 40, 5, 7, 'Completed', NULL, '2026-11-04 06:43:39', '2026-11-04 06:43:53', '2026-11-04 06:43:54', NULL, '2026-11-04 06:43:39'),
(24, 41, 5, 7, 'Completed', NULL, '2026-11-04 07:07:49', '2026-11-04 07:07:56', '2026-11-04 07:08:00', NULL, '2026-11-04 07:07:49'),
(25, 42, 5, 7, 'Cancelled', NULL, '2026-11-04 07:18:57', NULL, NULL, '2026-11-04 07:19:07', '2026-11-04 07:18:57'),
(28, 45, 5, 7, 'Completed', NULL, '2026-11-04 08:33:40', '2026-11-04 08:34:36', '2026-11-04 08:34:47', NULL, '2026-11-04 08:33:40'),
(31, 49, 5, 7, 'Completed', NULL, '2026-11-05 04:50:48', '2026-11-05 04:50:54', '2026-11-05 04:50:55', NULL, '2026-11-05 04:50:48'),
(35, 54, 5, 7, 'Completed', NULL, '2026-11-05 08:51:58', '2026-11-05 08:52:04', '2026-11-05 08:52:06', NULL, '2026-11-05 08:51:58'),
(37, 56, 5, 7, 'Completed', NULL, '2026-11-06 03:47:46', '2026-11-06 03:47:52', '2026-11-06 03:47:58', NULL, '2026-11-06 03:47:46'),
(38, 57, 5, 7, 'Completed', NULL, '2026-11-06 03:49:23', '2026-11-06 03:50:14', '2026-11-06 03:50:50', NULL, '2026-11-06 03:49:23'),
(39, 58, 5, 7, 'Completed', NULL, '2026-11-06 05:02:04', '2026-11-06 05:02:20', '2026-11-06 05:02:25', NULL, '2026-11-06 05:02:04'),
(40, 59, 5, 7, 'Completed', NULL, '2026-11-06 08:26:42', '2026-11-06 08:27:01', '2026-11-06 08:27:28', NULL, '2026-11-06 08:26:42'),
(41, 60, 5, 7, 'Completed', NULL, '2026-11-06 08:28:01', '2026-11-06 08:28:05', '2026-11-06 08:28:06', NULL, '2026-11-06 08:28:01'),
(42, 61, 5, 7, 'Completed', NULL, '2026-11-06 08:28:48', '2026-11-06 08:28:53', '2026-11-06 08:28:59', NULL, '2026-11-06 08:28:48'),
(43, 63, 5, 7, 'Completed', NULL, '2026-11-06 09:10:28', '2026-11-06 09:10:36', '2026-11-06 09:10:39', NULL, '2026-11-06 09:10:28'),
(44, 71, 5, 7, 'Completed', NULL, '2026-11-07 07:17:58', '2026-11-07 07:18:20', '2026-11-07 07:18:28', NULL, '2026-11-07 07:17:58'),
(45, 72, 5, 7, 'Completed', NULL, '2026-11-07 07:23:12', '2026-11-07 07:23:18', '2026-11-07 07:30:23', NULL, '2026-11-07 07:23:12'),
(46, 73, 5, 7, 'Completed', NULL, '2026-11-07 07:31:27', '2026-11-07 07:31:40', '2026-11-07 07:32:56', NULL, '2026-11-07 07:31:27'),
(47, 74, 5, 7, 'Completed', NULL, '2026-11-07 07:45:33', '2026-11-07 07:45:38', '2026-11-07 07:45:40', NULL, '2026-11-07 07:45:33'),
(48, 75, 5, 7, 'Completed', NULL, '2026-11-07 07:48:13', '2026-11-07 07:48:17', '2026-11-07 07:48:18', NULL, '2026-11-07 07:48:13'),
(49, 76, 5, 7, 'Completed', NULL, '2026-11-07 08:18:09', '2026-11-07 08:18:17', '2026-11-07 08:18:20', NULL, '2026-11-07 08:18:09'),
(50, 77, 5, 7, 'Completed', NULL, '2026-11-07 08:24:14', '2026-11-07 08:24:23', '2026-11-07 08:24:26', NULL, '2026-11-07 08:24:14'),
(51, 78, 5, 7, 'Completed', NULL, '2026-11-09 10:23:49', '2026-11-09 10:23:55', '2026-11-09 10:23:58', NULL, '2026-11-09 10:23:49'),
(52, 79, 5, 7, 'Completed', NULL, '2026-11-10 02:36:23', '2026-11-10 02:36:33', '2026-11-10 02:37:00', NULL, '2026-11-10 02:36:23'),
(53, 80, 5, 7, 'Completed', NULL, '2026-11-10 02:38:18', '2026-11-10 02:38:27', '2026-11-10 02:38:30', NULL, '2026-11-10 02:38:18'),
(54, 81, 5, 7, 'Completed', NULL, '2026-11-10 02:40:08', '2026-11-10 02:40:27', '2026-11-10 02:40:30', NULL, '2026-11-10 02:40:08'),
(55, 82, 5, 7, 'Completed', NULL, '2026-11-10 02:41:58', '2026-11-10 02:42:12', '2026-11-10 02:42:16', NULL, '2026-11-10 02:41:58'),
(56, 83, 5, 7, 'Completed', NULL, '2026-11-10 02:42:44', '2026-11-10 02:42:49', '2026-11-10 02:42:51', NULL, '2026-11-10 02:42:44'),
(57, 84, 5, 7, 'Completed', NULL, '2026-11-11 03:46:40', '2026-11-11 03:46:52', '2026-11-11 03:46:53', NULL, '2026-11-11 03:46:40'),
(58, 85, 5, 7, 'Completed', NULL, '2026-11-12 03:01:23', '2026-11-12 03:01:27', '2026-11-12 03:01:32', NULL, '2026-11-12 03:01:23'),
(59, 86, 5, 7, 'Completed', NULL, '2026-11-12 03:05:40', '2026-11-12 03:05:45', '2026-11-12 03:05:47', NULL, '2026-11-12 03:05:40'),
(60, 87, 5, 7, 'Completed', NULL, '2026-11-12 07:20:48', '2026-11-12 07:21:03', '2026-11-12 07:21:16', NULL, '2026-11-12 07:20:48'),
(61, 96, 5, 7, 'Completed', NULL, '2026-11-12 07:30:39', '2026-11-12 07:30:44', '2026-11-12 07:30:46', NULL, '2026-11-12 07:30:39'),
(62, 112, 5, 7, 'Completed', NULL, '2026-11-12 08:17:09', '2026-11-12 08:17:21', '2026-11-12 08:17:23', NULL, '2026-11-12 08:17:09'),
(63, 113, 5, 7, 'Completed', NULL, '2026-11-12 08:31:04', '2026-11-12 08:31:21', '2026-11-12 08:42:25', NULL, '2026-11-12 08:31:04'),
(64, 114, 5, 7, 'Completed', NULL, '2026-11-12 10:06:48', '2026-11-12 10:06:54', '2026-11-12 10:06:56', NULL, '2026-11-12 10:06:48'),
(65, 115, 5, 7, 'Completed', NULL, '2026-11-12 11:04:50', '2026-11-12 11:05:09', '2026-11-12 11:05:17', NULL, '2026-11-12 11:04:50'),
(66, 116, 5, 7, 'Completed', NULL, '2026-11-13 02:23:42', '2026-11-13 02:28:44', '2026-11-13 02:29:08', NULL, '2026-11-13 02:23:42'),
(67, 117, 5, 7, 'Completed', NULL, '2026-11-13 02:59:24', '2026-11-13 02:59:43', '2026-11-13 03:00:13', NULL, '2026-11-13 02:59:24'),
(68, 122, 5, 7, 'Completed', NULL, '2026-11-13 06:10:30', '2026-11-13 06:10:53', '2026-11-13 06:11:26', NULL, '2026-11-13 06:10:30'),
(69, 123, 5, 7, 'Completed', NULL, '2026-11-13 06:39:53', '2026-11-13 06:40:35', '2026-11-13 06:41:02', NULL, '2026-11-13 06:39:53'),
(70, 124, 5, 7, 'Completed', NULL, '2026-11-13 06:58:41', '2026-11-13 06:58:54', '2026-11-13 06:59:03', NULL, '2026-11-13 06:58:41'),
(71, 125, 5, 7, 'Completed', NULL, '2026-11-13 06:59:37', '2026-11-13 06:59:44', '2026-11-13 06:59:51', NULL, '2026-11-13 06:59:37'),
(72, 127, 5, 7, 'Completed', NULL, '2026-11-17 03:28:37', '2026-11-17 03:30:15', '2026-11-17 03:30:32', NULL, '2026-11-17 03:28:37'),
(73, 128, 5, 7, 'Completed', NULL, '2026-11-17 06:22:14', '2026-11-17 06:22:23', '2026-11-17 06:22:44', NULL, '2026-11-17 06:22:14'),
(74, 133, 5, 7, 'Completed', NULL, '2026-11-19 02:19:32', '2026-11-19 02:21:18', '2026-11-19 02:21:36', NULL, '2026-11-19 02:19:32'),
(75, 134, 5, 7, 'Completed', NULL, '2026-11-19 04:48:53', '2026-11-19 04:49:13', '2026-11-19 04:49:28', NULL, '2026-11-19 04:48:53'),
(76, 137, 5, 7, 'Completed', NULL, '2026-11-20 07:15:15', '2026-11-20 07:20:27', '2026-11-20 07:20:29', NULL, '2026-11-20 07:15:15'),
(77, 151, 5, 7, 'Completed', NULL, '2026-11-21 03:05:01', '2026-11-21 03:05:13', '2026-11-21 03:05:39', NULL, '2026-11-21 03:05:01'),
(78, 154, 5, 7, 'Completed', 45.00, '2026-11-24 02:00:24', '2026-11-24 02:00:37', '2026-11-24 02:00:46', NULL, '2026-11-24 02:00:24'),
(79, 157, 5, 7, 'Completed', 45.00, '2026-11-24 02:20:11', '2026-11-24 02:20:21', '2026-11-24 02:20:24', NULL, '2026-11-24 02:20:11'),
(80, 158, 5, 7, 'Completed', 45.00, '2026-11-24 05:29:22', '2026-11-24 05:29:32', '2026-11-24 05:29:49', NULL, '2026-11-24 05:29:22'),
(81, 159, 5, 7, 'Completed', 46.00, '2026-11-24 05:31:07', '2026-11-24 05:31:37', '2026-11-24 05:31:39', NULL, '2026-11-24 05:31:07'),
(82, 162, 5, 7, 'Completed', 44.00, '2026-11-24 06:13:14', '2026-11-24 07:22:32', '2026-11-24 07:22:32', NULL, '2026-11-24 06:13:14'),
(83, 163, 5, 7, 'Completed', 44.00, '2026-11-24 07:37:30', '2026-11-24 07:37:41', '2026-11-24 07:46:51', NULL, '2026-11-24 07:37:30'),
(84, 164, 5, 7, 'Completed', 45.00, '2026-11-24 11:13:01', '2026-11-24 11:13:20', '2026-11-24 11:13:38', NULL, '2026-11-24 11:13:01'),
(85, 165, 5, 7, 'Completed', 49.00, '2026-11-26 05:03:58', '2026-11-26 05:04:15', '2026-11-26 05:04:20', NULL, '2026-11-26 05:03:58'),
(86, 166, 5, 7, 'Completed', 53.00, '2026-11-26 06:39:26', '2026-11-26 06:41:50', '2026-11-26 06:41:59', NULL, '2026-11-26 06:39:26'),
(87, 167, 5, 7, 'Completed', 47.00, '2026-11-26 06:49:01', '2026-11-26 06:52:30', '2026-11-26 06:52:38', NULL, '2026-11-26 06:49:01'),
(88, 168, 5, 7, 'Completed', 45.00, '2026-11-26 07:01:04', '2026-11-26 07:01:13', '2026-11-26 07:01:19', NULL, '2026-11-26 07:01:04'),
(89, 169, 5, 7, 'Completed', 43.00, '2026-11-26 07:04:49', '2026-11-26 07:04:54', '2026-11-26 07:05:08', NULL, '2026-11-26 07:04:49'),
(90, 171, 5, 7, 'Completed', 45.00, '2026-11-26 07:23:49', '2026-11-26 07:24:00', '2026-11-26 07:24:06', NULL, '2026-11-26 07:23:49'),
(91, 172, 5, 7, 'Completed', 50.00, '2026-11-26 07:29:23', '2026-11-26 07:29:32', '2026-11-26 07:30:43', NULL, '2026-11-26 07:29:23'),
(92, 173, 5, 7, 'Completed', 45.00, '2026-12-01 09:14:03', '2026-12-01 09:28:40', '2026-12-01 09:30:12', NULL, '2026-12-01 09:14:03'),
(93, 174, 5, 7, 'Completed', 55.00, '2026-12-01 09:33:06', '2026-12-01 09:38:09', '2026-12-01 09:38:18', NULL, '2026-12-01 09:33:06'),
(94, 175, 5, 7, 'Completed', 45.00, '2026-12-01 10:25:09', '2026-12-01 10:25:33', '2026-12-01 10:25:36', NULL, '2026-12-01 10:25:09'),
(95, 176, 5, 7, 'Completed', 45.00, '2026-12-02 02:48:44', '2026-12-02 03:05:03', '2026-12-02 03:05:05', NULL, '2026-12-02 02:48:44'),
(96, 177, 5, 7, 'Completed', 43.00, '2026-12-02 04:41:00', '2026-12-02 04:44:40', '2026-12-02 04:44:48', NULL, '2026-12-02 04:41:00'),
(97, 178, 5, 7, 'Completed', 55.00, '2026-12-02 05:54:33', '2026-12-02 05:55:02', '2026-12-02 05:55:03', NULL, '2026-12-02 05:54:33'),
(98, 179, 5, 7, 'Completed', 50.00, '2026-12-02 06:51:07', '2026-12-02 06:54:57', '2026-12-02 06:55:00', NULL, '2026-12-02 06:51:07'),
(99, 180, 5, 7, 'Completed', 45.00, '2026-12-02 07:46:00', '2026-12-02 07:46:29', '2026-12-02 07:46:31', NULL, '2026-12-02 07:46:00'),
(100, 181, 5, 7, 'Completed', 45.00, '2026-12-02 08:01:33', '2026-12-02 08:02:58', '2026-12-02 08:03:19', NULL, '2026-12-02 08:01:33'),
(101, 182, 5, 7, 'Completed', 55.00, '2026-12-02 08:38:13', '2026-12-02 08:38:46', '2026-12-02 08:39:43', NULL, '2026-12-02 08:38:13'),
(102, 183, 5, 7, 'Completed', 45.00, '2026-12-02 08:59:30', '2026-12-02 08:59:53', '2026-12-02 09:03:39', NULL, '2026-12-02 08:59:30'),
(103, 184, 5, 7, 'Completed', 45.00, '2026-12-02 09:27:11', '2026-12-02 09:27:29', '2026-12-02 09:32:51', NULL, '2026-12-02 09:27:11'),
(104, 185, 5, 7, 'Completed', 50.00, '2026-12-02 09:46:09', '2026-12-02 09:46:23', '2026-12-02 09:48:40', NULL, '2026-12-02 09:46:09'),
(105, 186, 5, 7, 'Completed', 45.00, '2026-12-02 09:58:06', '2026-12-02 09:58:13', '2026-12-02 09:58:49', NULL, '2026-12-02 09:58:06'),
(106, 187, 5, 7, 'Completed', NULL, '2026-12-02 10:02:20', '2026-12-02 10:02:23', '2026-12-02 10:02:31', NULL, '2026-12-02 10:02:20'),
(107, 188, 5, 7, 'Completed', 45.00, '2026-12-02 10:55:03', '2026-12-02 10:55:06', '2026-12-02 10:55:08', NULL, '2026-12-02 10:55:03'),
(108, 189, 5, 7, 'Completed', 45.00, '2026-12-03 03:16:22', '2026-12-03 03:27:59', '2026-12-03 03:28:20', NULL, '2026-12-03 03:16:22'),
(109, 190, 5, 7, 'Completed', 50.00, '2026-12-03 03:35:11', '2026-12-03 03:35:21', '2026-12-03 03:38:06', NULL, '2026-12-03 03:35:11'),
(110, 191, 5, 7, 'Completed', 55.00, '2026-12-03 04:34:58', '2026-12-03 04:35:07', '2026-12-03 04:39:05', NULL, '2026-12-03 04:34:58'),
(111, 192, 5, 7, 'Completed', 45.00, '2026-12-03 04:58:55', '2026-12-03 04:59:10', '2026-12-03 04:59:42', NULL, '2026-12-03 04:58:55'),
(112, 193, 5, 7, 'Completed', 50.00, '2026-12-03 05:05:52', '2026-12-03 05:05:58', '2026-12-03 05:07:22', NULL, '2026-12-03 05:05:52'),
(113, 194, 5, 7, 'Completed', 45.00, '2026-12-03 05:13:50', '2026-12-03 05:13:58', '2026-12-03 05:17:25', NULL, '2026-12-03 05:13:50'),
(114, 195, 5, 7, 'Completed', 55.00, '2026-12-03 05:29:20', '2026-12-03 05:29:34', '2026-12-03 05:30:14', NULL, '2026-12-03 05:29:20'),
(115, 196, 5, 7, 'Completed', 45.00, '2026-12-03 05:49:25', '2026-12-03 05:49:32', '2026-12-03 05:49:47', NULL, '2026-12-03 05:49:25'),
(116, 197, 5, 7, 'Completed', 55.00, '2026-12-03 07:45:42', '2026-12-03 07:45:56', '2026-12-03 07:47:22', NULL, '2026-12-03 07:45:42'),
(117, 198, 5, 7, 'Completed', 55.00, '2026-12-03 09:23:32', '2026-12-03 09:23:37', '2026-12-03 09:23:59', NULL, '2026-12-03 09:23:32'),
(118, 199, 5, 7, 'Completed', 45.00, '2026-12-04 07:57:27', '2026-12-04 07:58:10', '2026-12-04 07:58:17', NULL, '2026-12-04 07:57:27'),
(119, 200, 5, 7, 'Cancelled', NULL, '2026-12-04 08:22:48', NULL, NULL, '2026-12-04 08:23:56', '2026-12-04 08:22:48'),
(120, 201, 5, 7, 'Cancelled', NULL, '2026-12-04 08:27:29', NULL, NULL, '2026-12-04 08:27:34', '2026-12-04 08:27:29'),
(121, 202, 5, 7, 'Completed', 55.00, '2026-12-04 09:49:47', '2026-12-04 10:01:00', '2026-12-04 10:01:14', NULL, '2026-12-04 09:49:47'),
(122, 203, 5, 7, 'Completed', 55.00, '2026-12-05 03:35:38', '2026-12-05 03:35:41', '2026-12-05 03:35:43', NULL, '2026-12-05 03:35:38'),
(123, 204, 5, 7, 'Completed', 55.00, '2026-12-05 03:45:22', '2026-12-05 03:45:24', '2026-12-05 03:45:26', NULL, '2026-12-05 03:45:22'),
(124, 205, 5, 7, 'Completed', 56.00, '2026-12-05 04:24:30', '2026-12-05 04:24:33', '2026-12-05 04:24:37', NULL, '2026-12-05 04:24:30'),
(125, 206, 5, 7, 'Completed', 55.00, '2026-12-05 04:46:21', '2026-12-05 04:46:27', '2026-12-05 04:46:29', NULL, '2026-12-05 04:46:21'),
(126, 207, 5, 7, 'Completed', 55.00, '2026-12-05 04:50:39', '2026-12-05 04:50:43', '2026-12-05 04:50:45', NULL, '2026-12-05 04:50:39'),
(127, 208, 5, 7, 'Completed', 45.00, '2026-12-05 05:04:24', '2026-12-05 05:04:27', '2026-12-05 05:04:31', NULL, '2026-12-05 05:04:24'),
(128, 209, 5, 7, 'Completed', 45.00, '2026-12-05 05:05:36', '2026-12-05 05:14:49', '2026-12-05 05:14:58', NULL, '2026-12-05 05:05:36'),
(129, 210, 5, 7, 'Completed', 45.00, '2026-12-05 07:19:58', '2026-12-05 07:35:21', '2026-12-05 07:35:28', NULL, '2026-12-05 07:19:58'),
(130, 211, 5, 7, 'Completed', 45.00, '2026-12-05 09:38:08', '2026-12-05 09:38:28', '2026-12-05 09:38:52', NULL, '2026-12-05 09:38:08'),
(131, 212, 5, 7, 'Completed', 45.00, '2026-12-05 09:40:14', '2026-12-05 09:45:16', '2026-12-05 09:45:45', NULL, '2026-12-05 09:40:14'),
(132, 213, 5, 7, 'Completed', 55.00, '2026-12-06 03:26:18', '2026-12-06 03:26:24', '2026-12-06 03:27:33', NULL, '2026-12-06 03:26:18'),
(133, 214, 5, 7, 'Completed', 55.00, '2026-12-06 03:32:58', '2026-12-06 03:35:03', '2026-12-06 03:36:14', NULL, '2026-12-06 03:32:58'),
(134, 215, 5, 7, 'Completed', 66.00, '2026-12-06 03:46:16', '2026-12-06 03:46:28', '2026-12-06 03:48:46', NULL, '2026-12-06 03:46:16'),
(135, 216, 5, 7, 'Completed', 55.00, '2026-12-06 06:12:32', '2026-12-06 06:13:40', '2026-12-06 06:25:22', NULL, '2026-12-06 06:12:32'),
(136, 217, 5, 7, 'Completed', 45.00, '2026-12-06 07:01:35', '2026-12-06 07:01:40', '2026-12-06 07:01:52', NULL, '2026-12-06 07:01:35'),
(137, 218, 5, 7, 'Completed', 55.00, '2026-12-07 02:09:31', '2026-12-07 02:09:37', '2026-12-07 02:09:52', NULL, '2026-12-07 02:09:31'),
(138, 219, 5, 7, 'Completed', 55.00, '2026-12-07 04:05:59', '2026-12-07 04:10:10', '2026-12-07 04:10:12', NULL, '2026-12-07 04:05:59'),
(139, 220, 5, 7, 'Completed', 45.00, '2026-12-07 06:37:40', '2026-12-07 06:42:22', '2026-12-07 06:42:40', NULL, '2026-12-07 06:37:40'),
(140, 221, 5, 7, 'Completed', 55.00, '2026-12-07 09:49:41', '2026-12-07 09:53:56', '2026-12-07 09:54:13', NULL, '2026-12-07 09:49:41'),
(141, 222, 5, 7, 'Completed', 55.00, '2026-12-07 09:59:40', '2026-12-07 10:00:26', '2026-12-07 10:00:45', NULL, '2026-12-07 09:59:40'),
(142, 223, 5, 7, 'Completed', 55.00, '2026-12-07 10:01:05', '2026-12-07 10:01:10', '2026-12-07 10:04:19', NULL, '2026-12-07 10:01:05'),
(143, 224, 5, 7, 'Completed', 55.00, '2026-12-07 10:12:17', '2026-12-07 10:12:48', '2026-12-07 10:13:02', NULL, '2026-12-07 10:12:17'),
(144, 225, 5, 7, 'Completed', 66.00, '2026-12-07 10:25:42', '2026-12-07 10:25:50', '2026-12-07 10:31:29', NULL, '2026-12-07 10:25:42'),
(145, 226, 5, 7, 'Completed', 55.00, '2026-12-07 10:35:20', '2026-12-07 10:35:44', '2026-12-07 10:35:46', NULL, '2026-12-07 10:35:20'),
(146, 227, 5, 7, 'Completed', 55.00, '2026-12-07 10:38:40', '2026-12-07 10:41:11', '2026-12-07 10:41:14', NULL, '2026-12-07 10:38:40'),
(147, 228, 5, 7, 'Completed', 55.00, '2026-12-07 10:44:36', '2026-12-07 10:44:42', '2026-12-07 10:45:01', NULL, '2026-12-07 10:44:36'),
(148, 229, 5, 7, 'Completed', 55.00, '2026-12-08 02:51:56', '2026-12-08 02:52:00', '2026-12-08 02:57:37', NULL, '2026-12-08 02:51:56'),
(149, 230, 5, 7, 'Completed', 55.00, '2026-12-08 02:58:02', '2026-12-08 02:58:07', '2026-12-08 02:58:25', NULL, '2026-12-08 02:58:02'),
(150, 232, 5, 7, 'Completed', 55.00, '2026-12-08 03:10:43', '2026-12-08 03:10:47', '2026-12-08 03:10:55', NULL, '2026-12-08 03:10:43'),
(151, 234, 5, 7, 'Completed', 55.00, '2026-12-08 03:19:35', '2026-12-08 03:19:45', '2026-12-08 03:20:16', NULL, '2026-12-08 03:19:35'),
(152, 235, 5, 7, 'Completed', 55.00, '2026-12-08 04:57:40', '2026-12-08 04:57:46', '2026-12-08 04:57:51', NULL, '2026-12-08 04:57:40'),
(153, 236, 5, 7, 'Completed', 55.00, '2026-12-08 06:40:57', '2026-12-08 06:41:06', '2026-12-08 06:41:15', NULL, '2026-12-08 06:40:57'),
(154, 244, 5, 7, 'Completed', 55.00, '2026-12-08 08:55:04', '2026-12-08 08:55:51', '2026-12-08 08:57:57', NULL, '2026-12-08 08:55:04'),
(155, 245, 5, 7, 'Completed', 55.00, '2026-12-09 03:52:44', '2026-12-09 03:55:42', '2026-12-09 03:57:57', NULL, '2026-12-09 03:52:44'),
(156, 246, 5, 7, 'Completed', 55.00, '2026-12-09 04:04:34', '2026-12-09 04:09:45', '2026-12-09 04:09:51', NULL, '2026-12-09 04:04:34'),
(157, 247, 5, 7, 'Completed', 55.00, '2026-12-09 04:14:29', '2026-12-09 04:20:59', '2026-12-09 04:21:07', NULL, '2026-12-09 04:14:29'),
(158, 248, 5, 7, 'Completed', 55.00, '2026-12-09 04:21:34', '2026-12-09 04:21:54', '2026-12-09 05:21:53', NULL, '2026-12-09 04:21:34'),
(159, 249, 5, 7, 'Completed', 55.00, '2026-12-09 05:23:38', '2026-12-09 05:24:05', '2026-12-09 05:24:16', NULL, '2026-12-09 05:23:38'),
(160, 250, 5, 7, 'Completed', 55.00, '2026-12-09 05:38:56', '2026-12-09 05:38:59', '2026-12-09 05:39:04', NULL, '2026-12-09 05:38:56'),
(161, 253, 5, 7, 'Completed', 45.00, '2026-12-09 07:16:21', '2026-12-09 07:20:16', '2026-12-09 07:20:18', NULL, '2026-12-09 07:16:21'),
(162, 255, 5, 7, 'Completed', 45.00, '2026-12-09 07:27:06', '2026-12-09 07:30:19', '2026-12-09 07:30:22', NULL, '2026-12-09 07:27:06'),
(163, 256, 5, 7, 'Completed', 55.00, '2026-12-09 07:36:13', '2026-12-09 07:41:08', '2026-12-09 07:41:10', NULL, '2026-12-09 07:36:13'),
(164, 258, 5, 7, 'Completed', 55.00, '2026-12-09 07:44:42', '2026-12-09 07:50:28', '2026-12-09 07:50:35', NULL, '2026-12-09 07:44:42'),
(165, 260, 5, 7, 'Completed', 55.00, '2026-12-09 07:59:13', '2026-12-09 08:18:11', '2026-12-09 08:18:14', NULL, '2026-12-09 07:59:13'),
(166, 261, 5, 7, 'Completed', 55.00, '2026-12-09 08:20:35', '2026-12-09 09:05:22', '2026-12-09 09:05:24', NULL, '2026-12-09 08:20:35'),
(167, 262, 5, 7, 'Cancelled', NULL, '2026-12-09 11:01:35', NULL, NULL, '2026-12-09 11:03:25', '2026-12-09 11:01:35'),
(168, 263, 5, 7, 'Completed', 55.00, '2026-12-09 11:04:03', '2026-12-09 11:10:17', '2026-12-09 11:10:25', NULL, '2026-12-09 11:04:03'),
(169, 264, 5, 7, 'Completed', 55.00, '2026-12-10 07:42:32', '2026-12-10 07:42:47', '2026-12-10 07:43:19', NULL, '2026-12-10 07:42:32'),
(170, 265, 5, 7, 'Completed', 55.00, '2026-12-10 08:17:30', '2026-12-10 08:17:38', '2026-12-10 08:17:46', NULL, '2026-12-10 08:17:30'),
(171, 266, 5, 7, 'Completed', 55.00, '2026-12-12 09:00:20', '2026-12-12 09:00:31', '2026-12-12 09:01:35', NULL, '2026-12-12 09:00:20'),
(172, 267, 5, 7, 'Completed', 55.00, '2026-12-12 10:14:43', '2026-12-12 10:15:16', '2026-12-12 10:15:24', NULL, '2026-12-12 10:14:43'),
(173, 268, 5, 7, 'Completed', 55.00, '2026-12-12 10:16:03', '2026-12-12 10:16:12', '2026-12-12 10:18:02', NULL, '2026-12-12 10:16:03'),
(174, 269, 5, 7, 'Completed', 55.00, '2026-12-12 10:33:04', '2026-12-12 10:33:09', '2026-12-12 10:34:48', NULL, '2026-12-12 10:33:04'),
(175, 270, 5, 7, 'Completed', 55.00, '2026-12-12 10:46:03', '2026-12-12 10:46:16', '2026-12-12 11:00:07', NULL, '2026-12-12 10:46:03');

-- --------------------------------------------------------

--
-- Table structure for table `ride_commission_settings`
--

CREATE TABLE `ride_commission_settings` (
  `vehicle_type` varchar(80) NOT NULL,
  `amount` decimal(18,2) NOT NULL DEFAULT 0.00,
  `currency` char(3) NOT NULL DEFAULT 'PHP',
  `updated_by` bigint(20) UNSIGNED DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ride_commission_settings`
--

INSERT INTO `ride_commission_settings` (`vehicle_type`, `amount`, `currency`, `updated_by`, `updated_at`) VALUES
('Car/Taxi', 10.00, 'PHP', 1, '2026-11-04 09:46:36'),
('Helicopter', 0.00, 'PHP', 1, '2026-12-07 04:09:06'),
('Motorcycle', 5.00, 'PHP', 1, '2026-11-04 09:46:36'),
('Tricycle', 0.00, 'PHP', 1, '2026-11-26 05:36:12');

-- --------------------------------------------------------

--
-- Table structure for table `ride_messages`
--

CREATE TABLE `ride_messages` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `ride_id` bigint(20) UNSIGNED NOT NULL,
  `sender_user_id` bigint(20) UNSIGNED NOT NULL,
  `body` varchar(1000) NOT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ride_messages`
--

INSERT INTO `ride_messages` (`id`, `ride_id`, `sender_user_id`, `body`, `photo_path`, `created_at`) VALUES
(1, 15, 5, 'Sir asa naka?', NULL, '2026-11-02 08:14:05'),
(2, 15, 5, 'sir?', NULL, '2026-11-02 08:14:43'),
(3, 18, 7, 'Dong', NULL, '2026-11-02 08:53:31'),
(4, 18, 5, 'Yes yot?', NULL, '2026-11-02 09:26:12'),
(5, 18, 5, '?', NULL, '2026-11-02 09:26:21'),
(6, 18, 5, 'Yot?', NULL, '2026-11-02 09:30:07'),
(8, 19, 7, 'Dong?', NULL, '2026-11-02 10:34:52'),
(9, 19, 5, 'Yes', NULL, '2026-11-02 10:35:00'),
(10, 19, 7, '', 'uploads/messages/bea1bb9be05c0c4b6b8266338fb40efd.jpg', '2026-11-02 10:35:17'),
(11, 20, 7, 'Eyyyy', NULL, '2026-11-04 01:53:04'),
(12, 20, 5, 'yot?', NULL, '2026-11-04 02:51:47'),
(13, 20, 5, 'Doy?', NULL, '2026-11-04 02:52:07'),
(14, 20, 7, 'Gwapo ka?', NULL, '2026-11-04 02:52:37'),
(15, 21, 7, 'Dong?', NULL, '2026-11-04 03:24:18'),
(16, 21, 5, 'Nano man?', NULL, '2026-11-04 03:24:31'),
(17, 21, 7, 'Wala lang', NULL, '2026-11-04 03:25:05'),
(18, 38, 5, 'Sir asa ka?', NULL, '2026-11-06 03:49:40'),
(19, 38, 7, 'Otw na ma\'am', NULL, '2026-11-06 03:49:49'),
(20, 38, 5, '', 'uploads/messages/d2ba656e321c6b34545d01f5cf25f272.jpg', '2026-11-06 03:50:35'),
(21, 72, 7, 'Dong', NULL, '2026-11-17 03:29:23'),
(22, 72, 5, 'ohh', NULL, '2026-11-17 03:29:46'),
(23, 72, 7, 'OTW nako', NULL, '2026-11-17 03:29:53'),
(24, 76, 7, 'Dong?', NULL, '2026-11-20 07:15:37'),
(25, 76, 5, 'Tiyo?', NULL, '2026-11-20 07:15:49'),
(26, 76, 5, '', 'uploads/messages/2fedd7a22c936db0642237fd95307b8d.jpg', '2026-11-20 07:15:58'),
(27, 76, 5, 'Asa naka?', NULL, '2026-11-20 07:16:21');

-- --------------------------------------------------------

--
-- Table structure for table `ride_message_reads`
--

CREATE TABLE `ride_message_reads` (
  `ride_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `last_read_id` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ride_message_reads`
--

INSERT INTO `ride_message_reads` (`ride_id`, `user_id`, `last_read_id`, `updated_at`) VALUES
(18, 5, 6, '2026-11-02 09:30:07'),
(18, 7, 6, '2026-11-02 09:30:08'),
(19, 5, 10, '2026-11-02 10:35:21'),
(19, 7, 10, '2026-11-02 10:35:17'),
(20, 5, 14, '2026-11-04 02:52:44'),
(20, 7, 14, '2026-11-04 02:52:37'),
(21, 5, 16, '2026-11-04 03:24:31'),
(21, 7, 17, '2026-11-04 03:25:05'),
(38, 5, 20, '2026-11-06 03:50:35'),
(38, 7, 20, '2026-11-06 03:50:36'),
(72, 5, 22, '2026-11-17 03:29:46'),
(72, 7, 23, '2026-11-17 03:29:53'),
(76, 5, 27, '2026-11-20 07:16:21'),
(76, 7, 26, '2026-11-20 07:16:03');

-- --------------------------------------------------------

--
-- Table structure for table `ride_ratings`
--

CREATE TABLE `ride_ratings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `ride_id` bigint(20) UNSIGNED NOT NULL,
  `rider_user_id` bigint(20) UNSIGNED NOT NULL,
  `commuter_user_id` bigint(20) UNSIGNED NOT NULL,
  `rating` tinyint(3) UNSIGNED NOT NULL,
  `comment` varchar(280) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ;

--
-- Dumping data for table `ride_ratings`
--

INSERT INTO `ride_ratings` (`id`, `ride_id`, `rider_user_id`, `commuter_user_id`, `rating`, `comment`, `created_at`) VALUES
(1, 66, 7, 5, 4, NULL, '2026-11-13 02:30:13'),
(2, 67, 7, 5, 5, NULL, '2026-11-13 03:00:35'),
(3, 68, 7, 5, 5, NULL, '2026-11-13 06:11:51'),
(4, 69, 7, 5, 5, NULL, '2026-11-13 06:41:13'),
(5, 70, 7, 5, 5, NULL, '2026-11-13 06:59:10'),
(6, 71, 7, 5, 5, NULL, '2026-11-13 07:00:06'),
(7, 72, 7, 5, 5, NULL, '2026-11-17 03:30:48'),
(8, 73, 7, 5, 5, NULL, '2026-11-17 06:23:01'),
(9, 74, 7, 5, 5, NULL, '2026-11-19 02:21:44'),
(10, 75, 7, 5, 5, NULL, '2026-11-19 04:49:40'),
(11, 76, 7, 5, 5, NULL, '2026-11-20 07:41:02'),
(12, 77, 7, 5, 5, NULL, '2026-11-21 03:05:55'),
(13, 78, 7, 5, 5, NULL, '2026-11-24 02:10:33'),
(14, 79, 7, 5, 5, 'Nindot kaayu ni na driver hinay padagan ug friendly pud', '2026-11-24 02:21:00'),
(17, 80, 7, 5, 5, 'Wow sir Marvin', '2026-11-24 05:30:15'),
(18, 81, 7, 5, 5, 'Please', '2026-11-24 05:32:03'),
(19, 82, 7, 5, 5, 'Wews', '2026-11-24 07:34:42'),
(20, 83, 7, 5, 5, 'Ngeee', '2026-11-24 07:47:25'),
(21, 84, 7, 5, 5, 'esfsdf', '2026-11-24 11:14:06'),
(22, 85, 7, 5, 5, 'I love you', '2026-11-26 05:04:35'),
(23, 86, 7, 5, 5, NULL, '2026-11-26 06:42:20'),
(24, 87, 7, 5, 5, NULL, '2026-11-26 06:52:49'),
(25, 88, 7, 5, 5, NULL, '2026-11-26 07:01:38'),
(26, 89, 7, 5, 5, NULL, '2026-11-26 07:05:28'),
(27, 90, 7, 5, 5, NULL, '2026-11-26 07:24:15'),
(28, 91, 7, 5, 5, NULL, '2026-11-26 07:30:54'),
(29, 92, 7, 5, 5, NULL, '2026-12-01 09:30:23'),
(30, 93, 7, 5, 5, NULL, '2026-12-01 09:38:30'),
(31, 94, 7, 5, 5, NULL, '2026-12-01 10:25:46'),
(32, 95, 7, 5, 5, NULL, '2026-12-02 03:05:18'),
(33, 96, 7, 5, 5, NULL, '2026-12-02 04:44:56'),
(34, 97, 7, 5, 5, NULL, '2026-12-02 05:55:11'),
(35, 98, 7, 5, 5, NULL, '2026-12-02 06:55:09'),
(36, 99, 7, 5, 5, NULL, '2026-12-02 07:46:40'),
(37, 100, 7, 5, 5, NULL, '2026-12-02 08:03:29'),
(38, 101, 7, 5, 5, NULL, '2026-12-02 08:39:52'),
(39, 102, 7, 5, 5, NULL, '2026-12-02 09:03:47'),
(40, 103, 7, 5, 5, NULL, '2026-12-02 09:33:02'),
(41, 104, 7, 5, 5, NULL, '2026-12-02 09:48:51'),
(42, 105, 7, 5, 5, NULL, '2026-12-02 09:58:58'),
(43, 107, 7, 5, 5, 'I love you sir Marvin\nTags: Smooth driving', '2026-12-02 10:55:36'),
(44, 108, 7, 5, 5, 'Nindot cya\nTags: Smooth driving', '2026-12-03 03:28:36'),
(45, 109, 7, 5, 5, 'Tags: Friendly', '2026-12-03 03:38:20'),
(46, 110, 7, 5, 5, 'Tags: Knew the way', '2026-12-03 04:39:16'),
(47, 111, 7, 5, 5, 'Tags: Smooth driving', '2026-12-03 04:59:50'),
(48, 112, 7, 5, 5, 'Tags: On time', '2026-12-03 05:07:32'),
(49, 113, 7, 5, 5, 'Tags: On time', '2026-12-03 05:17:34'),
(50, 114, 7, 5, 5, 'Tags: On time', '2026-12-03 05:30:25'),
(51, 115, 7, 5, 5, NULL, '2026-12-03 05:50:05'),
(52, 116, 7, 5, 5, 'Tags: Friendly', '2026-12-03 07:47:31'),
(53, 117, 7, 5, 5, NULL, '2026-12-03 09:24:21'),
(54, 118, 7, 5, 5, 'Tags: Friendly', '2026-12-04 07:58:27'),
(55, 121, 7, 5, 5, 'Tags: On time', '2026-12-04 10:01:23'),
(56, 122, 7, 5, 5, NULL, '2026-12-05 03:45:01'),
(57, 123, 7, 5, 5, 'Tags: On time', '2026-12-05 03:45:35'),
(58, 124, 7, 5, 5, NULL, '2026-12-05 04:25:33'),
(59, 125, 7, 5, 5, NULL, '2026-12-05 04:46:42'),
(60, 126, 7, 5, 5, 'Tags: On time', '2026-12-05 04:50:52'),
(61, 127, 7, 5, 5, NULL, '2026-12-05 05:04:38'),
(62, 128, 7, 5, 5, NULL, '2026-12-05 05:15:10'),
(63, 129, 7, 5, 5, NULL, '2026-12-05 07:35:36'),
(64, 130, 7, 5, 5, 'Tags: On time', '2026-12-05 09:39:01'),
(65, 131, 7, 5, 5, NULL, '2026-12-05 09:45:51'),
(66, 132, 7, 5, 5, NULL, '2026-12-06 03:27:40'),
(67, 133, 7, 5, 5, NULL, '2026-12-06 03:45:31'),
(68, 134, 7, 5, 5, NULL, '2026-12-06 03:48:55'),
(69, 135, 7, 5, 5, NULL, '2026-12-06 06:25:33'),
(70, 136, 7, 5, 5, NULL, '2026-12-06 07:02:03'),
(71, 137, 7, 5, 5, NULL, '2026-12-07 02:10:00'),
(72, 138, 7, 5, 5, NULL, '2026-12-07 04:10:22'),
(73, 139, 7, 5, 5, 'Deedasa', '2026-12-07 06:43:35'),
(74, 140, 7, 5, 5, 'Wews', '2026-12-07 09:54:20'),
(75, 141, 7, 5, 5, NULL, '2026-12-07 10:00:53'),
(76, 142, 7, 5, 5, NULL, '2026-12-07 10:04:26'),
(77, 143, 7, 5, 5, NULL, '2026-12-07 10:13:08'),
(78, 144, 7, 5, 5, NULL, '2026-12-07 10:31:36'),
(79, 145, 7, 5, 5, NULL, '2026-12-07 10:35:53'),
(80, 146, 7, 5, 5, NULL, '2026-12-07 10:41:22'),
(81, 147, 7, 5, 5, NULL, '2026-12-07 10:45:08'),
(82, 148, 7, 5, 5, NULL, '2026-12-08 02:57:44'),
(83, 149, 7, 5, 5, NULL, '2026-12-08 02:58:30'),
(84, 150, 7, 5, 5, NULL, '2026-12-08 03:11:01'),
(85, 151, 7, 5, 5, NULL, '2026-12-08 03:20:21'),
(86, 152, 7, 5, 5, NULL, '2026-12-08 04:57:57'),
(87, 153, 7, 5, 5, NULL, '2026-12-08 06:41:22'),
(88, 154, 7, 5, 5, NULL, '2026-12-08 08:58:02'),
(89, 155, 7, 5, 5, NULL, '2026-12-09 03:58:02'),
(90, 156, 7, 5, 5, NULL, '2026-12-09 04:13:12'),
(91, 157, 7, 5, 5, NULL, '2026-12-09 04:21:15'),
(92, 158, 7, 5, 5, NULL, '2026-12-09 05:21:59'),
(93, 159, 7, 5, 5, NULL, '2026-12-09 05:24:26'),
(94, 160, 7, 5, 5, 'weirdo', '2026-12-09 05:50:59'),
(95, 161, 7, 5, 5, NULL, '2026-12-09 07:20:29'),
(96, 162, 7, 5, 5, 'I love you\nTags: Clean motorcycle', '2026-12-09 07:30:40'),
(97, 163, 7, 5, 5, 'Wews\nTags: Good route', '2026-12-09 07:41:54'),
(98, 164, 7, 5, 5, 'Ah labyou\nTags: Clean motorcycle', '2026-12-09 07:50:51'),
(99, 165, 7, 5, 5, NULL, '2026-12-09 08:18:25'),
(100, 166, 7, 5, 5, NULL, '2026-12-09 09:05:34'),
(101, 167, 7, 5, 5, '55', '2026-12-09 11:03:30'),
(102, 168, 7, 5, 5, 'Tags: Clean motorcycle', '2026-12-09 11:10:34'),
(103, 169, 7, 5, 5, NULL, '2026-12-10 07:43:26'),
(104, 170, 7, 5, 5, NULL, '2026-12-10 08:17:52'),
(105, 171, 7, 5, 5, NULL, '2026-12-12 09:01:47'),
(106, 172, 7, 5, 5, NULL, '2026-12-12 10:15:36'),
(107, 173, 7, 5, 5, NULL, '2026-12-12 10:32:49'),
(108, 174, 7, 5, 5, NULL, '2026-12-12 10:34:57'),
(109, 175, 7, 5, 5, NULL, '2026-12-12 11:00:17');

-- --------------------------------------------------------

--
-- Table structure for table `ride_requests`
--

CREATE TABLE `ride_requests` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `commuter_user_id` bigint(20) UNSIGNED NOT NULL,
  `selected_rider_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `service_area_id` bigint(20) UNSIGNED DEFAULT NULL,
  `pickup_latitude` decimal(10,7) NOT NULL,
  `pickup_longitude` decimal(10,7) NOT NULL,
  `pickup_label` varchar(255) DEFAULT NULL,
  `destination_latitude` decimal(10,7) NOT NULL,
  `destination_longitude` decimal(10,7) NOT NULL,
  `destination_label` varchar(255) DEFAULT NULL,
  `status` enum('Requested','Scheduled','Accepted','Completed','Cancelled','Rejected','Expired') NOT NULL DEFAULT 'Requested',
  `idempotency_key` varchar(100) DEFAULT NULL,
  `scheduled_pickup_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `expires_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ride_requests`
--

INSERT INTO `ride_requests` (`id`, `commuter_user_id`, `selected_rider_user_id`, `service_area_id`, `pickup_latitude`, `pickup_longitude`, `pickup_label`, `destination_latitude`, `destination_longitude`, `destination_label`, `status`, `idempotency_key`, `scheduled_pickup_at`, `created_at`, `expires_at`) VALUES
(28, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3161674, 123.9058619, 'Cebu Business Park, Cebu City, Central Visayas', 'Completed', 'rr-5-1793607202351-1', NULL, '2026-11-02 08:13:22', '2026-11-02 08:43:22'),
(29, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3161674, 123.9058619, 'Cebu Business Park, Cebu City, Central Visayas', 'Completed', 'rr-5-1793609366550-1', NULL, '2026-11-02 08:49:26', '2026-11-02 09:19:26'),
(30, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3161674, 123.9058619, 'Cebu Business Park, Cebu City, Central Visayas', 'Completed', 'rr-5-1793609391796-2', NULL, '2026-11-02 08:49:51', '2026-11-02 09:19:51'),
(32, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1793609598880-4', NULL, '2026-11-02 08:53:18', '2026-11-02 09:23:18'),
(33, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3114508, 123.9210223, 'North Bus Terminal, Cebu City, Central Visayas', 'Completed', 'rr-5-1793615679878-1', NULL, '2026-11-02 10:34:39', '2026-11-02 11:04:39'),
(34, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3155962, 123.8847113, 'Jollibee Banawa, Cebu City, Central Visayas', 'Expired', 'rr-5-1793689040459-1', NULL, '2026-11-03 06:57:20', '2026-11-03 07:27:20'),
(35, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1793757170823-1', NULL, '2026-11-04 01:52:50', '2026-11-04 02:22:50'),
(36, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3223076, 123.9049404, 'Cabantan, Cebu City, Central Visayas', 'Completed', 'rr-5-1793762635503-1', NULL, '2026-11-04 03:23:55', '2026-11-04 03:53:55'),
(38, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Rejected', 'rr-5-1793766770485-1', NULL, '2026-11-04 04:32:50', '2026-11-04 05:02:50'),
(39, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3117223, 123.9199943, 'SM City Cebu Expansion Area, Cebu City, Central Visayas', 'Completed', 'rr-5-1793767581746-1', NULL, '2026-11-04 04:46:21', '2026-11-04 05:16:21'),
(40, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1793774613903-1', NULL, '2026-11-04 06:43:33', '2026-11-04 07:13:33'),
(41, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.2973711, 123.9001072, 'Colon Street, Cebu City, Central Visayas', 'Completed', 'rr-5-1793776065420-1', NULL, '2026-11-04 07:07:45', '2026-11-04 07:37:45'),
(42, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Cancelled', 'rr-5-1793776728902-1', NULL, '2026-11-04 07:18:48', '2026-11-04 07:48:48'),
(45, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1793781202429-1', NULL, '2026-11-04 08:33:22', '2026-11-04 09:03:22'),
(49, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1793854217933-1', NULL, '2026-11-05 04:50:17', '2026-11-05 05:20:17'),
(54, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1793868708110-1', NULL, '2026-11-05 08:51:48', '2026-11-05 09:21:48'),
(56, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1793936861264-1', NULL, '2026-11-06 03:47:41', '2026-11-06 04:17:41'),
(57, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3400420, 123.9225247, 'House Of IT, Mandaue, Central Visayas', 'Completed', 'rr-5-1793936958985-2', NULL, '2026-11-06 03:49:18', '2026-11-06 04:19:18'),
(58, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1793941321669-1', NULL, '2026-11-06 05:02:01', '2026-11-06 05:32:01'),
(59, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1793953597118-1', NULL, '2026-11-06 08:26:37', '2026-11-06 08:56:37'),
(60, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3309342, 123.8981322, 'Lahug, Cebu City, Central Visayas', 'Completed', 'rr-5-1793953679974-2', NULL, '2026-11-06 08:28:00', '2026-11-06 08:58:00'),
(61, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3309342, 123.8981322, 'Lahug, Cebu City, Central Visayas', 'Completed', 'rr-5-1793953725358-3', NULL, '2026-11-06 08:28:45', '2026-11-06 08:58:45'),
(62, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3309342, 123.8981322, 'Lahug, Cebu City, Central Visayas', 'Rejected', 'rr-5-1793956185396-1', NULL, '2026-11-06 09:09:45', '2026-11-06 09:39:45'),
(63, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3309342, 123.8981322, 'Lahug, Cebu City, Central Visayas', 'Completed', 'rr-5-1793956216809-1', NULL, '2026-11-06 09:10:16', '2026-11-06 09:40:16'),
(69, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3223076, 123.9049404, 'Cabantan, Cebu City, Central Visayas', 'Rejected', 'rr-5-1794035819350000-34db19078de1316-1', NULL, '2026-11-07 07:16:59', '2026-11-07 07:46:59'),
(70, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3223076, 123.9049404, 'Cabantan, Cebu City, Central Visayas', 'Rejected', 'rr-5-1794035835550000-2a0cbab42e8f51d3-2', NULL, '2026-11-07 07:17:15', '2026-11-07 07:47:15'),
(71, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794035872513000-2953a88a34b245af-1', NULL, '2026-11-07 07:17:52', '2026-11-07 07:47:52'),
(72, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.2980676, 123.8958604, 'Elizabeth Mall, Cebu City, Central Visayas', 'Completed', 'rr-5-1794036187009000-29da9aa4258a0267-1', NULL, '2026-11-07 07:23:07', '2026-11-07 07:53:07'),
(73, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3396500, 123.9105413, 'Gaisano Country Mall, Cebu City, Central Visayas', 'Completed', 'rr-5-1794036684141000-11878b4312f3dcbd-2', NULL, '2026-11-07 07:31:24', '2026-11-07 08:01:24'),
(74, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794037524289000-3e63a2f818da9071-1', NULL, '2026-11-07 07:45:24', '2026-11-07 08:15:24'),
(75, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794037691497000-60541662b9fde4f-1', NULL, '2026-11-07 07:48:11', '2026-11-07 08:18:11'),
(76, 5, 7, NULL, 10.3110640, 123.8920400, 'Current location', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794039486123000-76db15a39eb1085-1', NULL, '2026-11-07 08:18:06', '2026-11-07 08:48:06'),
(77, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794039843804000-1317254328ba2386-1', NULL, '2026-11-07 08:24:03', '2026-11-07 08:54:03'),
(78, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794219823865000-35511b3dd341ba-1', NULL, '2026-11-09 10:23:44', '2026-11-09 10:53:44'),
(79, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794278167225000-3dfde60539f9eba7-1', NULL, '2026-11-10 02:36:07', '2026-11-10 03:06:07'),
(80, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3140990, 123.9069736, 'Hippodromo Barangay Council, Cebu City, Central Visayas', 'Completed', 'rr-5-1794278281572000-3113869b2a8f2452-2', NULL, '2026-11-10 02:38:01', '2026-11-10 03:08:01'),
(81, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3357102, 123.9344709, 'SM City JMall, Mandaue, Central Visayas', 'Completed', 'rr-5-1794278364845000-1897349220fcc4ff-3', NULL, '2026-11-10 02:39:25', '2026-11-10 03:09:25'),
(82, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3314722, 123.9062818, 'Cebu IT Park Transport Terminal, Cebu City, Central Visayas', 'Completed', 'rr-5-1794278478606000-deeff63245b09c7-1', NULL, '2026-11-10 02:41:18', '2026-11-10 03:11:18'),
(83, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794278554555000-27793e7a3266e2bb-2', NULL, '2026-11-10 02:42:34', '2026-11-10 03:12:34'),
(84, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794368769463000-3af065033506e319-1', NULL, '2026-11-11 03:46:09', '2026-11-11 04:16:09'),
(85, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794452467558000-1312635ceaed2a4-1', NULL, '2026-11-12 03:01:07', '2026-11-12 03:31:07'),
(86, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794452731656000-366c6a15197f189b-2', NULL, '2026-11-12 03:05:31', '2026-11-12 03:35:31'),
(87, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794468038688000-1c2b946a1d2353fa-1', NULL, '2026-11-12 07:20:39', '2026-11-12 07:50:39'),
(96, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794468625473000-d10e08f1797076c-9', NULL, '2026-11-12 07:30:25', '2026-11-12 08:00:25'),
(105, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Rejected', 'rr-5-1794470546369000-bbfd6701669f270-1', NULL, '2026-11-12 08:02:26', '2026-11-12 08:32:26'),
(112, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3147707, 123.8913978, 'Capitol, Cebu City, Central Visayas', 'Completed', 'rr-5-1794471415419000-28b6c909c9e817-1', NULL, '2026-11-12 08:16:55', '2026-11-12 08:46:55'),
(113, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3161674, 123.9058619, 'Cebu Business Park, Cebu City, Central Visayas', 'Completed', 'rr-5-1794472256345000-36d27306329ea65d-1', NULL, '2026-11-12 08:30:56', '2026-11-12 09:00:56'),
(114, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3147707, 123.8913978, 'Capitol, Cebu City, Central Visayas', 'Completed', 'rr-5-1794476381379000-1b8081a3c40694c-1', NULL, '2026-11-12 09:39:41', '2026-11-12 10:09:41'),
(115, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794481481217000-36c1834f2666af32-1', NULL, '2026-11-12 11:04:41', '2026-11-12 11:34:41'),
(116, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794536613077000-16d4ba5b1ef077ba-1', NULL, '2026-11-13 02:23:33', '2026-11-13 02:53:33'),
(117, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794538760065000-25adf74e2fb0dbc8-1', NULL, '2026-11-13 02:59:20', '2026-11-13 03:29:20'),
(122, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3147707, 123.8913978, 'Capitol, Cebu City, Central Visayas', 'Completed', 'rr-5-1794550220045000-3812acb41aae8699-1', NULL, '2026-11-13 06:10:20', '2026-11-13 06:40:20'),
(123, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794551988647000-3ad409e33a7194ec-1', NULL, '2026-11-13 06:39:48', '2026-11-13 07:09:48'),
(124, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794553115543000-147c63311388b089-1', NULL, '2026-11-13 06:58:35', '2026-11-13 07:28:35'),
(125, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794553170684000-1a380e43c68cf1c-2', NULL, '2026-11-13 06:59:30', '2026-11-13 07:29:30'),
(126, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Cancelled', 'rr-5-1794826087054000-29df249635ca2208-1', NULL, '2026-11-16 10:48:07', '2026-11-16 11:18:07'),
(127, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794886107259000-8ea18321e659727-1', NULL, '2026-11-17 03:28:27', '2026-11-17 03:58:27'),
(128, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1794896501808000-264692651f08e022-1', NULL, '2026-11-17 06:21:41', '2026-11-17 06:51:41'),
(131, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Expired', 'rr-5-1794993847121000-1ffdc040189403421de5015ff1396df-1', NULL, '2026-11-18 09:24:07', '2026-11-18 09:24:37'),
(132, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3085142, 123.8938520, 'Metrobank, Cebu City, Central Visayas', 'Expired', 'rr-5-1795053046086000-b3cc4122ddc2a862eb7d2ca146b293e-1', NULL, '2026-11-19 01:50:46', '2026-11-19 01:51:16'),
(133, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1795054748758000-354f69a5101890a53745497a3c2ecb0-1', NULL, '2026-11-19 02:19:08', '2026-11-19 02:19:38'),
(134, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1795063710632000-1be5813317b0b87313580d461123be16-1', NULL, '2026-11-19 04:48:30', '2026-11-19 04:49:00'),
(135, 5, 7, NULL, 10.3110640, 123.8920400, 'J. Llorente Street, Cebu City, Central Visayas', 10.3223066, 123.9053880, 'P. Cabantan Street, Cebu City, Central Visayas', 'Cancelled', 'rr-5-1795071286764000-1ce2dd2a1523fe0e36d8b93f2eab11c-1', NULL, '2026-11-19 06:54:46', '2026-11-19 06:55:16'),
(136, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Expired', 'rr-5-1795143500089000-32c9ae0fd089916f81941d17736ecd-1', NULL, '2026-11-20 02:58:20', '2026-11-20 02:58:50'),
(137, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3117223, 123.9199943, 'SM City Cebu Expansion Area, Cebu City, Central Visayas', 'Completed', 'rr-5-1795158905269000-381a32de37fad431341beae31852881c-1', NULL, '2026-11-20 07:15:05', '2026-11-20 07:15:35'),
(150, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Cancelled', 'rr-5-1795230241852000-1cc470232776aaf11767c0871d3b849f-1', NULL, '2026-11-21 03:04:02', '2026-11-21 03:04:32'),
(151, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3211622, 123.9117068, 'P. Cabantan Street, Cebu City, Central Visayas', 'Completed', 'rr-5-1795230288200000-28b1b94e11c5bd6b30a08005d9a8973-2', NULL, '2026-11-21 03:04:48', '2026-11-21 03:05:18'),
(152, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Expired', 'rr-5-1795331417899000-50048a2a45ae22a34cdad34165548-1', NULL, '2026-11-22 07:10:18', '2026-11-22 07:10:48'),
(153, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Expired', 'rr-5-1795332514909000-27f487a13a729970d72c0df27455392-1', NULL, '2026-11-22 07:28:35', '2026-11-22 07:29:05'),
(154, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1795485611425000-297eb4273f08151d3317ce941ab85c06-1', NULL, '2026-11-24 02:00:11', '2026-11-24 02:00:41'),
(155, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3085142, 123.8938520, 'Metrobank, Cebu City, Central Visayas', 'Expired', 'rr-5-1795486318839000-3984c3c92ea1578581889732b2ff70-1', NULL, '2026-11-24 02:11:59', '2026-11-24 02:12:29'),
(156, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3085142, 123.8938520, 'Metrobank, Cebu City, Central Visayas', 'Expired', 'rr-5-1795486335501000-38d0edff3d9f10b5d7c7ab368f25b1-1', NULL, '2026-11-24 02:12:15', '2026-11-24 02:12:45'),
(157, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1795486807112000-f543c5148ae20c1b1407583b3c24b3-1', NULL, '2026-11-24 02:20:07', '2026-11-24 02:20:37'),
(158, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3197499, 123.9089662, 'P. Cabantan Street, Cebu City, Central Visayas', 'Completed', 'rr-5-1795498156194000-201c85b92e7c14a616f23de713aaaca-1', NULL, '2026-11-24 05:29:16', '2026-11-24 05:29:46'),
(159, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3197499, 123.9089662, 'P. Cabantan Street, Cebu City, Central Visayas', 'Completed', 'rr-5-1795498251236000-cf9a16e364362692948538030ba529a-2', NULL, '2026-11-24 05:30:51', '2026-11-24 05:31:21'),
(160, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3197499, 123.9089662, 'P. Cabantan Street, Cebu City, Central Visayas', 'Expired', 'rr-5-1795498262176000-17e42540179673a218a0f0e22ac2f5e6-3', NULL, '2026-11-24 05:31:02', '2026-11-24 05:31:32'),
(161, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3096109, 123.8923968, 'Fuente, Cebu City, Central Visayas', 'Expired', 'rr-5-1795500738143000-256387b22d184503de790f42a48911d-1', NULL, '2026-11-24 06:12:18', '2026-11-24 06:12:48'),
(162, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3096109, 123.8923968, 'Fuente, Cebu City, Central Visayas', 'Completed', 'rr-5-1795500775350000-2df5ddb634244a671b03a3fb250d2075-2', NULL, '2026-11-24 06:12:55', '2026-11-24 06:13:25'),
(163, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3197499, 123.9089662, 'P. Cabantan Street, Cebu City, Central Visayas', 'Completed', 'rr-5-1795505840549000-1639ecff1c625d7d3a95b70b1a1b96ba-1', NULL, '2026-11-24 07:37:20', '2026-11-24 07:37:50'),
(164, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3197499, 123.9089662, 'P. Cabantan Street, Cebu City, Central Visayas', 'Completed', 'rr-5-1795518770761000-2cdc07091ea6c8a830251833d37a582-1', NULL, '2026-11-24 11:12:51', '2026-11-24 11:13:21'),
(165, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3197499, 123.9089662, 'P. Cabantan Street, Cebu City, Central Visayas', 'Completed', 'rr-5-1795669433522000-23b73ce8122aa6593b68fa2b36cdc4c3-1', NULL, '2026-11-26 05:03:53', '2026-11-26 05:04:23'),
(166, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1795675162101000-1f47be3cc8feaa278548f7323106c8-2', NULL, '2026-11-26 06:39:22', '2026-11-26 06:39:52'),
(167, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1795675736317000-14d27e7d167d5d45145e691111bbba-1', NULL, '2026-11-26 06:48:56', '2026-11-26 06:49:26'),
(168, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1795676455598000-39231efdaac65c31066ae2e59466ae-1', NULL, '2026-11-26 07:00:55', '2026-11-26 07:01:25'),
(169, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3117223, 123.9199943, 'SM City Cebu Expansion Area, Mabolo, Cebu City', 'Completed', 'rr-5-1795676661436000-e10ba135f0eac8cf4396716905f4d-1', NULL, '2026-11-26 07:04:21', '2026-11-26 07:04:51'),
(170, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Rejected', 'rr-5-1795677291473000-24562e68bbd11f3329a2e689edf6f0-1', NULL, '2026-11-26 07:14:51', '2026-11-26 07:15:21'),
(171, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1795677823048000-26da48d72fa384c29c80e293e54997f-1', NULL, '2026-11-26 07:23:43', '2026-11-26 07:24:13'),
(172, 5, 7, NULL, 10.3111210, 123.8921040, 'J. Llorente Street, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1795678146351000-18dda2016f5d0d3343a600133564dd4-1', NULL, '2026-11-26 07:29:06', '2026-11-26 07:29:36'),
(173, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796116429572000-3fbdd0c421c9ca613915034c75c9b1a-1', NULL, '2026-12-01 09:13:49', '2026-12-01 09:14:19'),
(174, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796117582613000-133398e11d8528d681cc91f3c585a-1', NULL, '2026-12-01 09:33:02', '2026-12-01 09:33:32'),
(175, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796120702988000-2f19b2a0330563bf2cbad24531313ec3-1', NULL, '2026-12-01 10:25:03', '2026-12-01 10:25:33'),
(176, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796179719565000-27acd0743fb1ea663d8e2a42144d3c98-1', NULL, '2026-12-02 02:48:39', '2026-12-02 02:49:09'),
(177, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796186457080000-38cc8be42b5438aa37f255c46fae2b2-1', NULL, '2026-12-02 04:40:57', '2026-12-02 04:41:27'),
(178, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796190870233000-ad67b8fb154a841544aa5765d1092-1', NULL, '2026-12-02 05:54:30', '2026-12-02 05:55:00'),
(179, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796194263972000-2aa9d41a155df26d224d411c392a076f-1', NULL, '2026-12-02 06:51:04', '2026-12-02 06:51:34'),
(180, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796197554623000-2ca5906e15ccaebe24bca0e32a37423c-1', NULL, '2026-12-02 07:45:54', '2026-12-02 07:46:24'),
(181, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796198486789000-2b544d15334b949d3b46ef573ddd134f-1', NULL, '2026-12-02 08:01:27', '2026-12-02 08:01:57'),
(182, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796200687994000-257684563a2e7d0f355c6d7d3fe38d23-1', NULL, '2026-12-02 08:38:08', '2026-12-02 08:38:38'),
(183, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796201965652000-1348c93b3a8aaab632d1b8ac3b47b9a0-1', NULL, '2026-12-02 08:59:25', '2026-12-02 08:59:55'),
(184, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796203627256000-1329525a2a8b718e26b0654b304dad4b-1', NULL, '2026-12-02 09:27:07', '2026-12-02 09:27:37'),
(185, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796204763264000-2df69a36272f0abf3ef85b9d1483932c-1', NULL, '2026-12-02 09:46:03', '2026-12-02 09:46:33'),
(186, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796205482585000-34fc0f293af6893e2db486903bc72cf8-1', NULL, '2026-12-02 09:58:02', '2026-12-02 09:58:32'),
(187, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796205736681000-2e3af06716e2eff02b3532d233cf0c92-2', NULL, '2026-12-02 10:02:16', '2026-12-02 10:02:46'),
(188, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796208899156000-3aef0c9b1c0b849237ba122a16dce2ed-1', NULL, '2026-12-02 10:54:59', '2026-12-02 10:55:29'),
(189, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796267778436000-9aef158abd4a972f377ba41210baf8-1', NULL, '2026-12-03 03:16:18', '2026-12-03 03:16:48'),
(190, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796268907821000-423a4a2a9564071f38ba1923b546f6-1', NULL, '2026-12-03 03:35:07', '2026-12-03 03:35:37'),
(191, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796272494325000-128358a220c2ebe8e7f87e535f9b4bb-1', NULL, '2026-12-03 04:34:54', '2026-12-03 04:35:24'),
(192, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796273929918000-3dc2818c24d422c4334d454118ab7690-1', NULL, '2026-12-03 04:58:50', '2026-12-03 04:59:20'),
(193, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796274349292000-4921fd39de3f6d2e7df26b326716e4-1', NULL, '2026-12-03 05:05:49', '2026-12-03 05:06:19'),
(194, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796274825742000-2caca75d1e22edce6e6897930871a82-1', NULL, '2026-12-03 05:13:46', '2026-12-03 05:14:16'),
(195, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796275757336000-2665a7521be670551c9d64543b8800cf-1', NULL, '2026-12-03 05:29:17', '2026-12-03 05:29:47'),
(196, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796276962040000-b6952a7342f08c33029de02275cc5-1', NULL, '2026-12-03 05:49:22', '2026-12-03 05:49:52'),
(197, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796283934645000-13e424082fd6396e354f3d4f7b399da-1', NULL, '2026-12-03 07:45:34', '2026-12-03 07:46:04'),
(198, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796289806964000-b3c7caa3ce3b9da24908aca1b4031a0-1', NULL, '2026-12-03 09:23:27', '2026-12-03 09:23:57'),
(199, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796371041032000-176dcdd12616cecd36a157737ffc5b2-1', '2026-12-05 09:00:00', '2026-12-04 07:57:21', NULL),
(200, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Cancelled', 'rr-5-1796372563031000-3d17adb81c470bd21cb9e9e3e709665-1', '2026-12-04 09:25:00', '2026-12-04 08:22:43', NULL),
(201, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Cancelled', 'rr-5-1796372844888000-2a0f81a54d38c6730aef9e8218fb4f2-1', '2026-12-04 09:30:00', '2026-12-04 08:27:25', NULL),
(202, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796377783660000-378f54d11709de722a57e10536cf3d5b-1', '2026-12-04 10:00:00', '2026-12-04 09:49:43', NULL),
(203, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796441736081000-bd2b36a7ea1a53343c0eea1e6a3e6d-1', NULL, '2026-12-05 03:35:36', '2026-12-05 03:36:06'),
(204, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796442319483000-3e77d8073603a803223d4206ed4edee-1', NULL, '2026-12-05 03:45:19', '2026-12-05 03:45:49'),
(205, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796444664152000-31d5eb362a3d9c803cf785412e8cc9a9-1', NULL, '2026-12-05 04:24:24', '2026-12-05 04:24:54'),
(206, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796445978636000-2613ac48276a6eca13cf17c216c660a6-1', NULL, '2026-12-05 04:46:18', '2026-12-05 04:46:48'),
(207, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796446237252000-2b3bd4f613839eeb2c1589181a370a73-1', NULL, '2026-12-05 04:50:37', '2026-12-05 04:51:07'),
(208, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796447060675000-3796b282324097b3302790e41a84bd8f-1', NULL, '2026-12-05 05:04:20', '2026-12-05 05:04:50'),
(209, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796447130573000-9c3e78139735a6d65a4fd3dde9e77-2', '2026-12-05 05:10:00', '2026-12-05 05:05:30', NULL),
(210, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796455189296000-bc4871312d9f3921e14f11832ebd34f-1', '2026-12-05 07:25:00', '2026-12-05 07:19:49', NULL),
(211, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796463482496000-36a79ff224436ab813de8bbd1ade22b9-1', NULL, '2026-12-05 09:38:02', '2026-12-05 09:38:32'),
(212, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3197499, 123.9089662, 'P. Cabantan Street, Cebu City, Central Visayas', 'Completed', 'rr-5-1796463590744000-192c59013ea71acd2afff7d787a73af-2', '2026-12-05 09:45:00', '2026-12-05 09:39:51', NULL),
(213, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796527571198000-1930d7a5247da811f3145902aeadf22-1', NULL, '2026-12-06 03:26:11', '2026-12-06 03:26:41'),
(214, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796527971585000-240847ed2b8b7c44f401ecc91213cd-1', NULL, '2026-12-06 03:32:51', '2026-12-06 03:33:21'),
(215, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796528773480000-995ac83ee896a7e37ec8e29c8f2ed-1', NULL, '2026-12-06 03:46:13', '2026-12-06 03:46:43'),
(216, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796537544529000-8d2db611da6802414c77aa635811ab3-1', NULL, '2026-12-06 06:12:24', '2026-12-06 06:12:54'),
(217, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796540491861000-29da510a309b76793dc0a8381cdd502b-1', NULL, '2026-12-06 07:01:32', '2026-12-06 07:02:02'),
(218, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3117223, 123.9199943, 'SM City Cebu Expansion Area, Cebu City, Central Visayas', 'Completed', 'rr-5-1796609365409000-1842e26fab8c97011da7393464262e-1', NULL, '2026-12-07 02:09:25', '2026-12-07 02:09:55'),
(219, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3223076, 123.9049404, 'Cabantan, Cebu City, Central Visayas', 'Completed', 'rr-5-1796616353087000-fda063b38d5cec95e3f2d53ff56761-1', '2026-12-07 04:10:00', '2026-12-07 04:05:53', NULL),
(220, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796625456477000-88fe15c3b0393522f0b5f93a1503b1-1', '2026-12-07 06:40:00', '2026-12-07 06:37:36', NULL),
(221, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796636977730000-2f74d781283187daa5263854995de4-1', NULL, '2026-12-07 09:49:37', '2026-12-07 09:50:07'),
(222, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796637575762000-183068d43eefc46821424b43f3b1e42-1', NULL, '2026-12-07 09:59:35', '2026-12-07 10:00:05'),
(223, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3309342, 123.8981322, 'Lahug, Cebu City, Central Visayas', 'Completed', 'rr-5-1796637662042000-373d203f29d06d7624b7fa792cac1b8d-2', NULL, '2026-12-07 10:01:02', '2026-12-07 10:01:32'),
(224, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796638333852000-cfd94972b9515dc7f652cc2a5aa29b-1', NULL, '2026-12-07 10:12:14', '2026-12-07 10:12:44'),
(225, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796639135802000-28651cb8e8319b611ca696e1b20b65c-1', NULL, '2026-12-07 10:25:35', '2026-12-07 10:26:05'),
(226, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796639717109000-1fde61d7183792ad113801013e6b2736-1', NULL, '2026-12-07 10:35:17', '2026-12-07 10:35:47'),
(227, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796639917382000-2a177cc0121a7d8c2044e85514db959e-1', NULL, '2026-12-07 10:38:37', '2026-12-07 10:39:07'),
(228, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796640268891000-2583e3f7f1317a375118011382ee0-1', NULL, '2026-12-07 10:44:29', '2026-12-07 10:44:59'),
(229, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796698311606000-25a5bc5a5f742a0368ec79236b6e795-1', NULL, '2026-12-08 02:51:51', '2026-12-08 02:52:21'),
(230, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3140990, 123.9069736, 'Hippodromo Barangay Council, Cebu City, Central Visayas', 'Completed', 'rr-5-1796698678877000-168ce0d0c28b02e2d92e5981e3b8f44-1', NULL, '2026-12-08 02:57:59', '2026-12-08 02:58:29'),
(231, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Rejected', 'rr-5-1796698724321000-2055fbc2bee558b2ef00dc236e33487-2', NULL, '2026-12-08 02:58:44', '2026-12-08 02:59:14'),
(232, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796699416424000-226a16fc18f494a953cbd11dd89c1c-1', NULL, '2026-12-08 03:10:16', '2026-12-08 03:10:46'),
(233, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Rejected', 'rr-5-1796699845770000-2837e3ac1c9384697d7da723d0880a6-1', NULL, '2026-12-08 03:17:26', '2026-12-08 03:17:56'),
(234, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796699956557000-260468d28a49deea15d4d21e6ef1db-5', NULL, '2026-12-08 03:19:16', '2026-12-08 03:19:46'),
(235, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796705850378000-1e6612193e22cc6137ba0d5f2f18dfba-1', NULL, '2026-12-08 04:57:30', '2026-12-08 04:58:00'),
(236, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796712031467000-3353c46996b54b7153db68c194d9437-1', NULL, '2026-12-08 06:40:31', '2026-12-08 06:41:01'),
(237, 5, 7, NULL, 10.3096109, 123.8923968, 'Fuente, Cebu City, Central Visayas', 10.3147707, 123.8913978, 'Capitol, Cebu City, Central Visayas', 'Rejected', 'rr-5-1796713595315000-13244364e3b3f6a32e1283c9e43565-1', NULL, '2026-12-08 07:06:35', '2026-12-08 07:07:05'),
(238, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Rejected', 'rr-5-1796714496186000-2741743d42b93c9955288e2f38c3ba-1', NULL, '2026-12-08 07:21:36', '2026-12-08 07:22:06'),
(239, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Rejected', 'rr-5-1796715140404000-6dd9ce1c5a09262e914ad13259b1-1', NULL, '2026-12-08 07:32:20', '2026-12-08 07:32:50'),
(240, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Cancelled', 'rr-5-1796716371905000-33dd1362368f57ce260fe25d3990b3f0-1', '2026-12-08 07:55:00', '2026-12-08 07:52:52', NULL),
(241, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Expired', 'rr-5-1796716431732000-252b702b1b4adf48442c44b8ce3edc-2', NULL, '2026-12-08 07:53:51', '2026-12-08 07:54:21'),
(242, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Rejected', 'rr-5-1796717372418000-1dec0b3a580f2833f0a240f215547fb-1', NULL, '2026-12-08 08:09:32', '2026-12-08 08:10:02'),
(243, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Rejected', 'rr-5-1796719483775000-92674f638b5c46813f672c62a672924-1', NULL, '2026-12-08 08:44:44', '2026-12-08 08:45:14'),
(244, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796720097882000-35dc692710473eda3fccffc718c781b9-1', NULL, '2026-12-08 08:54:58', '2026-12-08 08:55:28'),
(245, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796788357190000-19641ccd29ee4eba1816a3021c864ab6-1', NULL, '2026-12-09 03:52:37', '2026-12-09 03:53:07'),
(246, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796789069730000-37c010481780cc54ad55c6e107aba20-1', NULL, '2026-12-09 04:04:29', '2026-12-09 04:04:59'),
(247, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796789664665000-3584263b1781d8b42904403a20d80740-1', NULL, '2026-12-09 04:14:24', '2026-12-09 04:14:54'),
(248, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796790090140000-3c7ef0b13c2a218132e65c76151e61c1-1', NULL, '2026-12-09 04:21:30', '2026-12-09 04:22:00'),
(249, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796793806969000-a5b8eb515781cfb11838e9729bc37ee-1', NULL, '2026-12-09 05:23:27', '2026-12-09 05:23:57'),
(250, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796794731720000-1bc5b8c43d60e16c69f1d7916c0e5b4-1', NULL, '2026-12-09 05:38:52', '2026-12-09 05:39:22'),
(251, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Expired', 'rr-5-1796798709417000-12b811171889abd98c5b9b110186da9-1', NULL, '2026-12-09 06:45:09', '2026-12-09 06:45:39'),
(252, 33, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Rejected', 'rr-33-1796799437412000-365cbf3b2c8f71f1396530bd23a8e194-1', NULL, '2026-12-09 06:57:17', '2026-12-09 06:57:47'),
(253, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796800569593000-1f1cb8b42123df0739d084b3301987a2-1', '2026-12-09 07:20:00', '2026-12-09 07:16:09', NULL),
(254, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Cancelled', 'rr-5-1796801188849000-2a70019c6bde03b22f0098a2510f4d6-1', NULL, '2026-12-09 07:26:29', '2026-12-09 07:26:59'),
(255, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796801211103000-333c370019aaeb56102046d414fa18c9-2', '2026-12-09 07:30:00', '2026-12-09 07:26:51', NULL),
(256, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796801765571000-35ba31763ea5742e2f9f806a13d786a7-1', '2026-12-09 07:40:00', '2026-12-09 07:36:05', NULL),
(257, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Cancelled', 'rr-5-1796802251149000-f73e81b1016835f197c13969421623-1', NULL, '2026-12-09 07:44:11', '2026-12-09 07:44:41'),
(258, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796802275764000-1dbc8203a8dc78b112bffd32fb6b9cb-2', '2026-12-09 07:50:00', '2026-12-09 07:44:35', NULL),
(259, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Cancelled', 'rr-5-1796803110329000-2b02eca31b675b52a4e7f0e1dae2043-1', NULL, '2026-12-09 07:58:30', '2026-12-09 07:59:00'),
(260, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796803147438000-2ff7b5293c9022ea267804382d43fb53-2', '2026-12-09 08:05:00', '2026-12-09 07:59:07', NULL),
(261, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796804432741000-1d6a8ac43d588b302e7761b92e1a7afb-3', '2026-12-09 08:25:00', '2026-12-09 08:20:32', NULL),
(262, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Cancelled', 'rr-5-1796814091142000-2b0087812e7bf0c8c3697e030a53a2d-1', '2026-12-09 12:05:00', '2026-12-09 11:01:31', NULL),
(263, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796814239212000-4ad4c1735619f3430586bfe12821c41-2', '2026-12-09 11:10:00', '2026-12-09 11:03:59', NULL),
(264, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796888540842000-ae04f78265672765e238471a84ab4f-1', NULL, '2026-12-10 07:42:21', '2026-12-10 07:42:51');
INSERT INTO `ride_requests` (`id`, `commuter_user_id`, `selected_rider_user_id`, `service_area_id`, `pickup_latitude`, `pickup_longitude`, `pickup_label`, `destination_latitude`, `destination_longitude`, `destination_label`, `status`, `idempotency_key`, `scheduled_pickup_at`, `created_at`, `expires_at`) VALUES
(265, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1796890646275000-34f63f4cac6d70d3a586df91b5189b7-1', NULL, '2026-12-10 08:17:26', '2026-12-10 08:17:56'),
(266, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3223066, 123.9053880, 'P. Cabantan Street, Cebu City, Central Visayas', 'Completed', 'rr-5-1797066005779000-151446fb208dc3ce1c856ab031568938-1', NULL, '2026-12-12 09:00:05', '2026-12-12 09:00:35'),
(267, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3117223, 123.9199943, 'SM City Cebu Expansion Area, Cebu City, Central Visayas', 'Completed', 'rr-5-1797070461954000-3bfcb8373aa24372250a02d1604518b-1', NULL, '2026-12-12 10:14:22', '2026-12-12 10:14:52'),
(268, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1797070554968000-369f717e23b539083ed5da3e27aa58ed-2', NULL, '2026-12-12 10:15:55', '2026-12-12 10:16:25'),
(269, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1797071580617000-20653113ccd202269126a61d56526e-1', NULL, '2026-12-12 10:33:00', '2026-12-12 10:33:30'),
(270, 5, 7, NULL, 10.3116970, 123.8935260, 'Europa Pension Inn, Cebu City, Central Visayas', 10.3313933, 123.9064305, 'IT Park BRT Stop, Cebu City, Central Visayas', 'Completed', 'rr-5-1797072358513000-3ef55dd830f952461621a5db1b05f2e5-1', NULL, '2026-12-12 10:45:58', '2026-12-12 10:46:28');

-- --------------------------------------------------------

--
-- Table structure for table `ride_status_history`
--

CREATE TABLE `ride_status_history` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `ride_id` bigint(20) UNSIGNED NOT NULL,
  `status` varchar(32) NOT NULL,
  `changed_by` bigint(20) UNSIGNED NOT NULL,
  `note` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ride_status_history`
--

INSERT INTO `ride_status_history` (`id`, `ride_id`, `status`, `changed_by`, `note`, `created_at`) VALUES
(17, 15, 'Accepted', 7, NULL, '2026-11-02 08:13:29'),
(18, 15, 'Arriving', 7, NULL, '2026-11-02 08:14:29'),
(19, 15, 'In Progress', 7, NULL, '2026-11-02 08:14:56'),
(20, 15, 'Completed', 7, NULL, '2026-11-02 08:15:09'),
(21, 16, 'Accepted', 7, NULL, '2026-11-02 08:49:30'),
(22, 16, 'In Progress', 7, NULL, '2026-11-02 08:49:33'),
(23, 16, 'Completed', 7, NULL, '2026-11-02 08:49:38'),
(24, 17, 'Accepted', 7, NULL, '2026-11-02 08:49:53'),
(25, 17, 'In Progress', 7, NULL, '2026-11-02 08:49:57'),
(26, 17, 'Completed', 7, NULL, '2026-11-02 08:50:00'),
(27, 18, 'Accepted', 7, NULL, '2026-11-02 08:53:22'),
(28, 18, 'In Progress', 7, NULL, '2026-11-02 09:52:02'),
(29, 18, 'Completed', 7, NULL, '2026-11-02 09:52:08'),
(30, 19, 'Accepted', 7, NULL, '2026-11-02 10:34:44'),
(31, 19, 'In Progress', 7, NULL, '2026-11-02 10:35:44'),
(32, 19, 'Completed', 7, NULL, '2026-11-02 10:35:46'),
(33, 20, 'Accepted', 7, NULL, '2026-11-04 01:52:57'),
(34, 20, 'In Progress', 7, NULL, '2026-11-04 03:10:10'),
(35, 20, 'Completed', 7, NULL, '2026-11-04 03:16:34'),
(36, 21, 'Accepted', 7, NULL, '2026-11-04 03:24:09'),
(37, 21, 'In Progress', 7, NULL, '2026-11-04 04:11:02'),
(38, 21, 'Completed', 7, NULL, '2026-11-04 04:11:04'),
(39, 22, 'Accepted', 7, NULL, '2026-11-04 04:46:26'),
(40, 22, 'In Progress', 7, NULL, '2026-11-04 04:50:23'),
(41, 22, 'Completed', 7, NULL, '2026-11-04 04:50:36'),
(42, 23, 'Accepted', 7, NULL, '2026-11-04 06:43:39'),
(43, 23, 'In Progress', 7, NULL, '2026-11-04 06:43:53'),
(44, 23, 'Completed', 7, NULL, '2026-11-04 06:43:54'),
(45, 24, 'Accepted', 7, NULL, '2026-11-04 07:07:49'),
(46, 24, 'In Progress', 7, NULL, '2026-11-04 07:07:56'),
(47, 24, 'Completed', 7, NULL, '2026-11-04 07:08:00'),
(48, 25, 'Accepted', 7, NULL, '2026-11-04 07:18:57'),
(49, 25, 'Cancelled', 7, NULL, '2026-11-04 07:19:07'),
(51, 28, 'Accepted', 7, NULL, '2026-11-04 08:33:40'),
(52, 28, 'In Progress', 7, NULL, '2026-11-04 08:34:36'),
(53, 28, 'Completed', 7, NULL, '2026-11-04 08:34:47'),
(59, 31, 'Accepted', 7, NULL, '2026-11-05 04:50:48'),
(60, 31, 'In Progress', 7, NULL, '2026-11-05 04:50:54'),
(61, 31, 'Completed', 7, NULL, '2026-11-05 04:50:55'),
(65, 35, 'Accepted', 7, NULL, '2026-11-05 08:51:58'),
(66, 35, 'In Progress', 7, NULL, '2026-11-05 08:52:04'),
(67, 35, 'Completed', 7, NULL, '2026-11-05 08:52:06'),
(68, 37, 'Accepted', 7, NULL, '2026-11-06 03:47:46'),
(69, 37, 'In Progress', 7, NULL, '2026-11-06 03:47:52'),
(70, 37, 'Completed', 7, NULL, '2026-11-06 03:47:58'),
(71, 38, 'Accepted', 7, NULL, '2026-11-06 03:49:23'),
(72, 38, 'In Progress', 7, NULL, '2026-11-06 03:50:14'),
(73, 38, 'Completed', 7, NULL, '2026-11-06 03:50:50'),
(74, 39, 'Accepted', 7, NULL, '2026-11-06 05:02:04'),
(75, 39, 'In Progress', 7, NULL, '2026-11-06 05:02:20'),
(76, 39, 'Completed', 7, NULL, '2026-11-06 05:02:25'),
(77, 40, 'Accepted', 7, NULL, '2026-11-06 08:26:42'),
(78, 40, 'In Progress', 7, NULL, '2026-11-06 08:27:01'),
(79, 40, 'Completed', 7, NULL, '2026-11-06 08:27:28'),
(80, 41, 'Accepted', 7, NULL, '2026-11-06 08:28:01'),
(81, 41, 'In Progress', 7, NULL, '2026-11-06 08:28:05'),
(82, 41, 'Completed', 7, NULL, '2026-11-06 08:28:06'),
(83, 42, 'Accepted', 7, NULL, '2026-11-06 08:28:48'),
(84, 42, 'In Progress', 7, NULL, '2026-11-06 08:28:53'),
(85, 42, 'Completed', 7, NULL, '2026-11-06 08:28:59'),
(86, 43, 'Accepted', 7, NULL, '2026-11-06 09:10:28'),
(87, 43, 'In Progress', 7, NULL, '2026-11-06 09:10:36'),
(88, 43, 'Completed', 7, NULL, '2026-11-06 09:10:39'),
(89, 44, 'Accepted', 7, NULL, '2026-11-07 07:17:58'),
(90, 44, 'In Progress', 7, NULL, '2026-11-07 07:18:20'),
(91, 44, 'Completed', 7, NULL, '2026-11-07 07:18:28'),
(92, 45, 'Accepted', 7, NULL, '2026-11-07 07:23:12'),
(93, 45, 'In Progress', 7, NULL, '2026-11-07 07:23:19'),
(94, 45, 'Completed', 7, NULL, '2026-11-07 07:30:23'),
(95, 46, 'Accepted', 7, NULL, '2026-11-07 07:31:27'),
(96, 46, 'In Progress', 7, NULL, '2026-11-07 07:31:40'),
(97, 46, 'Completed', 7, NULL, '2026-11-07 07:32:56'),
(98, 47, 'Accepted', 7, NULL, '2026-11-07 07:45:33'),
(99, 47, 'In Progress', 7, NULL, '2026-11-07 07:45:38'),
(100, 47, 'Completed', 7, NULL, '2026-11-07 07:45:40'),
(101, 48, 'Accepted', 7, NULL, '2026-11-07 07:48:13'),
(102, 48, 'In Progress', 7, NULL, '2026-11-07 07:48:17'),
(103, 48, 'Completed', 7, NULL, '2026-11-07 07:48:19'),
(104, 49, 'Accepted', 7, NULL, '2026-11-07 08:18:09'),
(105, 49, 'In Progress', 7, NULL, '2026-11-07 08:18:17'),
(106, 49, 'Completed', 7, NULL, '2026-11-07 08:18:21'),
(107, 50, 'Accepted', 7, NULL, '2026-11-07 08:24:14'),
(108, 50, 'In Progress', 7, NULL, '2026-11-07 08:24:23'),
(109, 50, 'Completed', 7, NULL, '2026-11-07 08:24:26'),
(110, 51, 'Accepted', 7, NULL, '2026-11-09 10:23:49'),
(111, 51, 'In Progress', 7, NULL, '2026-11-09 10:23:55'),
(112, 51, 'Completed', 7, NULL, '2026-11-09 10:23:58'),
(113, 52, 'Accepted', 7, NULL, '2026-11-10 02:36:23'),
(114, 52, 'In Progress', 7, NULL, '2026-11-10 02:36:33'),
(115, 52, 'Completed', 7, NULL, '2026-11-10 02:37:00'),
(116, 53, 'Accepted', 7, NULL, '2026-11-10 02:38:18'),
(117, 53, 'In Progress', 7, NULL, '2026-11-10 02:38:27'),
(118, 53, 'Completed', 7, NULL, '2026-11-10 02:38:30'),
(119, 54, 'Accepted', 7, NULL, '2026-11-10 02:40:08'),
(120, 54, 'In Progress', 7, NULL, '2026-11-10 02:40:27'),
(121, 54, 'Completed', 7, NULL, '2026-11-10 02:40:30'),
(122, 55, 'Accepted', 7, NULL, '2026-11-10 02:41:58'),
(123, 55, 'In Progress', 7, NULL, '2026-11-10 02:42:13'),
(124, 55, 'Completed', 7, NULL, '2026-11-10 02:42:16'),
(125, 56, 'Accepted', 7, NULL, '2026-11-10 02:42:44'),
(126, 56, 'In Progress', 7, NULL, '2026-11-10 02:42:49'),
(127, 56, 'Completed', 7, NULL, '2026-11-10 02:42:51'),
(128, 57, 'Accepted', 7, NULL, '2026-11-11 03:46:40'),
(129, 57, 'In Progress', 7, NULL, '2026-11-11 03:46:52'),
(130, 57, 'Completed', 7, NULL, '2026-11-11 03:46:54'),
(131, 58, 'Accepted', 7, NULL, '2026-11-12 03:01:23'),
(132, 58, 'In Progress', 7, NULL, '2026-11-12 03:01:27'),
(133, 58, 'Completed', 7, NULL, '2026-11-12 03:01:32'),
(134, 59, 'Accepted', 7, NULL, '2026-11-12 03:05:40'),
(135, 59, 'In Progress', 7, NULL, '2026-11-12 03:05:45'),
(136, 59, 'Completed', 7, NULL, '2026-11-12 03:05:47'),
(137, 60, 'Accepted', 7, NULL, '2026-11-12 07:20:48'),
(138, 60, 'In Progress', 7, NULL, '2026-11-12 07:21:03'),
(139, 60, 'Completed', 7, NULL, '2026-11-12 07:21:16'),
(140, 61, 'Accepted', 7, NULL, '2026-11-12 07:30:39'),
(141, 61, 'In Progress', 7, NULL, '2026-11-12 07:30:44'),
(142, 61, 'Completed', 7, NULL, '2026-11-12 07:30:46'),
(143, 62, 'Accepted', 7, NULL, '2026-11-12 08:17:09'),
(144, 62, 'In Progress', 7, NULL, '2026-11-12 08:17:21'),
(145, 62, 'Completed', 7, NULL, '2026-11-12 08:17:23'),
(146, 63, 'Accepted', 7, NULL, '2026-11-12 08:31:04'),
(147, 63, 'In Progress', 7, NULL, '2026-11-12 08:31:21'),
(148, 63, 'Completed', 7, NULL, '2026-11-12 08:42:25'),
(149, 64, 'Accepted', 7, NULL, '2026-11-12 10:06:48'),
(150, 64, 'In Progress', 7, NULL, '2026-11-12 10:06:54'),
(151, 64, 'Completed', 7, NULL, '2026-11-12 10:06:56'),
(152, 65, 'Accepted', 7, NULL, '2026-11-12 11:04:50'),
(153, 65, 'In Progress', 7, NULL, '2026-11-12 11:05:09'),
(154, 65, 'Completed', 7, NULL, '2026-11-12 11:05:17'),
(155, 66, 'Accepted', 7, NULL, '2026-11-13 02:23:42'),
(156, 66, 'In Progress', 7, NULL, '2026-11-13 02:28:44'),
(157, 66, 'Completed', 7, NULL, '2026-11-13 02:29:09'),
(158, 67, 'Accepted', 7, NULL, '2026-11-13 02:59:24'),
(159, 67, 'In Progress', 7, NULL, '2026-11-13 02:59:43'),
(160, 67, 'Completed', 7, NULL, '2026-11-13 03:00:13'),
(161, 68, 'Accepted', 7, NULL, '2026-11-13 06:10:30'),
(162, 68, 'In Progress', 7, NULL, '2026-11-13 06:10:53'),
(163, 68, 'Completed', 7, NULL, '2026-11-13 06:11:26'),
(164, 69, 'Accepted', 7, NULL, '2026-11-13 06:39:53'),
(165, 69, 'In Progress', 7, NULL, '2026-11-13 06:40:35'),
(166, 69, 'Completed', 7, NULL, '2026-11-13 06:41:02'),
(167, 70, 'Accepted', 7, NULL, '2026-11-13 06:58:41'),
(168, 70, 'In Progress', 7, NULL, '2026-11-13 06:58:54'),
(169, 70, 'Completed', 7, NULL, '2026-11-13 06:59:03'),
(170, 71, 'Accepted', 7, NULL, '2026-11-13 06:59:37'),
(171, 71, 'In Progress', 7, NULL, '2026-11-13 06:59:44'),
(172, 71, 'Completed', 7, NULL, '2026-11-13 06:59:51'),
(173, 72, 'Accepted', 7, NULL, '2026-11-17 03:28:37'),
(174, 72, 'In Progress', 7, NULL, '2026-11-17 03:30:15'),
(175, 72, 'Completed', 7, NULL, '2026-11-17 03:30:32'),
(176, 73, 'Accepted', 7, NULL, '2026-11-17 06:22:14'),
(177, 73, 'In Progress', 7, NULL, '2026-11-17 06:22:23'),
(178, 73, 'Completed', 7, NULL, '2026-11-17 06:22:44'),
(179, 74, 'Accepted', 7, NULL, '2026-11-19 02:19:32'),
(180, 74, 'In Progress', 7, NULL, '2026-11-19 02:21:18'),
(181, 74, 'Completed', 7, NULL, '2026-11-19 02:21:36'),
(182, 75, 'Accepted', 7, NULL, '2026-11-19 04:48:53'),
(183, 75, 'In Progress', 7, NULL, '2026-11-19 04:49:13'),
(184, 75, 'Completed', 7, NULL, '2026-11-19 04:49:28'),
(185, 76, 'Accepted', 7, NULL, '2026-11-20 07:15:15'),
(186, 76, 'In Progress', 7, NULL, '2026-11-20 07:20:27'),
(187, 76, 'Completed', 7, NULL, '2026-11-20 07:20:29'),
(188, 77, 'Accepted', 7, NULL, '2026-11-21 03:05:01'),
(189, 77, 'In Progress', 7, NULL, '2026-11-21 03:05:13'),
(190, 77, 'Completed', 7, NULL, '2026-11-21 03:05:39'),
(191, 78, 'Accepted', 7, NULL, '2026-11-24 02:00:24'),
(192, 78, 'In Progress', 7, NULL, '2026-11-24 02:00:37'),
(193, 78, 'Completed', 7, NULL, '2026-11-24 02:00:46'),
(194, 79, 'Accepted', 7, NULL, '2026-11-24 02:20:11'),
(195, 79, 'In Progress', 7, NULL, '2026-11-24 02:20:21'),
(196, 79, 'Completed', 7, NULL, '2026-11-24 02:20:24'),
(197, 80, 'Accepted', 7, NULL, '2026-11-24 05:29:22'),
(198, 80, 'In Progress', 7, NULL, '2026-11-24 05:29:32'),
(199, 80, 'Completed', 7, NULL, '2026-11-24 05:29:49'),
(200, 81, 'Accepted', 7, NULL, '2026-11-24 05:31:07'),
(201, 81, 'In Progress', 7, NULL, '2026-11-24 05:31:37'),
(202, 81, 'Completed', 7, NULL, '2026-11-24 05:31:39'),
(203, 82, 'Accepted', 7, NULL, '2026-11-24 06:13:14'),
(204, 82, 'In Progress', 7, NULL, '2026-11-24 07:22:32'),
(205, 82, 'Completed', 7, NULL, '2026-11-24 07:22:32'),
(206, 83, 'Accepted', 7, NULL, '2026-11-24 07:37:30'),
(207, 83, 'In Progress', 7, NULL, '2026-11-24 07:37:41'),
(208, 83, 'Completed', 7, NULL, '2026-11-24 07:46:51'),
(209, 84, 'Accepted', 7, NULL, '2026-11-24 11:13:01'),
(210, 84, 'In Progress', 7, NULL, '2026-11-24 11:13:20'),
(211, 84, 'Completed', 7, NULL, '2026-11-24 11:13:38'),
(212, 85, 'Accepted', 7, NULL, '2026-11-26 05:03:58'),
(213, 85, 'In Progress', 7, NULL, '2026-11-26 05:04:15'),
(214, 85, 'Completed', 7, NULL, '2026-11-26 05:04:20'),
(215, 86, 'Accepted', 7, NULL, '2026-11-26 06:39:26'),
(216, 86, 'In Progress', 7, NULL, '2026-11-26 06:41:50'),
(217, 86, 'Completed', 7, NULL, '2026-11-26 06:41:59'),
(218, 87, 'Accepted', 7, NULL, '2026-11-26 06:49:01'),
(219, 87, 'In Progress', 7, NULL, '2026-11-26 06:52:30'),
(220, 87, 'Completed', 7, NULL, '2026-11-26 06:52:38'),
(221, 88, 'Accepted', 7, NULL, '2026-11-26 07:01:04'),
(222, 88, 'In Progress', 7, NULL, '2026-11-26 07:01:14'),
(223, 88, 'Completed', 7, NULL, '2026-11-26 07:01:19'),
(224, 89, 'Accepted', 7, NULL, '2026-11-26 07:04:49'),
(225, 89, 'In Progress', 7, NULL, '2026-11-26 07:04:54'),
(226, 89, 'Completed', 7, NULL, '2026-11-26 07:05:08'),
(227, 90, 'Accepted', 7, NULL, '2026-11-26 07:23:49'),
(228, 90, 'In Progress', 7, NULL, '2026-11-26 07:24:00'),
(229, 90, 'Completed', 7, NULL, '2026-11-26 07:24:06'),
(230, 91, 'Accepted', 7, NULL, '2026-11-26 07:29:23'),
(231, 91, 'In Progress', 7, NULL, '2026-11-26 07:29:32'),
(232, 91, 'Completed', 7, NULL, '2026-11-26 07:30:43'),
(233, 92, 'Accepted', 7, NULL, '2026-12-01 09:14:03'),
(234, 92, 'In Progress', 7, NULL, '2026-12-01 09:28:40'),
(235, 92, 'Completed', 7, NULL, '2026-12-01 09:30:12'),
(236, 93, 'Accepted', 7, NULL, '2026-12-01 09:33:06'),
(237, 93, 'In Progress', 7, NULL, '2026-12-01 09:38:09'),
(238, 93, 'Completed', 7, NULL, '2026-12-01 09:38:18'),
(239, 94, 'Accepted', 7, NULL, '2026-12-01 10:25:09'),
(240, 94, 'In Progress', 7, NULL, '2026-12-01 10:25:33'),
(241, 94, 'Completed', 7, NULL, '2026-12-01 10:25:36'),
(242, 95, 'Accepted', 7, NULL, '2026-12-02 02:48:44'),
(243, 95, 'In Progress', 7, NULL, '2026-12-02 03:05:03'),
(244, 95, 'Completed', 7, NULL, '2026-12-02 03:05:05'),
(245, 96, 'Accepted', 7, NULL, '2026-12-02 04:41:00'),
(246, 96, 'In Progress', 7, NULL, '2026-12-02 04:44:40'),
(247, 96, 'Completed', 7, NULL, '2026-12-02 04:44:48'),
(248, 97, 'Accepted', 7, NULL, '2026-12-02 05:54:33'),
(249, 97, 'In Progress', 7, NULL, '2026-12-02 05:55:02'),
(250, 97, 'Completed', 7, NULL, '2026-12-02 05:55:03'),
(251, 98, 'Accepted', 7, NULL, '2026-12-02 06:51:07'),
(252, 98, 'In Progress', 7, NULL, '2026-12-02 06:54:57'),
(253, 98, 'Completed', 7, NULL, '2026-12-02 06:55:00'),
(254, 99, 'Accepted', 7, NULL, '2026-12-02 07:46:00'),
(255, 99, 'In Progress', 7, NULL, '2026-12-02 07:46:29'),
(256, 99, 'Completed', 7, NULL, '2026-12-02 07:46:31'),
(257, 100, 'Accepted', 7, NULL, '2026-12-02 08:01:33'),
(258, 100, 'In Progress', 7, NULL, '2026-12-02 08:02:58'),
(259, 100, 'Completed', 7, NULL, '2026-12-02 08:03:19'),
(260, 101, 'Accepted', 7, NULL, '2026-12-02 08:38:13'),
(261, 101, 'In Progress', 7, NULL, '2026-12-02 08:38:46'),
(262, 101, 'Completed', 7, NULL, '2026-12-02 08:39:43'),
(263, 102, 'Accepted', 7, NULL, '2026-12-02 08:59:30'),
(264, 102, 'In Progress', 7, NULL, '2026-12-02 08:59:53'),
(265, 102, 'Completed', 7, NULL, '2026-12-02 09:03:39'),
(266, 103, 'Accepted', 7, NULL, '2026-12-02 09:27:11'),
(267, 103, 'In Progress', 7, NULL, '2026-12-02 09:27:29'),
(268, 103, 'Completed', 7, NULL, '2026-12-02 09:32:51'),
(269, 104, 'Accepted', 7, NULL, '2026-12-02 09:46:09'),
(270, 104, 'Arriving', 7, NULL, '2026-12-02 09:46:19'),
(271, 104, 'In Progress', 7, NULL, '2026-12-02 09:46:23'),
(272, 104, 'Completed', 7, NULL, '2026-12-02 09:48:40'),
(273, 105, 'Accepted', 7, NULL, '2026-12-02 09:58:06'),
(274, 105, 'In Progress', 7, NULL, '2026-12-02 09:58:13'),
(275, 105, 'Completed', 7, NULL, '2026-12-02 09:58:49'),
(276, 106, 'Accepted', 7, NULL, '2026-12-02 10:02:20'),
(277, 106, 'In Progress', 7, NULL, '2026-12-02 10:02:23'),
(278, 106, 'Completed', 7, NULL, '2026-12-02 10:02:31'),
(279, 107, 'Accepted', 7, NULL, '2026-12-02 10:55:03'),
(280, 107, 'In Progress', 7, NULL, '2026-12-02 10:55:06'),
(281, 107, 'Completed', 7, NULL, '2026-12-02 10:55:08'),
(282, 108, 'Accepted', 7, NULL, '2026-12-03 03:16:22'),
(283, 108, 'In Progress', 7, NULL, '2026-12-03 03:27:59'),
(284, 108, 'Completed', 7, NULL, '2026-12-03 03:28:20'),
(285, 109, 'Accepted', 7, NULL, '2026-12-03 03:35:11'),
(286, 109, 'In Progress', 7, NULL, '2026-12-03 03:35:21'),
(287, 109, 'Completed', 7, NULL, '2026-12-03 03:38:06'),
(288, 110, 'Accepted', 7, NULL, '2026-12-03 04:34:58'),
(289, 110, 'In Progress', 7, NULL, '2026-12-03 04:35:07'),
(290, 110, 'Completed', 7, NULL, '2026-12-03 04:39:05'),
(291, 111, 'Accepted', 7, NULL, '2026-12-03 04:58:55'),
(292, 111, 'In Progress', 7, NULL, '2026-12-03 04:59:10'),
(293, 111, 'Completed', 7, NULL, '2026-12-03 04:59:42'),
(294, 112, 'Accepted', 7, NULL, '2026-12-03 05:05:52'),
(295, 112, 'In Progress', 7, NULL, '2026-12-03 05:05:58'),
(296, 112, 'Completed', 7, NULL, '2026-12-03 05:07:22'),
(297, 113, 'Accepted', 7, NULL, '2026-12-03 05:13:50'),
(298, 113, 'In Progress', 7, NULL, '2026-12-03 05:13:58'),
(299, 113, 'Completed', 7, NULL, '2026-12-03 05:17:25'),
(300, 114, 'Accepted', 7, NULL, '2026-12-03 05:29:20'),
(301, 114, 'In Progress', 7, NULL, '2026-12-03 05:29:34'),
(302, 114, 'Completed', 7, NULL, '2026-12-03 05:30:14'),
(303, 115, 'Accepted', 7, NULL, '2026-12-03 05:49:25'),
(304, 115, 'In Progress', 7, NULL, '2026-12-03 05:49:32'),
(305, 115, 'Completed', 7, NULL, '2026-12-03 05:49:47'),
(306, 116, 'Accepted', 7, NULL, '2026-12-03 07:45:42'),
(307, 116, 'In Progress', 7, NULL, '2026-12-03 07:45:56'),
(308, 116, 'Completed', 7, NULL, '2026-12-03 07:47:22'),
(309, 117, 'Accepted', 7, NULL, '2026-12-03 09:23:32'),
(310, 117, 'In Progress', 7, NULL, '2026-12-03 09:23:37'),
(311, 117, 'Completed', 7, NULL, '2026-12-03 09:23:59'),
(312, 118, 'Accepted', 7, NULL, '2026-12-04 07:57:27'),
(313, 118, 'In Progress', 7, NULL, '2026-12-04 07:58:10'),
(314, 118, 'Completed', 7, NULL, '2026-12-04 07:58:17'),
(315, 119, 'Accepted', 7, NULL, '2026-12-04 08:22:48'),
(316, 119, 'Cancelled', 7, NULL, '2026-12-04 08:23:56'),
(317, 120, 'Accepted', 7, NULL, '2026-12-04 08:27:29'),
(318, 120, 'Cancelled', 7, NULL, '2026-12-04 08:27:34'),
(319, 121, 'Accepted', 7, NULL, '2026-12-04 09:49:47'),
(320, 121, 'In Progress', 7, NULL, '2026-12-04 10:01:00'),
(321, 121, 'Completed', 7, NULL, '2026-12-04 10:01:14'),
(322, 122, 'Accepted', 7, NULL, '2026-12-05 03:35:38'),
(323, 122, 'In Progress', 7, NULL, '2026-12-05 03:35:41'),
(324, 122, 'Completed', 7, NULL, '2026-12-05 03:35:43'),
(325, 123, 'Accepted', 7, NULL, '2026-12-05 03:45:22'),
(326, 123, 'In Progress', 7, NULL, '2026-12-05 03:45:24'),
(327, 123, 'Completed', 7, NULL, '2026-12-05 03:45:26'),
(328, 124, 'Accepted', 7, NULL, '2026-12-05 04:24:30'),
(329, 124, 'In Progress', 7, NULL, '2026-12-05 04:24:33'),
(330, 124, 'Completed', 7, NULL, '2026-12-05 04:24:38'),
(331, 125, 'Accepted', 7, NULL, '2026-12-05 04:46:21'),
(332, 125, 'In Progress', 7, NULL, '2026-12-05 04:46:27'),
(333, 125, 'Completed', 7, NULL, '2026-12-05 04:46:29'),
(334, 126, 'Accepted', 7, NULL, '2026-12-05 04:50:39'),
(335, 126, 'In Progress', 7, NULL, '2026-12-05 04:50:43'),
(336, 126, 'Completed', 7, NULL, '2026-12-05 04:50:45'),
(337, 127, 'Accepted', 7, NULL, '2026-12-05 05:04:24'),
(338, 127, 'In Progress', 7, NULL, '2026-12-05 05:04:27'),
(339, 127, 'Completed', 7, NULL, '2026-12-05 05:04:31'),
(340, 128, 'Accepted', 7, NULL, '2026-12-05 05:05:36'),
(341, 128, 'In Progress', 7, NULL, '2026-12-05 05:14:49'),
(342, 128, 'Completed', 7, NULL, '2026-12-05 05:14:58'),
(343, 129, 'Accepted', 7, NULL, '2026-12-05 07:19:58'),
(344, 129, 'Arriving', 7, NULL, '2026-12-05 07:35:19'),
(345, 129, 'In Progress', 7, NULL, '2026-12-05 07:35:21'),
(346, 129, 'Completed', 7, NULL, '2026-12-05 07:35:28'),
(347, 130, 'Accepted', 7, NULL, '2026-12-05 09:38:08'),
(348, 130, 'Arriving', 7, NULL, '2026-12-05 09:38:17'),
(349, 130, 'In Progress', 7, NULL, '2026-12-05 09:38:28'),
(350, 130, 'Completed', 7, NULL, '2026-12-05 09:38:52'),
(351, 131, 'Accepted', 7, NULL, '2026-12-05 09:40:14'),
(352, 131, 'Arriving', 7, NULL, '2026-12-05 09:45:11'),
(353, 131, 'In Progress', 7, NULL, '2026-12-05 09:45:16'),
(354, 131, 'Completed', 7, NULL, '2026-12-05 09:45:45'),
(355, 132, 'Accepted', 7, NULL, '2026-12-06 03:26:18'),
(356, 132, 'Arriving', 7, NULL, '2026-12-06 03:26:21'),
(357, 132, 'In Progress', 7, NULL, '2026-12-06 03:26:24'),
(358, 132, 'Completed', 7, NULL, '2026-12-06 03:27:33'),
(359, 133, 'Accepted', 7, NULL, '2026-12-06 03:32:58'),
(360, 133, 'Arriving', 7, NULL, '2026-12-06 03:34:47'),
(361, 133, 'In Progress', 7, NULL, '2026-12-06 03:35:03'),
(362, 133, 'Completed', 7, NULL, '2026-12-06 03:36:14'),
(363, 134, 'Accepted', 7, NULL, '2026-12-06 03:46:16'),
(364, 134, 'Arriving', 7, NULL, '2026-12-06 03:46:19'),
(365, 134, 'In Progress', 7, NULL, '2026-12-06 03:46:28'),
(366, 134, 'Completed', 7, NULL, '2026-12-06 03:48:46'),
(367, 135, 'Accepted', 7, NULL, '2026-12-06 06:12:32'),
(368, 135, 'Arriving', 7, NULL, '2026-12-06 06:13:35'),
(369, 135, 'In Progress', 7, NULL, '2026-12-06 06:13:40'),
(370, 135, 'Completed', 7, NULL, '2026-12-06 06:25:22'),
(371, 136, 'Accepted', 7, NULL, '2026-12-06 07:01:35'),
(372, 136, 'In Progress', 7, NULL, '2026-12-06 07:01:40'),
(373, 136, 'Completed', 7, NULL, '2026-12-06 07:01:52'),
(374, 137, 'Accepted', 7, NULL, '2026-12-07 02:09:31'),
(375, 137, 'In Progress', 7, NULL, '2026-12-07 02:09:37'),
(376, 137, 'Completed', 7, NULL, '2026-12-07 02:09:52'),
(377, 138, 'Accepted', 7, NULL, '2026-12-07 04:05:59'),
(378, 138, 'Arriving', 7, NULL, '2026-12-07 04:10:08'),
(379, 138, 'In Progress', 7, NULL, '2026-12-07 04:10:10'),
(380, 138, 'Completed', 7, NULL, '2026-12-07 04:10:12'),
(381, 139, 'Accepted', 7, NULL, '2026-12-07 06:37:40'),
(382, 139, 'In Progress', 7, NULL, '2026-12-07 06:42:22'),
(383, 139, 'Completed', 7, NULL, '2026-12-07 06:42:40'),
(384, 140, 'Accepted', 7, NULL, '2026-12-07 09:49:41'),
(385, 140, 'Arriving', 7, NULL, '2026-12-07 09:53:52'),
(386, 140, 'In Progress', 7, NULL, '2026-12-07 09:53:56'),
(387, 140, 'Completed', 7, NULL, '2026-12-07 09:54:13'),
(388, 141, 'Accepted', 7, NULL, '2026-12-07 09:59:40'),
(389, 141, 'In Progress', 7, NULL, '2026-12-07 10:00:26'),
(390, 141, 'Completed', 7, NULL, '2026-12-07 10:00:45'),
(391, 142, 'Accepted', 7, NULL, '2026-12-07 10:01:05'),
(392, 142, 'Arriving', 7, NULL, '2026-12-07 10:01:09'),
(393, 142, 'In Progress', 7, NULL, '2026-12-07 10:01:10'),
(394, 142, 'Completed', 7, NULL, '2026-12-07 10:04:19'),
(395, 143, 'Accepted', 7, NULL, '2026-12-07 10:12:17'),
(396, 143, 'Arriving', 7, NULL, '2026-12-07 10:12:46'),
(397, 143, 'In Progress', 7, NULL, '2026-12-07 10:12:48'),
(398, 143, 'Completed', 7, NULL, '2026-12-07 10:13:02'),
(399, 144, 'Accepted', 7, NULL, '2026-12-07 10:25:42'),
(400, 144, 'Arriving', 7, NULL, '2026-12-07 10:25:49'),
(401, 144, 'In Progress', 7, NULL, '2026-12-07 10:25:50'),
(402, 144, 'Completed', 7, NULL, '2026-12-07 10:31:29'),
(403, 145, 'Accepted', 7, NULL, '2026-12-07 10:35:20'),
(404, 145, 'Arriving', 7, NULL, '2026-12-07 10:35:23'),
(405, 145, 'In Progress', 7, NULL, '2026-12-07 10:35:44'),
(406, 145, 'Completed', 7, NULL, '2026-12-07 10:35:46'),
(407, 146, 'Accepted', 7, NULL, '2026-12-07 10:38:40'),
(408, 146, 'In Progress', 7, NULL, '2026-12-07 10:41:11'),
(409, 146, 'Completed', 7, NULL, '2026-12-07 10:41:14'),
(410, 147, 'Accepted', 7, NULL, '2026-12-07 10:44:36'),
(411, 147, 'Arriving', 7, NULL, '2026-12-07 10:44:41'),
(412, 147, 'In Progress', 7, NULL, '2026-12-07 10:44:42'),
(413, 147, 'Completed', 7, NULL, '2026-12-07 10:45:01'),
(414, 148, 'Accepted', 7, NULL, '2026-12-08 02:51:56'),
(415, 148, 'In Progress', 7, NULL, '2026-12-08 02:52:00'),
(416, 148, 'Completed', 7, NULL, '2026-12-08 02:57:37'),
(417, 149, 'Accepted', 7, NULL, '2026-12-08 02:58:02'),
(418, 149, 'In Progress', 7, NULL, '2026-12-08 02:58:07'),
(419, 149, 'Completed', 7, NULL, '2026-12-08 02:58:25'),
(420, 150, 'Accepted', 7, NULL, '2026-12-08 03:10:43'),
(421, 150, 'In Progress', 7, NULL, '2026-12-08 03:10:47'),
(422, 150, 'Completed', 7, NULL, '2026-12-08 03:10:55'),
(423, 151, 'Accepted', 7, NULL, '2026-12-08 03:19:35'),
(424, 151, 'Arriving', 7, NULL, '2026-12-08 03:19:41'),
(425, 151, 'In Progress', 7, NULL, '2026-12-08 03:19:45'),
(426, 151, 'Completed', 7, NULL, '2026-12-08 03:20:16'),
(427, 152, 'Accepted', 7, NULL, '2026-12-08 04:57:40'),
(428, 152, 'In Progress', 7, NULL, '2026-12-08 04:57:46'),
(429, 152, 'Completed', 7, NULL, '2026-12-08 04:57:51'),
(430, 153, 'Accepted', 7, NULL, '2026-12-08 06:40:57'),
(431, 153, 'Arriving', 7, NULL, '2026-12-08 06:41:05'),
(432, 153, 'In Progress', 7, NULL, '2026-12-08 06:41:07'),
(433, 153, 'Completed', 7, NULL, '2026-12-08 06:41:15'),
(434, 154, 'Accepted', 7, NULL, '2026-12-08 08:55:04'),
(435, 154, 'Arriving', 7, NULL, '2026-12-08 08:55:49'),
(436, 154, 'In Progress', 7, NULL, '2026-12-08 08:55:51'),
(437, 154, 'Completed', 7, NULL, '2026-12-08 08:57:57'),
(438, 155, 'Accepted', 7, NULL, '2026-12-09 03:52:44'),
(439, 155, 'Arriving', 7, NULL, '2026-12-09 03:55:40'),
(440, 155, 'In Progress', 7, NULL, '2026-12-09 03:55:42'),
(441, 155, 'Completed', 7, NULL, '2026-12-09 03:57:57'),
(442, 156, 'Accepted', 7, NULL, '2026-12-09 04:04:34'),
(443, 156, 'In Progress', 7, NULL, '2026-12-09 04:09:45'),
(444, 156, 'Completed', 7, NULL, '2026-12-09 04:09:51'),
(445, 157, 'Accepted', 7, NULL, '2026-12-09 04:14:29'),
(446, 157, 'In Progress', 7, NULL, '2026-12-09 04:20:59'),
(447, 157, 'Completed', 7, NULL, '2026-12-09 04:21:07'),
(448, 158, 'Accepted', 7, NULL, '2026-12-09 04:21:34'),
(449, 158, 'Arriving', 7, NULL, '2026-12-09 04:21:51'),
(450, 158, 'In Progress', 7, NULL, '2026-12-09 04:21:54'),
(451, 158, 'Completed', 7, NULL, '2026-12-09 05:21:53'),
(452, 159, 'Accepted', 7, NULL, '2026-12-09 05:23:38'),
(453, 159, 'Arriving', 7, NULL, '2026-12-09 05:23:48'),
(454, 159, 'In Progress', 7, NULL, '2026-12-09 05:24:05'),
(455, 159, 'Completed', 7, NULL, '2026-12-09 05:24:16'),
(456, 160, 'Accepted', 7, NULL, '2026-12-09 05:38:56'),
(457, 160, 'Arriving', 7, NULL, '2026-12-09 05:38:58'),
(458, 160, 'In Progress', 7, NULL, '2026-12-09 05:38:59'),
(459, 160, 'Completed', 7, NULL, '2026-12-09 05:39:04'),
(460, 161, 'Accepted', 7, NULL, '2026-12-09 07:16:21'),
(461, 161, 'In Progress', 7, NULL, '2026-12-09 07:20:16'),
(462, 161, 'Completed', 7, NULL, '2026-12-09 07:20:18'),
(463, 162, 'Accepted', 7, NULL, '2026-12-09 07:27:06'),
(464, 162, 'Arriving', 7, NULL, '2026-12-09 07:30:16'),
(465, 162, 'In Progress', 7, NULL, '2026-12-09 07:30:19'),
(466, 162, 'Completed', 7, NULL, '2026-12-09 07:30:22'),
(467, 163, 'Accepted', 7, NULL, '2026-12-09 07:36:13'),
(468, 163, 'In Progress', 7, NULL, '2026-12-09 07:41:08'),
(469, 163, 'Completed', 7, NULL, '2026-12-09 07:41:10'),
(470, 164, 'Accepted', 7, NULL, '2026-12-09 07:44:42'),
(471, 164, 'Arriving', 7, NULL, '2026-12-09 07:50:15'),
(472, 164, 'In Progress', 7, NULL, '2026-12-09 07:50:28'),
(473, 164, 'Completed', 7, NULL, '2026-12-09 07:50:35'),
(474, 165, 'Accepted', 7, NULL, '2026-12-09 07:59:13'),
(475, 165, 'Arriving', 7, NULL, '2026-12-09 08:18:10'),
(476, 165, 'In Progress', 7, NULL, '2026-12-09 08:18:12'),
(477, 165, 'Completed', 7, NULL, '2026-12-09 08:18:14'),
(478, 166, 'Accepted', 7, NULL, '2026-12-09 08:20:35'),
(479, 166, 'In Progress', 7, NULL, '2026-12-09 09:05:22'),
(480, 166, 'Completed', 7, NULL, '2026-12-09 09:05:24'),
(481, 167, 'Accepted', 7, NULL, '2026-12-09 11:01:35'),
(482, 167, 'Cancelled', 5, NULL, '2026-12-09 11:03:25'),
(483, 168, 'Accepted', 7, NULL, '2026-12-09 11:04:03'),
(484, 168, 'In Progress', 7, NULL, '2026-12-09 11:10:17'),
(485, 168, 'Completed', 7, NULL, '2026-12-09 11:10:25'),
(486, 169, 'Accepted', 7, NULL, '2026-12-10 07:42:32'),
(487, 169, 'In Progress', 7, NULL, '2026-12-10 07:42:47'),
(488, 169, 'Completed', 7, NULL, '2026-12-10 07:43:19'),
(489, 170, 'Accepted', 7, NULL, '2026-12-10 08:17:30'),
(490, 170, 'In Progress', 7, NULL, '2026-12-10 08:17:38'),
(491, 170, 'Completed', 7, NULL, '2026-12-10 08:17:46'),
(492, 171, 'Accepted', 7, NULL, '2026-12-12 09:00:20'),
(493, 171, 'Arriving', 7, NULL, '2026-12-12 09:00:30'),
(494, 171, 'In Progress', 7, NULL, '2026-12-12 09:00:31'),
(495, 171, 'Completed', 7, NULL, '2026-12-12 09:01:35'),
(496, 172, 'Accepted', 7, NULL, '2026-12-12 10:14:43'),
(497, 172, 'Arriving', 7, NULL, '2026-12-12 10:15:14'),
(498, 172, 'In Progress', 7, NULL, '2026-12-12 10:15:16'),
(499, 172, 'Completed', 7, NULL, '2026-12-12 10:15:24'),
(500, 173, 'Accepted', 7, NULL, '2026-12-12 10:16:03'),
(501, 173, 'Arriving', 7, NULL, '2026-12-12 10:16:09'),
(502, 173, 'In Progress', 7, NULL, '2026-12-12 10:16:12'),
(503, 173, 'Completed', 7, NULL, '2026-12-12 10:18:02'),
(504, 174, 'Accepted', 7, NULL, '2026-12-12 10:33:04'),
(505, 174, 'Arriving', 7, NULL, '2026-12-12 10:33:07'),
(506, 174, 'In Progress', 7, NULL, '2026-12-12 10:33:09'),
(507, 174, 'Completed', 7, NULL, '2026-12-12 10:34:49'),
(508, 175, 'Accepted', 7, NULL, '2026-12-12 10:46:03'),
(509, 175, 'Arriving', 7, NULL, '2026-12-12 10:46:14'),
(510, 175, 'In Progress', 7, NULL, '2026-12-12 10:46:16'),
(511, 175, 'Completed', 7, NULL, '2026-12-12 11:00:07');

-- --------------------------------------------------------

--
-- Table structure for table `roles`
--

CREATE TABLE `roles` (
  `id` tinyint(3) UNSIGNED NOT NULL,
  `name` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `roles`
--

INSERT INTO `roles` (`id`, `name`) VALUES
(3, 'AEX'),
(2, 'AXMA'),
(6, 'BCS'),
(7, 'BNK'),
(1, 'CEO'),
(5, 'CLB'),
(4, 'CLP'),
(23, 'NAV');

-- --------------------------------------------------------

--
-- Table structure for table `role_permissions`
--

CREATE TABLE `role_permissions` (
  `role_id` tinyint(3) UNSIGNED NOT NULL,
  `permission_id` smallint(5) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `role_permissions`
--

INSERT INTO `role_permissions` (`role_id`, `permission_id`) VALUES
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(1, 11),
(1, 12),
(1, 13),
(1, 14),
(1, 15),
(1, 16),
(2, 1),
(2, 2),
(2, 3),
(2, 4),
(2, 13),
(3, 1),
(3, 2),
(3, 3),
(3, 4),
(3, 13),
(4, 6),
(4, 7),
(4, 8),
(4, 10),
(5, 5),
(5, 7),
(5, 9),
(6, 11),
(6, 12),
(6, 13),
(7, 13),
(7, 14),
(7, 15),
(7, 16),
(23, 1),
(23, 2),
(23, 3),
(23, 4),
(23, 13);

-- --------------------------------------------------------

--
-- Table structure for table `service_areas`
--

CREATE TABLE `service_areas` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `organizational_unit_id` bigint(20) UNSIGNED DEFAULT NULL,
  `name` varchar(160) NOT NULL,
  `min_latitude` decimal(10,7) NOT NULL,
  `max_latitude` decimal(10,7) NOT NULL,
  `min_longitude` decimal(10,7) NOT NULL,
  `max_longitude` decimal(10,7) NOT NULL,
  `matching_radius_meters` int(10) UNSIGNED NOT NULL DEFAULT 5000,
  `status` enum('Active','Disabled') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `topup_channels`
--

CREATE TABLE `topup_channels` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(80) NOT NULL,
  `account_name` varchar(160) NOT NULL,
  `account_number` varchar(64) NOT NULL,
  `status` enum('Active','Inactive') NOT NULL DEFAULT 'Active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `topup_channels`
--

INSERT INTO `topup_channels` (`id`, `name`, `account_name`, `account_number`, `status`, `created_at`) VALUES
(2, 'Gcash', 'Khamyr', '09638223912', 'Active', '2026-11-09 05:12:20'),
(3, 'Paymaya', 'Khamyr', '09356541789', 'Active', '2026-11-09 09:18:47'),
(4, 'BDO', 'A&C', '09638223912', 'Active', '2026-12-07 05:06:09'),
(5, 'RBV', 'RBV', '09595957784', 'Active', '2026-12-07 06:33:32');

-- --------------------------------------------------------

--
-- Table structure for table `topup_point_settings`
--

CREATE TABLE `topup_point_settings` (
  `id` tinyint(3) UNSIGNED NOT NULL,
  `deduction_points` decimal(18,2) NOT NULL DEFAULT 0.00,
  `updated_by` bigint(20) UNSIGNED DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `topup_point_settings`
--

INSERT INTO `topup_point_settings` (`id`, `deduction_points`, `updated_by`, `updated_at`) VALUES
(1, 0.00, NULL, '2026-11-09 07:46:57');

-- --------------------------------------------------------

--
-- Table structure for table `topup_requests`
--

CREATE TABLE `topup_requests` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `reference` varchar(40) NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `account_role` varchar(3) NOT NULL DEFAULT 'CLB',
  `channel_id` bigint(20) UNSIGNED DEFAULT NULL,
  `channel_name` varchar(80) NOT NULL,
  `channel_account_number` varchar(64) NOT NULL,
  `amount` decimal(18,2) NOT NULL,
  `points_amount` decimal(18,2) DEFAULT NULL,
  `points_awarded` decimal(18,2) DEFAULT NULL,
  `points_deducted` decimal(18,2) NOT NULL DEFAULT 0.00,
  `proof_path` varchar(255) DEFAULT NULL,
  `status` enum('Pending','Completed','Rejected') NOT NULL DEFAULT 'Pending',
  `note` varchar(255) DEFAULT NULL,
  `point_transaction_id` bigint(20) UNSIGNED DEFAULT NULL,
  `decided_by` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `decided_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `topup_requests`
--

INSERT INTO `topup_requests` (`id`, `reference`, `user_id`, `account_role`, `channel_id`, `channel_name`, `channel_account_number`, `amount`, `points_amount`, `points_awarded`, `points_deducted`, `proof_path`, `status`, `note`, `point_transaction_id`, `decided_by`, `created_at`, `decided_at`) VALUES
(3, 'CS20261109052213395472', 5, 'CLB', 2, 'Gcash', '09638223912', 3000.00, 3000.00, 3000.00, 0.00, NULL, 'Completed', 'Top-up CS20261109052213395472', 61, 1, '2026-11-09 05:22:13', '2026-11-09 01:17:20'),
(4, 'CS20261109094228231470', 5, 'CLB', 2, 'Gcash', '09638223912', 3000.00, 3000.00, 3000.00, 0.00, NULL, 'Completed', 'Top-up CS20261109094228231470', 62, 1, '2026-11-09 09:42:28', '2026-11-09 01:43:22'),
(5, 'CS20261109095259996739', 5, 'CLB', 2, 'Gcash', '09638223912', 3000.00, 3000.00, 3000.00, 0.00, NULL, 'Completed', 'Top-up CS20261109095259996739', 64, 1, '2026-11-09 09:52:59', '2026-11-09 01:53:11'),
(6, 'CS20261109104311264306', 7, 'CLP', 2, 'Gcash', '09638223912', 3000.00, 3000.00, 3000.00, 0.00, NULL, 'Completed', 'Top-up CS20261109104311264306', 68, 1, '2026-11-09 10:43:11', '2026-11-09 02:43:28'),
(7, 'CS20261120072923418416', 7, 'CLP', 2, 'Gcash', '09638223912', 3000.00, 3000.00, 3000.00, 0.00, NULL, 'Completed', 'Top-up CS20261120072923418416', 123, 1, '2026-11-20 07:29:23', '2026-11-19 23:29:51'),
(8, 'CS20261126035318950187', 7, 'CLP', 2, 'Gcash', '09638223912', 100.00, 100.00, 100.00, 0.00, NULL, 'Completed', 'Top-up CS20261126035318950187', 142, 1, '2026-11-26 03:53:18', '2026-11-25 21:14:28'),
(9, 'CS20261214023857739839', 5, 'CLB', 2, 'Gcash', '09638223912', 20.00, 20.00, 20.00, 0.00, NULL, 'Completed', 'Top-up CS20261214023857739839', 329, 1, '2026-12-14 02:38:57', '2026-12-13 18:39:16'),
(10, 'CS20261214024315319482', 5, 'CLB', 2, 'Gcash', '09638223912', 10.00, NULL, NULL, 0.00, 'uploads/topup-proofs/d219e25724ef44a011ec657a7e4454a3.jpg', 'Pending', NULL, NULL, NULL, '2026-12-14 02:43:15', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `role_id` tinyint(3) UNSIGNED NOT NULL,
  `parent_user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `organizational_unit_id` bigint(20) UNSIGNED DEFAULT NULL,
  `email` varchar(190) NOT NULL,
  `phone` varchar(32) DEFAULT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `login_pin_hash` varchar(255) DEFAULT NULL,
  `login_pin` varchar(6) DEFAULT NULL,
  `debit_pin_hash` varchar(255) DEFAULT NULL,
  `debit_pin` varchar(6) DEFAULT NULL,
  `first_name` varchar(80) NOT NULL,
  `middle_name` varchar(80) DEFAULT NULL,
  `last_name` varchar(80) NOT NULL,
  `birthdate` date DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `status` enum('Pending','Active','Suspended','Disabled') NOT NULL DEFAULT 'Pending',
  `email_verified_at` datetime DEFAULT NULL,
  `created_by` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `role_id`, `parent_user_id`, `organizational_unit_id`, `email`, `phone`, `photo_path`, `password_hash`, `login_pin_hash`, `login_pin`, `debit_pin_hash`, `debit_pin`, `first_name`, `middle_name`, `last_name`, `birthdate`, `address`, `status`, `email_verified_at`, `created_by`, `created_at`, `updated_at`) VALUES
(1, 1, NULL, NULL, 'khamyrbautista@gmail.com', NULL, NULL, '$2y$10$P0UKmecvooF741nXeD0jPOxtDEtSUKt0CtdV4njkWD9i4tmUr2EQG', '$2y$10$nkRFy3ut2Glg2xoNb9inqOYop7aT6Lg/m9jLTGnEx83ENdVG6Xmym', '296999', '$2y$10$fQg7q6ADWocMD0p/jBk7deUCDDbar7VNshGzDEvhZntDRk/s.5qDu', '633849', 'Khamyr', NULL, 'Araño', NULL, NULL, 'Active', '2026-10-28 10:11:07', NULL, '2026-10-28 10:11:07', '2026-12-11 07:02:16'),
(3, 2, 1, 2, 'calipayraymart@yahoo.com', '6545646545', NULL, '$2y$10$QRg0Ks.9JKtv8XlN1G6wpuX3Mv/rzoJXq8MMbrCnDVJbo1.5RadkC', '$2y$10$Y7B56v36kIoqnxDJxYf/3OUR3vyQEjDXVQDiDqxN7qOgw5Ko8ORJW', '163072', '$2y$10$rWXwSfrVJJQd9jRlj96mZ.pMo34wIabYDdGLIdRzlhgIveiDJ73yO', '784587', 'Raymart', NULL, 'Calipay', NULL, NULL, 'Active', '2026-10-29 03:50:50', 1, '2026-10-29 03:50:50', '2026-12-11 06:56:45'),
(5, 5, 1, 1, 'darth.khamyr@gmail.com', '09638271271', 'uploads/profiles/1f86f2e2d9ea11a97cc616c497df8027.jpg', '$2y$10$Dx/OFsG06ZNne5fHM0LuxO8M6ZDWt0OFo.UtsAGx8gYLbFX8Sj8Ce', '$2y$10$cahdKQMDavGYCBk9OQ3el.RPQmsew5hMLSuvoinz/ETHhZ9/Rj5lS', '720884', '$2y$10$chjEEWlI1xtgYEMU9F2xxuxTtce8ukuJMYkBj6US9Eth9j3YWOZ7u', '372136', 'Khamyr', NULL, 'Araño', NULL, NULL, 'Active', '2026-10-29 04:08:44', 1, '2026-10-29 04:08:44', '2026-12-11 06:48:12'),
(6, 3, 3, 2, 'r@gmail.com', '123124234', NULL, '$2y$10$ZZiuFgU9x/ZwCu7gtOj/YeXg4CYe4PZpKoIh2Zo/G/40dmk8ntnSe', '$2y$10$sb4yW02zepvi5d0Upyh90.VrDkbBvB047huYNhwEuEj9tz18JiZ32', '227012', '$2y$10$Ty19qdhUPHMUdB5E50VKn.gFN3OO5neMz1kOhAdeQhqZNc5Cyj0au', '118822', 'Boyet', NULL, 'Abunda', NULL, NULL, 'Active', '2026-10-29 07:09:00', 3, '2026-10-29 07:09:00', '2026-12-11 06:56:45'),
(7, 4, 1, 1, 'k@gmail.com', '656565', 'uploads/profiles/8fc77cddac409961d56d17e1e3cc3a8d.jpg', '$2y$10$poHKp7XMfjJj0pMQ4D42/Oc4pDX11yJVRNHs39xNKhv/LzHGRgPyS', '$2y$10$Cb4x8tmmEOLUHxWpGyQlUeLKtTrM80JSwI1xxkA2/Topz5Bm2RI7y', '579992', '$2y$10$Y9JDCFb4./rzsTpsy97X9edYK8bKBKcF/DRI/HWVf4SBSf202pB3e', '119497', 'Boyet', NULL, 'Abunda', NULL, NULL, 'Active', '2026-10-29 11:03:50', 1, '2026-10-29 11:03:50', '2026-12-11 06:48:17'),
(27, 3, 1, 1, 'a@gmail.com', '0931454511', 'uploads/profiles/6abc4be224772890c6e3efc8b14abd53.jpg', '$2y$10$OqmEapNCVz./u9u2HKuXfOL8chrzGgudU908WmC3U7U9U4ouoMfli', '$2y$10$UAI6g2ysEJdmpDQ//rdip./2CbT5Ra4pm1iamUXSkSbrZL9qrY.US', '078676', '$2y$10$3Y/DNYKKmesNGFbCFf3VruyJj3Nv0h3FJSc/9zvNkJKkLoQLNRtV6', '308461', 'aaa', NULL, 'aasa', NULL, NULL, 'Active', '2026-11-06 09:20:02', 1, '2026-11-06 09:20:02', '2026-12-11 06:56:45'),
(30, 23, 1, 3, 'n@gmail.com', 'dfgdfdfsgdf', 'uploads/profiles/30cf9bfa062923baa85153d765639506.jpg', '$2y$10$6wDjJGs.xj2YEvbvZiXuaOfaG5QW48yHCoPtKE0h0EFiPUWBFceKu', '$2y$10$jnmf4110jKF2MpLbpA1WX.XBynAQy8B2KbBKjpAv2lSFJ3fZb5rua', '139103', '$2y$10$T9jbAB2Epr2mEJkkbRrMoe5zfwje1T5ubpxX7LpVILfgBlNCkFV52', '528012', 'dsfdsf', NULL, 'dfsgfdsg', NULL, NULL, 'Suspended', '2026-11-24 06:33:05', 1, '2026-11-24 06:33:05', '2026-12-11 06:56:46'),
(31, 5, 1, 1, 'c@gmail.com', '09636569598', NULL, '$2y$10$rFMqjBdAnHiu02obXPMzhOmUQ9xBomg9yCfXjmGubLA/J8PEPMR92', '$2y$10$psCuTcg1COeTX0E7MOlNYOnzn9f1ZrB1Lqfz3dUXuhTQv3IGbl8WW', '500549', '$2y$10$65oqtt8XoWsUq3D5345SDeYRWltprU6.TUKTMzWAm9F7H8X6K23Pa', '407835', 'dsfsd', NULL, 'dsfdsf', NULL, NULL, 'Active', '2026-12-07 04:12:27', 1, '2026-12-07 04:12:25', '2026-12-11 06:56:46'),
(32, 23, 1, 4, 'e@gmail.com', 'sfdsdfsd', NULL, '$2y$10$rTGPdApSM/j9AK0xGLFHkOVIkUmROQCPomKXoaTitDKJBH5aI4i1O', '$2y$10$8FLKmgWXMrrwmL5n9W8ZaO/qtvUqwmbPvfwiGg1r0ZUiGD10gq5rS', '178179', '$2y$10$krE2nZIaUe49qkGQeRiiqe7cNsWIRtVYt.q4AYWy5VsCo4mYPMWoy', '761756', 'sdsada', NULL, 'sdfsdfs', NULL, NULL, 'Active', '2026-12-07 06:34:37', 1, '2026-12-07 06:34:37', '2026-12-11 06:56:46'),
(33, 5, 1, 4, 'rbv@gmail.com', '09633896565', NULL, '$2y$10$M.F4WqTZl1ML3yhNE5yxXeaCZ2rqiXznwVo2VsJRoGSJhq1lil8e2', '$2y$10$6EUpbREZdh9YrbwGL1WoY.oYEAKt28MARYZ.0bVolmsohxiBalA4W', '713462', '$2y$10$dYZ5Q6mXh4gZ9kyJ42Fjiu.m9ojgTpfwD9DppUCMwS4g9ixJIvbfu', '891911', 'RBV', NULL, 'RBV', NULL, NULL, 'Active', '2026-12-09 06:36:24', 1, '2026-12-09 06:34:42', '2026-12-11 06:47:35');

-- --------------------------------------------------------

--
-- Table structure for table `user_notice_sounds`
--

CREATE TABLE `user_notice_sounds` (
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `success_path` varchar(255) DEFAULT NULL,
  `success_upload_path` varchar(255) DEFAULT NULL,
  `revert_path` varchar(255) DEFAULT NULL,
  `revert_upload_path` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `vehicles`
--

CREATE TABLE `vehicles` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `rider_user_id` bigint(20) UNSIGNED NOT NULL,
  `make` varchar(80) NOT NULL,
  `model` varchar(80) NOT NULL,
  `year_model` smallint(5) UNSIGNED DEFAULT NULL,
  `color` varchar(50) NOT NULL,
  `plate_number` varchar(32) NOT NULL,
  `registration_valid_until` date DEFAULT NULL,
  `serial_number` varchar(80) DEFAULT NULL,
  `vehicle_type` varchar(80) NOT NULL DEFAULT 'Motorcycle',
  `photo_path` varchar(255) DEFAULT NULL,
  `photo_front_path` varchar(255) DEFAULT NULL,
  `photo_left_path` varchar(255) DEFAULT NULL,
  `photo_right_path` varchar(255) DEFAULT NULL,
  `photo_back_path` varchar(255) DEFAULT NULL,
  `approval_status` enum('Pending Approval','Approved','Rejected') NOT NULL DEFAULT 'Pending Approval',
  `approved_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `vehicles`
--

INSERT INTO `vehicles` (`id`, `rider_user_id`, `make`, `model`, `year_model`, `color`, `plate_number`, `registration_valid_until`, `serial_number`, `vehicle_type`, `photo_path`, `photo_front_path`, `photo_left_path`, `photo_right_path`, `photo_back_path`, `approval_status`, `approved_at`, `created_at`) VALUES
(1, 7, 'Erer', 'dfgdfg', NULL, 'Pink', '21321DFS', NULL, NULL, 'Motorcycle', 'uploads/vehicles/1a057d521be0130174ac3f954da047a9.jpg', NULL, NULL, NULL, NULL, 'Approved', '2026-11-24 06:26:26', '2026-10-31 07:53:56'),
(2, 7, 'sdfsd', 'rtert', NULL, 'Blue', '3454323', NULL, NULL, 'Motorcycle', 'uploads/vehicles/5d735cc53c5649ac5efdb8a09002fa78.jpg', NULL, NULL, NULL, NULL, 'Approved', '2026-11-24 06:25:35', '2026-10-31 08:39:42'),
(3, 7, 'sdfsd', 'dfgdf', NULL, 'Pink', 'GDGSDFGSD', NULL, NULL, 'Motorcycle', 'uploads/vehicles/4444edc250787b9f77b0a9873a62cded.jpg', NULL, NULL, NULL, NULL, 'Approved', '2026-10-31 09:26:33', '2026-10-31 09:25:58'),
(4, 5, 'jsdkasdas', 'dkasfjsdkfj', 2021, 'Not specified', 'SLDFKLSDKFSD', '2027-12-22', NULL, 'Motorcycle', 'uploads/vehicles/dd7b59a6386c3b7ab56f911b1100d51d.jpg', 'uploads/vehicles/dd7b59a6386c3b7ab56f911b1100d51d.jpg', 'uploads/vehicles/f5299a04006f20498e9efc6d8063e936.jpg', 'uploads/vehicles/75e2e5da395ab76544d5308069d9d8d6.jpg', 'uploads/vehicles/deb357234d21b5f2b06f7745f63afe22.jpg', 'Pending Approval', NULL, '2026-11-27 08:25:28');

-- --------------------------------------------------------

--
-- Table structure for table `vehicle_types`
--

CREATE TABLE `vehicle_types` (
  `name` varchar(80) NOT NULL,
  `sort_order` smallint(5) UNSIGNED NOT NULL DEFAULT 100,
  `created_by` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `vehicle_types`
--

INSERT INTO `vehicle_types` (`name`, `sort_order`, `created_by`, `created_at`) VALUES
('Car/Taxi', 20, NULL, '2026-11-26 05:34:47'),
('Helicopter', 100, 1, '2026-12-07 04:09:06'),
('Motorcycle', 10, NULL, '2026-11-26 05:34:47'),
('Tricycle', 100, 1, '2026-11-26 05:36:12');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `account_activation_tokens`
--
ALTER TABLE `account_activation_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_activation_token_hash` (`token_hash`),
  ADD KEY `idx_activation_user_expiry` (`user_id`,`expires_at`);

--
-- Indexes for table `account_relationships`
--
ALTER TABLE `account_relationships`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_account_relationship` (`parent_user_id`,`child_user_id`),
  ADD KEY `fk_relationship_child` (`child_user_id`);

--
-- Indexes for table `admin_audit_logs`
--
ALTER TABLE `admin_audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_admin_audit_actor_time` (`actor_user_id`,`created_at`),
  ADD KEY `idx_admin_audit_entity` (`entity_type`,`entity_id`);

--
-- Indexes for table `admin_registration_state`
--
ALTER TABLE `admin_registration_state`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_admin_registration_user` (`admin_user_id`);

--
-- Indexes for table `auth_login_attempts`
--
ALTER TABLE `auth_login_attempts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_login_attempts_window` (`identity_hash`,`ip_hash`,`attempted_at`),
  ADD KEY `idx_login_attempts_ip_window` (`ip_hash`,`attempted_at`);

--
-- Indexes for table `auth_sessions`
--
ALTER TABLE `auth_sessions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_sessions_token_hash` (`token_hash`),
  ADD KEY `idx_sessions_user_expiry` (`user_id`,`expires_at`);

--
-- Indexes for table `bank_accounts`
--
ALTER TABLE `bank_accounts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_bank_financial_account` (`financial_account_id`);

--
-- Indexes for table `bank_reconciliations`
--
ALTER TABLE `bank_reconciliations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_reconciliation_reference` (`bank_account_id`,`statement_reference`),
  ADD KEY `fk_reconciliation_user` (`reconciled_by`);

--
-- Indexes for table `bnk_debts`
--
ALTER TABLE `bnk_debts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_debt_reference` (`reference`),
  ADD KEY `idx_debt_status_due` (`status`,`due_date`),
  ADD KEY `fk_debt_creator` (`created_by`);

--
-- Indexes for table `commuter_profiles`
--
ALTER TABLE `commuter_profiles`
  ADD PRIMARY KEY (`user_id`);

--
-- Indexes for table `commuter_saved_places`
--
ALTER TABLE `commuter_saved_places`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_commuter_saved_place_name` (`user_id`,`name`),
  ADD KEY `idx_commuter_saved_places_user` (`user_id`);

--
-- Indexes for table `conversations`
--
ALTER TABLE `conversations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_conversation_participants` (`commuter_user_id`,`rider_user_id`),
  ADD KEY `fk_conversation_rider` (`rider_user_id`);

--
-- Indexes for table `conversation_messages`
--
ALTER TABLE `conversation_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_conversation_messages_time` (`conversation_id`,`created_at`,`id`),
  ADD KEY `fk_conversation_message_sender` (`sender_user_id`);

--
-- Indexes for table `conversation_message_reads`
--
ALTER TABLE `conversation_message_reads`
  ADD PRIMARY KEY (`conversation_id`,`user_id`),
  ADD KEY `fk_conversation_read_user` (`user_id`);

--
-- Indexes for table `current_locations`
--
ALTER TABLE `current_locations`
  ADD PRIMARY KEY (`user_id`),
  ADD KEY `idx_locations_freshness` (`recorded_at`);

--
-- Indexes for table `dashboard_customization_settings`
--
ALTER TABLE `dashboard_customization_settings`
  ADD PRIMARY KEY (`role`),
  ADD KEY `fk_dashboard_customization_updater` (`updated_by`);

--
-- Indexes for table `debt_payments`
--
ALTER TABLE `debt_payments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_debt_payment_reference` (`reference`),
  ADD KEY `fk_debt_payment_debt` (`debt_id`),
  ADD KEY `fk_debt_payment_user` (`recorded_by`);

--
-- Indexes for table `financial_accounts`
--
ALTER TABLE `financial_accounts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_financial_account_owner` (`owner_user_id`,`status`);

--
-- Indexes for table `financial_approvals`
--
ALTER TABLE `financial_approvals`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_financial_approval` (`transaction_id`,`approver_user_id`),
  ADD KEY `fk_approval_user` (`approver_user_id`);

--
-- Indexes for table `financial_audit_logs`
--
ALTER TABLE `financial_audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_financial_audit_actor_time` (`actor_user_id`,`created_at`),
  ADD KEY `fk_financial_audit_transaction` (`transaction_id`);

--
-- Indexes for table `financial_transactions`
--
ALTER TABLE `financial_transactions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_financial_reference` (`reference`),
  ADD UNIQUE KEY `uq_financial_idempotency` (`initiated_by`,`idempotency_key`),
  ADD UNIQUE KEY `uq_financial_external_reference` (`external_reference`),
  ADD KEY `idx_financial_status_time` (`status`,`created_at`),
  ADD KEY `idx_financial_accounts` (`source_account_id`,`destination_account_id`),
  ADD KEY `fk_transaction_destination` (`destination_account_id`),
  ADD KEY `fk_transaction_approver` (`approved_by`);

--
-- Indexes for table `fund_requests`
--
ALTER TABLE `fund_requests`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_fund_request_reference` (`reference`),
  ADD UNIQUE KEY `uq_fund_request_idempotency` (`requested_by`,`idempotency_key`),
  ADD KEY `idx_fund_request_status` (`status`,`created_at`),
  ADD KEY `fk_fund_request_account` (`requesting_account_id`),
  ADD KEY `fk_fund_request_source` (`intended_source_account_id`),
  ADD KEY `fk_fund_request_decider` (`decided_by`);

--
-- Indexes for table `ledger_entries`
--
ALTER TABLE `ledger_entries`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ledger_tx_account_type` (`transaction_id`,`account_id`,`entry_type`),
  ADD KEY `idx_ledger_account_time` (`account_id`,`created_at`);

--
-- Indexes for table `location_history`
--
ALTER TABLE `location_history`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_location_history_user_time` (`user_id`,`recorded_at`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_notifications_user_time` (`user_id`,`created_at`);

--
-- Indexes for table `organizational_units`
--
ALTER TABLE `organizational_units`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_units_parent` (`parent_unit_id`),
  ADD KEY `fk_units_organization` (`organization_id`);

--
-- Indexes for table `organizations`
--
ALTER TABLE `organizations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `permissions`
--
ALTER TABLE `permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_permissions_name` (`name`);

--
-- Indexes for table `point_balances`
--
ALTER TABLE `point_balances`
  ADD PRIMARY KEY (`user_id`,`account_role`);

--
-- Indexes for table `point_transactions`
--
ALTER TABLE `point_transactions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_point_reverts` (`reverts_transaction_id`),
  ADD UNIQUE KEY `uq_point_ride_charge` (`ride_id`,`user_id`,`account_role`,`kind`),
  ADD KEY `idx_point_transactions_user_time` (`user_id`,`created_at`),
  ADD KEY `fk_point_transaction_creator` (`created_by`);

--
-- Indexes for table `rider_profiles`
--
ALTER TABLE `rider_profiles`
  ADD PRIMARY KEY (`user_id`),
  ADD KEY `fk_rider_approver` (`approved_by`),
  ADD KEY `fk_rider_area` (`service_area_id`);

--
-- Indexes for table `rider_registration_applications`
--
ALTER TABLE `rider_registration_applications`
  ADD PRIMARY KEY (`user_id`),
  ADD KEY `idx_rider_applications_status` (`status`,`created_at`),
  ADD KEY `fk_rider_application_reviewer` (`reviewed_by`);

--
-- Indexes for table `rider_request_rejections`
--
ALTER TABLE `rider_request_rejections`
  ADD PRIMARY KEY (`ride_request_id`,`rider_user_id`),
  ADD KEY `fk_request_rejection_rider` (`rider_user_id`);

--
-- Indexes for table `rides`
--
ALTER TABLE `rides`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ride_request` (`request_id`),
  ADD KEY `idx_rides_rider_status` (`rider_user_id`,`status`),
  ADD KEY `idx_rides_commuter_status` (`commuter_user_id`,`status`);

--
-- Indexes for table `ride_commission_settings`
--
ALTER TABLE `ride_commission_settings`
  ADD PRIMARY KEY (`vehicle_type`),
  ADD KEY `fk_commission_updater` (`updated_by`);

--
-- Indexes for table `ride_messages`
--
ALTER TABLE `ride_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_ride_messages_ride_time` (`ride_id`,`created_at`,`id`),
  ADD KEY `fk_ride_message_sender` (`sender_user_id`);

--
-- Indexes for table `ride_message_reads`
--
ALTER TABLE `ride_message_reads`
  ADD PRIMARY KEY (`ride_id`,`user_id`),
  ADD KEY `fk_ride_message_read_user` (`user_id`);

--
-- Indexes for table `ride_ratings`
--
ALTER TABLE `ride_ratings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ride_rating` (`ride_id`),
  ADD KEY `idx_ride_ratings_rider` (`rider_user_id`),
  ADD KEY `fk_ride_rating_commuter` (`commuter_user_id`);

--
-- Indexes for table `ride_requests`
--
ALTER TABLE `ride_requests`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_ride_request_idempotency` (`commuter_user_id`,`idempotency_key`),
  ADD KEY `idx_ride_request_match` (`status`,`service_area_id`,`created_at`),
  ADD KEY `fk_ride_request_area` (`service_area_id`),
  ADD KEY `idx_ride_request_selected_rider` (`selected_rider_user_id`,`status`),
  ADD KEY `idx_ride_request_scheduled` (`status`,`scheduled_pickup_at`);

--
-- Indexes for table `ride_status_history`
--
ALTER TABLE `ride_status_history`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_ride_history_ride_time` (`ride_id`,`created_at`),
  ADD KEY `fk_ride_history_user` (`changed_by`);

--
-- Indexes for table `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_roles_name` (`name`);

--
-- Indexes for table `role_permissions`
--
ALTER TABLE `role_permissions`
  ADD PRIMARY KEY (`role_id`,`permission_id`),
  ADD KEY `fk_role_permissions_permission` (`permission_id`);

--
-- Indexes for table `service_areas`
--
ALTER TABLE `service_areas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_service_area_unit` (`organizational_unit_id`);

--
-- Indexes for table `topup_channels`
--
ALTER TABLE `topup_channels`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `topup_point_settings`
--
ALTER TABLE `topup_point_settings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_topup_point_settings_updater` (`updated_by`);

--
-- Indexes for table `topup_requests`
--
ALTER TABLE `topup_requests`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_topup_reference` (`reference`),
  ADD KEY `idx_topup_user_time` (`user_id`,`created_at`),
  ADD KEY `idx_topup_status` (`status`),
  ADD KEY `fk_topup_channel` (`channel_id`),
  ADD KEY `fk_topup_decider` (`decided_by`),
  ADD KEY `fk_topup_transaction` (`point_transaction_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_users_email` (`email`),
  ADD KEY `idx_users_role_status` (`role_id`,`status`),
  ADD KEY `idx_users_parent` (`parent_user_id`),
  ADD KEY `idx_users_unit` (`organizational_unit_id`),
  ADD KEY `fk_users_creator` (`created_by`);

--
-- Indexes for table `user_notice_sounds`
--
ALTER TABLE `user_notice_sounds`
  ADD PRIMARY KEY (`user_id`);

--
-- Indexes for table `vehicles`
--
ALTER TABLE `vehicles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_vehicle_plate` (`plate_number`),
  ADD KEY `idx_vehicles_rider` (`rider_user_id`);

--
-- Indexes for table `vehicle_types`
--
ALTER TABLE `vehicle_types`
  ADD PRIMARY KEY (`name`),
  ADD KEY `fk_vehicle_type_creator` (`created_by`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `account_activation_tokens`
--
ALTER TABLE `account_activation_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `account_relationships`
--
ALTER TABLE `account_relationships`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `admin_audit_logs`
--
ALTER TABLE `admin_audit_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=120;

--
-- AUTO_INCREMENT for table `auth_login_attempts`
--
ALTER TABLE `auth_login_attempts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=485;

--
-- AUTO_INCREMENT for table `auth_sessions`
--
ALTER TABLE `auth_sessions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=504;

--
-- AUTO_INCREMENT for table `bank_accounts`
--
ALTER TABLE `bank_accounts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `bank_reconciliations`
--
ALTER TABLE `bank_reconciliations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `bnk_debts`
--
ALTER TABLE `bnk_debts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `commuter_saved_places`
--
ALTER TABLE `commuter_saved_places`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=44;

--
-- AUTO_INCREMENT for table `conversations`
--
ALTER TABLE `conversations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `conversation_messages`
--
ALTER TABLE `conversation_messages`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

--
-- AUTO_INCREMENT for table `debt_payments`
--
ALTER TABLE `debt_payments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `financial_accounts`
--
ALTER TABLE `financial_accounts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `financial_approvals`
--
ALTER TABLE `financial_approvals`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `financial_audit_logs`
--
ALTER TABLE `financial_audit_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `financial_transactions`
--
ALTER TABLE `financial_transactions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `fund_requests`
--
ALTER TABLE `fund_requests`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `ledger_entries`
--
ALTER TABLE `ledger_entries`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `location_history`
--
ALTER TABLE `location_history`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1056;

--
-- AUTO_INCREMENT for table `organizational_units`
--
ALTER TABLE `organizational_units`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `organizations`
--
ALTER TABLE `organizations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `permissions`
--
ALTER TABLE `permissions`
  MODIFY `id` smallint(5) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=51;

--
-- AUTO_INCREMENT for table `point_transactions`
--
ALTER TABLE `point_transactions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=330;

--
-- AUTO_INCREMENT for table `rides`
--
ALTER TABLE `rides`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=176;

--
-- AUTO_INCREMENT for table `ride_messages`
--
ALTER TABLE `ride_messages`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `ride_ratings`
--
ALTER TABLE `ride_ratings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `ride_requests`
--
ALTER TABLE `ride_requests`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=271;

--
-- AUTO_INCREMENT for table `ride_status_history`
--
ALTER TABLE `ride_status_history`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=512;

--
-- AUTO_INCREMENT for table `roles`
--
ALTER TABLE `roles`
  MODIFY `id` tinyint(3) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `service_areas`
--
ALTER TABLE `service_areas`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `topup_channels`
--
ALTER TABLE `topup_channels`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `topup_requests`
--
ALTER TABLE `topup_requests`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- AUTO_INCREMENT for table `vehicles`
--
ALTER TABLE `vehicles`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `account_activation_tokens`
--
ALTER TABLE `account_activation_tokens`
  ADD CONSTRAINT `fk_activation_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `account_relationships`
--
ALTER TABLE `account_relationships`
  ADD CONSTRAINT `fk_relationship_child` FOREIGN KEY (`child_user_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_relationship_parent` FOREIGN KEY (`parent_user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `admin_audit_logs`
--
ALTER TABLE `admin_audit_logs`
  ADD CONSTRAINT `fk_admin_audit_actor` FOREIGN KEY (`actor_user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `admin_registration_state`
--
ALTER TABLE `admin_registration_state`
  ADD CONSTRAINT `fk_admin_registration_user` FOREIGN KEY (`admin_user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `auth_sessions`
--
ALTER TABLE `auth_sessions`
  ADD CONSTRAINT `fk_sessions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `bank_accounts`
--
ALTER TABLE `bank_accounts`
  ADD CONSTRAINT `fk_bank_financial_account` FOREIGN KEY (`financial_account_id`) REFERENCES `financial_accounts` (`id`);

--
-- Constraints for table `bank_reconciliations`
--
ALTER TABLE `bank_reconciliations`
  ADD CONSTRAINT `fk_reconciliation_bank` FOREIGN KEY (`bank_account_id`) REFERENCES `bank_accounts` (`id`),
  ADD CONSTRAINT `fk_reconciliation_user` FOREIGN KEY (`reconciled_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `bnk_debts`
--
ALTER TABLE `bnk_debts`
  ADD CONSTRAINT `fk_debt_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `commuter_profiles`
--
ALTER TABLE `commuter_profiles`
  ADD CONSTRAINT `fk_commuter_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `commuter_saved_places`
--
ALTER TABLE `commuter_saved_places`
  ADD CONSTRAINT `fk_commuter_saved_places_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `conversations`
--
ALTER TABLE `conversations`
  ADD CONSTRAINT `fk_conversation_commuter` FOREIGN KEY (`commuter_user_id`) REFERENCES `commuter_profiles` (`user_id`),
  ADD CONSTRAINT `fk_conversation_rider` FOREIGN KEY (`rider_user_id`) REFERENCES `rider_profiles` (`user_id`);

--
-- Constraints for table `conversation_messages`
--
ALTER TABLE `conversation_messages`
  ADD CONSTRAINT `fk_conversation_message_conversation` FOREIGN KEY (`conversation_id`) REFERENCES `conversations` (`id`),
  ADD CONSTRAINT `fk_conversation_message_sender` FOREIGN KEY (`sender_user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `conversation_message_reads`
--
ALTER TABLE `conversation_message_reads`
  ADD CONSTRAINT `fk_conversation_read_conversation` FOREIGN KEY (`conversation_id`) REFERENCES `conversations` (`id`),
  ADD CONSTRAINT `fk_conversation_read_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `current_locations`
--
ALTER TABLE `current_locations`
  ADD CONSTRAINT `fk_current_location_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `dashboard_customization_settings`
--
ALTER TABLE `dashboard_customization_settings`
  ADD CONSTRAINT `fk_dashboard_customization_updater` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `debt_payments`
--
ALTER TABLE `debt_payments`
  ADD CONSTRAINT `fk_debt_payment_debt` FOREIGN KEY (`debt_id`) REFERENCES `bnk_debts` (`id`),
  ADD CONSTRAINT `fk_debt_payment_user` FOREIGN KEY (`recorded_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `financial_accounts`
--
ALTER TABLE `financial_accounts`
  ADD CONSTRAINT `fk_financial_account_owner` FOREIGN KEY (`owner_user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `financial_approvals`
--
ALTER TABLE `financial_approvals`
  ADD CONSTRAINT `fk_approval_transaction` FOREIGN KEY (`transaction_id`) REFERENCES `financial_transactions` (`id`),
  ADD CONSTRAINT `fk_approval_user` FOREIGN KEY (`approver_user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `financial_audit_logs`
--
ALTER TABLE `financial_audit_logs`
  ADD CONSTRAINT `fk_financial_audit_actor` FOREIGN KEY (`actor_user_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_financial_audit_transaction` FOREIGN KEY (`transaction_id`) REFERENCES `financial_transactions` (`id`);

--
-- Constraints for table `financial_transactions`
--
ALTER TABLE `financial_transactions`
  ADD CONSTRAINT `fk_transaction_approver` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_transaction_destination` FOREIGN KEY (`destination_account_id`) REFERENCES `financial_accounts` (`id`),
  ADD CONSTRAINT `fk_transaction_initiator` FOREIGN KEY (`initiated_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_transaction_source` FOREIGN KEY (`source_account_id`) REFERENCES `financial_accounts` (`id`);

--
-- Constraints for table `fund_requests`
--
ALTER TABLE `fund_requests`
  ADD CONSTRAINT `fk_fund_request_account` FOREIGN KEY (`requesting_account_id`) REFERENCES `financial_accounts` (`id`),
  ADD CONSTRAINT `fk_fund_request_decider` FOREIGN KEY (`decided_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_fund_request_source` FOREIGN KEY (`intended_source_account_id`) REFERENCES `financial_accounts` (`id`),
  ADD CONSTRAINT `fk_fund_request_user` FOREIGN KEY (`requested_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `ledger_entries`
--
ALTER TABLE `ledger_entries`
  ADD CONSTRAINT `fk_ledger_account` FOREIGN KEY (`account_id`) REFERENCES `financial_accounts` (`id`),
  ADD CONSTRAINT `fk_ledger_transaction` FOREIGN KEY (`transaction_id`) REFERENCES `financial_transactions` (`id`);

--
-- Constraints for table `location_history`
--
ALTER TABLE `location_history`
  ADD CONSTRAINT `fk_location_history_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `fk_notification_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `organizational_units`
--
ALTER TABLE `organizational_units`
  ADD CONSTRAINT `fk_units_organization` FOREIGN KEY (`organization_id`) REFERENCES `organizations` (`id`),
  ADD CONSTRAINT `fk_units_parent` FOREIGN KEY (`parent_unit_id`) REFERENCES `organizational_units` (`id`);

--
-- Constraints for table `point_balances`
--
ALTER TABLE `point_balances`
  ADD CONSTRAINT `fk_point_balance_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `point_transactions`
--
ALTER TABLE `point_transactions`
  ADD CONSTRAINT `fk_point_transaction_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_point_transaction_reverted` FOREIGN KEY (`reverts_transaction_id`) REFERENCES `point_transactions` (`id`),
  ADD CONSTRAINT `fk_point_transaction_ride` FOREIGN KEY (`ride_id`) REFERENCES `rides` (`id`),
  ADD CONSTRAINT `fk_point_transaction_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `rider_profiles`
--
ALTER TABLE `rider_profiles`
  ADD CONSTRAINT `fk_rider_approver` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_rider_area` FOREIGN KEY (`service_area_id`) REFERENCES `service_areas` (`id`),
  ADD CONSTRAINT `fk_rider_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `rider_registration_applications`
--
ALTER TABLE `rider_registration_applications`
  ADD CONSTRAINT `fk_rider_application_reviewer` FOREIGN KEY (`reviewed_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_rider_application_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `rider_request_rejections`
--
ALTER TABLE `rider_request_rejections`
  ADD CONSTRAINT `fk_request_rejection_request` FOREIGN KEY (`ride_request_id`) REFERENCES `ride_requests` (`id`),
  ADD CONSTRAINT `fk_request_rejection_rider` FOREIGN KEY (`rider_user_id`) REFERENCES `rider_profiles` (`user_id`);

--
-- Constraints for table `rides`
--
ALTER TABLE `rides`
  ADD CONSTRAINT `fk_ride_commuter` FOREIGN KEY (`commuter_user_id`) REFERENCES `commuter_profiles` (`user_id`),
  ADD CONSTRAINT `fk_ride_request` FOREIGN KEY (`request_id`) REFERENCES `ride_requests` (`id`),
  ADD CONSTRAINT `fk_ride_rider` FOREIGN KEY (`rider_user_id`) REFERENCES `rider_profiles` (`user_id`);

--
-- Constraints for table `ride_commission_settings`
--
ALTER TABLE `ride_commission_settings`
  ADD CONSTRAINT `fk_commission_updater` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `ride_messages`
--
ALTER TABLE `ride_messages`
  ADD CONSTRAINT `fk_ride_message_ride` FOREIGN KEY (`ride_id`) REFERENCES `rides` (`id`),
  ADD CONSTRAINT `fk_ride_message_sender` FOREIGN KEY (`sender_user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `ride_message_reads`
--
ALTER TABLE `ride_message_reads`
  ADD CONSTRAINT `fk_ride_message_read_ride` FOREIGN KEY (`ride_id`) REFERENCES `rides` (`id`),
  ADD CONSTRAINT `fk_ride_message_read_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `ride_ratings`
--
ALTER TABLE `ride_ratings`
  ADD CONSTRAINT `fk_ride_rating_commuter` FOREIGN KEY (`commuter_user_id`) REFERENCES `commuter_profiles` (`user_id`),
  ADD CONSTRAINT `fk_ride_rating_ride` FOREIGN KEY (`ride_id`) REFERENCES `rides` (`id`),
  ADD CONSTRAINT `fk_ride_rating_rider` FOREIGN KEY (`rider_user_id`) REFERENCES `rider_profiles` (`user_id`);

--
-- Constraints for table `ride_requests`
--
ALTER TABLE `ride_requests`
  ADD CONSTRAINT `fk_ride_request_area` FOREIGN KEY (`service_area_id`) REFERENCES `service_areas` (`id`),
  ADD CONSTRAINT `fk_ride_request_commuter` FOREIGN KEY (`commuter_user_id`) REFERENCES `commuter_profiles` (`user_id`),
  ADD CONSTRAINT `fk_ride_request_selected_rider` FOREIGN KEY (`selected_rider_user_id`) REFERENCES `rider_profiles` (`user_id`);

--
-- Constraints for table `ride_status_history`
--
ALTER TABLE `ride_status_history`
  ADD CONSTRAINT `fk_ride_history_ride` FOREIGN KEY (`ride_id`) REFERENCES `rides` (`id`),
  ADD CONSTRAINT `fk_ride_history_user` FOREIGN KEY (`changed_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `role_permissions`
--
ALTER TABLE `role_permissions`
  ADD CONSTRAINT `fk_role_permissions_permission` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`),
  ADD CONSTRAINT `fk_role_permissions_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`);

--
-- Constraints for table `service_areas`
--
ALTER TABLE `service_areas`
  ADD CONSTRAINT `fk_service_area_unit` FOREIGN KEY (`organizational_unit_id`) REFERENCES `organizational_units` (`id`);

--
-- Constraints for table `topup_point_settings`
--
ALTER TABLE `topup_point_settings`
  ADD CONSTRAINT `fk_topup_point_settings_updater` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `topup_requests`
--
ALTER TABLE `topup_requests`
  ADD CONSTRAINT `fk_topup_channel` FOREIGN KEY (`channel_id`) REFERENCES `topup_channels` (`id`),
  ADD CONSTRAINT `fk_topup_decider` FOREIGN KEY (`decided_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_topup_transaction` FOREIGN KEY (`point_transaction_id`) REFERENCES `point_transactions` (`id`),
  ADD CONSTRAINT `fk_topup_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `fk_users_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_users_parent` FOREIGN KEY (`parent_user_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`),
  ADD CONSTRAINT `fk_users_unit` FOREIGN KEY (`organizational_unit_id`) REFERENCES `organizational_units` (`id`);

--
-- Constraints for table `user_notice_sounds`
--
ALTER TABLE `user_notice_sounds`
  ADD CONSTRAINT `fk_user_notice_sounds_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `vehicles`
--
ALTER TABLE `vehicles`
  ADD CONSTRAINT `fk_vehicle_rider` FOREIGN KEY (`rider_user_id`) REFERENCES `rider_profiles` (`user_id`);

--
-- Constraints for table `vehicle_types`
--
ALTER TABLE `vehicle_types`
  ADD CONSTRAINT `fk_vehicle_type_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
