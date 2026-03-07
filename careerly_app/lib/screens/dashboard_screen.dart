
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'roadmap_generate_screen.dart';
import 'roadmap_tree_page.dart';
import '../services/api_service.dart';
import 'settings_screen.dart';
import 'user_profile_screen.dart';
import 'resume_list_screen.dart';
import '../theme/app_theme.dart';


// Main DashboardScreen widget
class DashboardScreen extends StatefulWidget {
	final VoidCallback? onThemeToggle;
	final bool? isDarkMode;
	final String? userName;
	final VoidCallback? onLogout;

	const DashboardScreen({
		super.key,
		this.onThemeToggle,
		this.isDarkMode,
		this.userName,
		this.onLogout,
	});

	@override
	State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
	Map<String, dynamic>? userStats;
	List<Map<String, dynamic>>? roadmaps;
	bool isLoading = true;
	Uint8List? _profilePhoto;

	bool get _isDark => widget.isDarkMode ?? false;

	// Dark theme specific colors
	static const _darkBg = Color(0xFF0F0B14);
	static const _darkCard = Color(0xFF1A1025);
	static const _darkText = Color(0xFFF8F0F5);
	static const _darkSubtext = Color(0xFFF4A6C1);
	static const _darkAccent = Color(0xFFC77DFF);

	@override
	void initState() {
		super.initState();
		_loadData();
	}

	Future<void> _loadData() async {
		try {
			final results = await Future.wait([
				ApiService.getUserStats(),
				ApiService.getMyRoadmaps(),
				ApiService.getUserProfile(),
			]);

			final stats = results[0] as Map<String, dynamic>?;
			final roadmapsList = results[1] as List?;
			final profile = results[2] as Map<String, dynamic>?;

			Uint8List? photoBytes;
			final photoData = profile?['profilePhoto'] as String?;
			if (photoData != null && photoData.isNotEmpty) {
				try {
					final base64Str = photoData.contains(',') ? photoData.split(',').last : photoData;
					photoBytes = base64Decode(base64Str);
				} catch (_) {}
			}

			setState(() {
				userStats = stats ?? {
					'totalRoadmaps': roadmapsList?.length ?? 0,
					'completedSkills': 0,
					'totalSkills': 0,
					'completedHours': 0,
					'skillsCompletionRate': 0,
				};
				roadmaps = roadmapsList?.cast<Map<String, dynamic>>() ?? [];
				_profilePhoto = photoBytes;
				isLoading = false;
			});
		} catch (e) {
			debugPrint('API call failed: $e');
			setState(() {
				userStats = {
					'totalRoadmaps': 0,
					'completedSkills': 0,
					'totalSkills': 0,
					'completedHours': 0,
					'skillsCompletionRate': 0,
				};
				roadmaps = [];
				isLoading = false;
			});
		}
	}

	Future<void> _deleteRoadmap(String id) async {
		final confirmed = await showDialog<bool>(
			context: context,
			builder: (context) => AlertDialog(
				title: const Text('Delete Roadmap'),
				content: const Text('Are you sure you want to delete this roadmap? This action cannot be undone.'),
				actions: [
					TextButton(
						onPressed: () => Navigator.pop(context, false),
						child: const Text('Cancel'),
					),
					TextButton(
						onPressed: () => Navigator.pop(context, true),
						style: TextButton.styleFrom(foregroundColor: Colors.red),
						child: const Text('Delete'),
					),
				],
			),
		);

		if (confirmed != true) return;

		try {
			final success = await ApiService.deleteRoadmap(id);
			if (success) {
				await _loadData();
				if (mounted) {
					ScaffoldMessenger.of(context).showSnackBar(
						const SnackBar(
							content: Text('Roadmap deleted successfully'),
							backgroundColor: Colors.green,
						),
					);
				}
			} else {
				if (mounted) {
					ScaffoldMessenger.of(context).showSnackBar(
						const SnackBar(
							content: Text('Failed to delete roadmap. Please try again.'),
							backgroundColor: Colors.red,
						),
					);
				}
			}
		} catch (e) {
			debugPrint('Error deleting roadmap: $e');
			if (mounted) {
				ScaffoldMessenger.of(context).showSnackBar(
					const SnackBar(
						content: Text('An error occurred. Please try again.'),
						backgroundColor: Colors.red,
					),
				);
			}
		}
	}

	Future<void> _navigateToRoadmapGeneration() async {
		await Navigator.push(
			context,
			MaterialPageRoute(builder: (context) => const RoadmapGenerateScreen()),
		);
		_loadData();
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			backgroundColor: _isDark ? _darkBg : AppTheme.neutral50,
			appBar: _buildAppBar(),
			body: isLoading
				? Center(
						child: CircularProgressIndicator(
							valueColor: AlwaysStoppedAnimation<Color>(
								_isDark ? _darkAccent : AppTheme.primary,
							),
						),
					)
				: RefreshIndicator(
						onRefresh: _loadData,
						color: AppTheme.spectralOrange,
						child: SingleChildScrollView(
							physics: const AlwaysScrollableScrollPhysics(),
							padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
							child: Column(
								crossAxisAlignment: CrossAxisAlignment.stretch,
								children: [
									_buildWelcomeSection(),
									const SizedBox(height: 24),
									_buildStatsSection(),
									const SizedBox(height: 20),
									_buildResumeBuilderSection(),
									const SizedBox(height: 28),
									_buildRoadmapsSection(),
								],
							),
						),
					),
		);
	}

	PreferredSizeWidget _buildAppBar() {
		return AppBar(
			backgroundColor: _isDark ? _darkBg : Colors.white,
			elevation: 0,
			scrolledUnderElevation: 0,
			title: Image.asset(
				'assets/images/careerly_name.png',
				height: 30,
			),
			actions: [
				GestureDetector(
					onTap: () {
						Navigator.push(
							context,
							MaterialPageRoute(builder: (context) => const UserProfileScreen()),
						);
					},
					child: Container(
						margin: const EdgeInsets.only(right: 8),
						child: CircleAvatar(
							radius: 18,
							backgroundColor: AppTheme.spectralMagenta,
							backgroundImage: _profilePhoto != null
								? MemoryImage(_profilePhoto!)
								: null,
							child: _profilePhoto == null
								? Text(
										(widget.userName?.isNotEmpty == true)
											? widget.userName![0].toUpperCase()
											: 'U',
										style: const TextStyle(
											fontSize: 15,
											fontWeight: FontWeight.bold,
											color: Colors.white,
										),
									)
								: null,
						),
					),
				),
				IconButton(
					icon: Icon(
						Icons.settings_outlined,
						color: _isDark ? _darkAccent : AppTheme.neutral600,
					),
					onPressed: () {
						Navigator.push(
							context,
							MaterialPageRoute(
								builder: (context) => SettingsScreen(
									onThemeToggle: widget.onThemeToggle ?? () {},
									isDarkMode: widget.isDarkMode ?? false,
									onLogout: widget.onLogout,
								),
							),
						);
					},
				),
				const SizedBox(width: 4),
			],
		);
	}

	Widget _buildWelcomeSection() {
		if (_isDark) {
			return Container(
				padding: const EdgeInsets.all(22),
				decoration: BoxDecoration(
					gradient: const LinearGradient(
						begin: Alignment.topLeft,
						end: Alignment.bottomRight,
						colors: [Color(0xFF2D1B3D), Color(0xFF1A0D2E)],
					),
					borderRadius: BorderRadius.circular(24),
					border: Border.all(
						color: AppTheme.spectralMagenta.withValues(alpha: 0.35),
					),
					boxShadow: [
						BoxShadow(
							color: AppTheme.spectralMagenta.withValues(alpha: 0.18),
							blurRadius: 24,
							offset: const Offset(0, 6),
						),
					],
				),
				child: Row(
					children: [
						Expanded(
							child: Column(
								crossAxisAlignment: CrossAxisAlignment.start,
								children: [
									Text(
										'Hey, ${widget.userName ?? 'there'} \u{1F44B}',
										style: const TextStyle(
											color: _darkText,
											fontSize: 24,
											fontWeight: FontWeight.w700,
											letterSpacing: -0.3,
										),
									),
									const SizedBox(height: 6),
									Text(
										'Keep building your future, one skill at a time.',
										style: TextStyle(
											color: _darkSubtext.withValues(alpha: 0.85),
											fontSize: 14,
											height: 1.4,
										),
									),
								],
							),
						),
						const SizedBox(width: 12),
						Container(
							padding: const EdgeInsets.all(14),
							decoration: BoxDecoration(
								color: AppTheme.spectralOrange.withValues(alpha: 0.18),
								borderRadius: BorderRadius.circular(16),
								border: Border.all(
									color: AppTheme.spectralOrange.withValues(alpha: 0.4),
								),
							),
							child: const Icon(
								Icons.bolt_rounded,
								color: AppTheme.spectralOrange,
								size: 28,
							),
						),
					],
				),
			);
		} else {
			return Container(
				padding: const EdgeInsets.all(22),
				decoration: BoxDecoration(
					gradient: const LinearGradient(
						begin: Alignment.topLeft,
						end: Alignment.bottomRight,
						colors: [
							AppTheme.spectralMagenta,
							AppTheme.spectralCoral,
							AppTheme.spectralOrange,
						],
					),
					borderRadius: BorderRadius.circular(24),
					boxShadow: [
						BoxShadow(
							color: AppTheme.spectralMagenta.withValues(alpha: 0.35),
							blurRadius: 20,
							offset: const Offset(0, 6),
						),
					],
				),
				child: Row(
					children: [
						Expanded(
							child: Column(
								crossAxisAlignment: CrossAxisAlignment.start,
								children: [
									Text(
										'Hey, ${widget.userName ?? 'there'} \u{1F44B}',
										style: const TextStyle(
											color: Colors.white,
											fontSize: 24,
											fontWeight: FontWeight.w700,
											letterSpacing: -0.3,
										),
									),
									const SizedBox(height: 6),
									Text(
										'Keep building your future, one skill at a time.',
										style: TextStyle(
											color: Colors.white.withValues(alpha: 0.88),
											fontSize: 14,
											height: 1.4,
										),
									),
								],
							),
						),
						const SizedBox(width: 12),
						Container(
							padding: const EdgeInsets.all(14),
							decoration: BoxDecoration(
								color: Colors.white.withValues(alpha: 0.2),
								borderRadius: BorderRadius.circular(16),
							),
							child: const Icon(
								Icons.bolt_rounded,
								color: Colors.white,
								size: 28,
							),
						),
					],
				),
			);
		}
	}

	Widget _buildStatsSection() {
		final stats = userStats ?? {
			'totalRoadmaps': 0,
			'completedSkills': 0,
			'totalSkills': 0,
			'completedHours': 0,
			'skillsCompletionRate': 0,
		};

		final rate = double.tryParse(stats['skillsCompletionRate'].toString()) ?? 0.0;
		final cardBg = _isDark ? _darkCard : Colors.white;
		final borderColor = _isDark
			? AppTheme.spectralMagenta.withValues(alpha: 0.22)
			: AppTheme.neutral200;
		final titleColor = _isDark ? _darkText : AppTheme.neutral900;
		final subtitleColor = _isDark
			? _darkSubtext.withValues(alpha: 0.75)
			: AppTheme.neutral500;
		final List<BoxShadow> cardShadow = _isDark
			? []
			: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))];

		return Column(
			crossAxisAlignment: CrossAxisAlignment.start,
			children: [
				Text(
					'Your Progress',
					style: TextStyle(
						color: titleColor,
						fontSize: 18,
						fontWeight: FontWeight.w700,
						letterSpacing: -0.2,
					),
				),
				const SizedBox(height: 12),
				Row(
					children: [
						Expanded(
							child: _buildStatCard(
								icon: Icons.map_rounded,
								iconColor: AppTheme.spectralMagenta,
								iconBg: AppTheme.spectralMagenta.withValues(alpha: _isDark ? 0.18 : 0.1),
								value: stats['totalRoadmaps'].toString(),
								label: 'Roadmaps',
								cardBg: cardBg,
								borderColor: borderColor,
								titleColor: titleColor,
								subtitleColor: subtitleColor,
								shadow: cardShadow,
							),
						),
						const SizedBox(width: 10),
						Expanded(
							child: _buildStatCard(
								icon: Icons.check_circle_rounded,
								iconColor: AppTheme.success,
								iconBg: AppTheme.success.withValues(alpha: _isDark ? 0.18 : 0.1),
								value: '${stats['completedSkills']}/${stats['totalSkills']}',
								label: 'Skills',
								cardBg: cardBg,
								borderColor: borderColor,
								titleColor: titleColor,
								subtitleColor: subtitleColor,
								shadow: cardShadow,
							),
						),
						const SizedBox(width: 10),
						Expanded(
							child: _buildStatCard(
								icon: Icons.timer_rounded,
								iconColor: AppTheme.spectralOrange,
								iconBg: AppTheme.spectralOrange.withValues(alpha: _isDark ? 0.18 : 0.1),
								value: '${stats['completedHours']}h',
								label: 'Hours',
								cardBg: cardBg,
								borderColor: borderColor,
								titleColor: titleColor,
								subtitleColor: subtitleColor,
								shadow: cardShadow,
							),
						),
					],
				),
				const SizedBox(height: 12),
				// Completion rate progress bar card
				Container(
					padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
					decoration: BoxDecoration(
						color: cardBg,
						borderRadius: BorderRadius.circular(18),
						border: Border.all(color: borderColor),
						boxShadow: cardShadow,
					),
					child: Column(
						crossAxisAlignment: CrossAxisAlignment.start,
						children: [
							Row(
								mainAxisAlignment: MainAxisAlignment.spaceBetween,
								children: [
									Text(
										'Completion Rate',
										style: TextStyle(
											color: subtitleColor,
											fontSize: 13,
											fontWeight: FontWeight.w500,
										),
									),
									Container(
										padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
										decoration: BoxDecoration(
											color: (_isDark ? AppTheme.spectralOrange : AppTheme.spectralMagenta)
												.withValues(alpha: 0.12),
											borderRadius: BorderRadius.circular(8),
										),
										child: Text(
											'${rate.toStringAsFixed(0)}%',
											style: TextStyle(
												color: _isDark ? AppTheme.spectralOrange : AppTheme.spectralMagenta,
												fontSize: 13,
												fontWeight: FontWeight.w700,
											),
										),
									),
								],
							),
							const SizedBox(height: 10),
							ClipRRect(
								borderRadius: BorderRadius.circular(6),
								child: LinearProgressIndicator(
									value: (rate / 100).clamp(0.0, 1.0),
									minHeight: 7,
									backgroundColor: _isDark
										? AppTheme.spectralDarkPurple
										: AppTheme.neutral100,
									valueColor: AlwaysStoppedAnimation<Color>(
										_isDark ? AppTheme.spectralOrange : AppTheme.spectralMagenta,
									),
								),
							),
						],
					),
				),
			],
		);
	}

	Widget _buildStatCard({
		required IconData icon,
		required Color iconColor,
		required Color iconBg,
		required String value,
		required String label,
		required Color cardBg,
		required Color borderColor,
		required Color titleColor,
		required Color subtitleColor,
		required List<BoxShadow> shadow,
	}) {
		return Container(
			padding: const EdgeInsets.all(14),
			decoration: BoxDecoration(
				color: cardBg,
				borderRadius: BorderRadius.circular(18),
				border: Border.all(color: borderColor),
				boxShadow: shadow,
			),
			child: Column(
				crossAxisAlignment: CrossAxisAlignment.start,
				children: [
					Container(
						padding: const EdgeInsets.all(8),
						decoration: BoxDecoration(
							color: iconBg,
							borderRadius: BorderRadius.circular(10),
						),
						child: Icon(icon, color: iconColor, size: 19),
					),
					const SizedBox(height: 10),
					Text(
						value,
						style: TextStyle(
							color: titleColor,
							fontSize: 19,
							fontWeight: FontWeight.w700,
							letterSpacing: -0.3,
						),
					),
					const SizedBox(height: 1),
					Text(
						label,
						style: TextStyle(
							color: subtitleColor,
							fontSize: 11,
							fontWeight: FontWeight.w500,
						),
					),
				],
			),
		);
	}

	Widget _buildResumeBuilderSection() {
		return GestureDetector(
			onTap: () {
				Navigator.push(
					context,
					MaterialPageRoute(builder: (_) => const ResumeListScreen()),
				);
			},
			child: _isDark
				? Container(
						padding: const EdgeInsets.all(18),
						decoration: BoxDecoration(
							color: _darkCard,
							borderRadius: BorderRadius.circular(20),
							border: Border.all(
								color: AppTheme.spectralOrange.withValues(alpha: 0.3),
							),
							boxShadow: [
								BoxShadow(
									color: AppTheme.spectralOrange.withValues(alpha: 0.1),
									blurRadius: 16,
									offset: const Offset(0, 4),
								),
							],
						),
						child: Row(
							children: [
								Container(
									padding: const EdgeInsets.all(12),
									decoration: BoxDecoration(
										color: AppTheme.spectralOrange.withValues(alpha: 0.15),
										borderRadius: BorderRadius.circular(14),
										border: Border.all(
											color: AppTheme.spectralOrange.withValues(alpha: 0.3),
										),
									),
									child: const Icon(
										Icons.description_rounded,
										color: AppTheme.spectralOrange,
										size: 24,
									),
								),
								const SizedBox(width: 14),
								Expanded(
									child: Column(
										crossAxisAlignment: CrossAxisAlignment.start,
										children: [
											const Text(
												'Resume Builder',
												style: TextStyle(
													color: _darkText,
													fontSize: 16,
													fontWeight: FontWeight.w700,
												),
											),
											const SizedBox(height: 3),
											Text(
												'Build an ATS-friendly resume in minutes',
												style: TextStyle(
													color: _darkSubtext.withValues(alpha: 0.7),
													fontSize: 12,
												),
											),
										],
									),
								),
								Container(
									padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
									decoration: BoxDecoration(
										color: AppTheme.spectralOrange.withValues(alpha: 0.15),
										borderRadius: BorderRadius.circular(10),
									),
									child: const Text(
										'Open',
										style: TextStyle(
											color: AppTheme.spectralOrange,
											fontSize: 12,
											fontWeight: FontWeight.w700,
										),
									),
								),
							],
						),
					)
				: Container(
						padding: const EdgeInsets.all(18),
						decoration: BoxDecoration(
							gradient: const LinearGradient(
								colors: [Color(0xFFFFF6EF), Color(0xFFFFECDF)],
								begin: Alignment.topLeft,
								end: Alignment.bottomRight,
							),
							borderRadius: BorderRadius.circular(20),
							border: Border.all(
								color: AppTheme.spectralOrange.withValues(alpha: 0.22),
							),
							boxShadow: [
								BoxShadow(
									color: AppTheme.spectralOrange.withValues(alpha: 0.1),
									blurRadius: 12,
									offset: const Offset(0, 3),
								),
							],
						),
						child: Row(
							children: [
								Container(
									padding: const EdgeInsets.all(12),
									decoration: BoxDecoration(
										color: AppTheme.spectralOrange.withValues(alpha: 0.15),
										borderRadius: BorderRadius.circular(14),
									),
									child: const Icon(
										Icons.description_rounded,
										color: AppTheme.spectralOrange,
										size: 24,
									),
								),
								const SizedBox(width: 14),
								Expanded(
									child: Column(
										crossAxisAlignment: CrossAxisAlignment.start,
										children: [
											const Text(
												'Resume Builder',
												style: TextStyle(
													color: AppTheme.neutral900,
													fontSize: 16,
													fontWeight: FontWeight.w700,
												),
											),
											const SizedBox(height: 3),
											const Text(
												'Build an ATS-friendly resume in minutes',
												style: TextStyle(
													color: AppTheme.neutral500,
													fontSize: 12,
												),
											),
										],
									),
								),
								Container(
									padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
									decoration: BoxDecoration(
										color: AppTheme.spectralOrange,
										borderRadius: BorderRadius.circular(10),
									),
									child: const Text(
										'Open',
										style: TextStyle(
											color: Colors.white,
											fontSize: 12,
											fontWeight: FontWeight.w700,
										),
									),
								),
							],
						),
					),
		);
	}

	Widget _buildRoadmapsSection() {
		final titleColor = _isDark ? _darkText : AppTheme.neutral900;

		if (roadmaps == null || roadmaps!.isEmpty) {
			return _buildEmptyRoadmaps(titleColor);
		}

		return Column(
			crossAxisAlignment: CrossAxisAlignment.start,
			children: [
				Row(
					mainAxisAlignment: MainAxisAlignment.spaceBetween,
					children: [
						Text(
							'Your Roadmaps',
							style: TextStyle(
								color: titleColor,
								fontSize: 18,
								fontWeight: FontWeight.w700,
								letterSpacing: -0.2,
							),
						),
						GestureDetector(
							onTap: _navigateToRoadmapGeneration,
							child: Container(
								padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
								decoration: BoxDecoration(
									gradient: const LinearGradient(
										colors: [AppTheme.spectralMagenta, AppTheme.spectralOrange],
										begin: Alignment.topLeft,
										end: Alignment.bottomRight,
									),
									borderRadius: BorderRadius.circular(12),
									boxShadow: [
										BoxShadow(
											color: AppTheme.spectralMagenta.withValues(alpha: 0.3),
											blurRadius: 8,
											offset: const Offset(0, 3),
										),
									],
								),
								child: const Row(
									mainAxisSize: MainAxisSize.min,
									children: [
										Icon(Icons.add, color: Colors.white, size: 15),
										SizedBox(width: 4),
										Text(
											'New',
											style: TextStyle(
												color: Colors.white,
												fontSize: 13,
												fontWeight: FontWeight.w700,
											),
										),
									],
								),
							),
						),
					],
				),
				const SizedBox(height: 14),
				...roadmaps!.map((roadmap) => _buildRoadmapCard(roadmap)),
			],
		);
	}

	Widget _buildRoadmapCard(Map<String, dynamic> roadmap) {
		final cardBg = _isDark ? _darkCard : Colors.white;
		final borderColor = _isDark
			? AppTheme.spectralMagenta.withValues(alpha: 0.22)
			: AppTheme.neutral200;
		final titleColor = _isDark ? _darkText : AppTheme.neutral900;
		final subtitleColor = _isDark
			? _darkSubtext.withValues(alpha: 0.65)
			: AppTheme.neutral400;

		final dateStr = roadmap['meta'] != null && roadmap['meta']['createdAt'] != null
			? DateTime.parse(roadmap['meta']['createdAt']).toString().split(' ')[0]
			: '';
		final weeklyHours = roadmap['meta']?['weeklyHours'] ?? '?';

		return GestureDetector(
			onTap: () {
				Navigator.push(
					context,
					MaterialPageRoute(
						builder: (context) => RoadmapTreePage(roadmap: roadmap),
					),
				);
			},
			child: Container(
				margin: const EdgeInsets.only(bottom: 10),
				padding: const EdgeInsets.all(16),
				decoration: BoxDecoration(
					color: cardBg,
					borderRadius: BorderRadius.circular(20),
					border: Border.all(color: borderColor),
					boxShadow: _isDark
						? []
						: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
				),
				child: Row(
					children: [
						Container(
							width: 44,
							height: 44,
							decoration: BoxDecoration(
								gradient: const LinearGradient(
									colors: [AppTheme.spectralMagenta, AppTheme.spectralCoral],
									begin: Alignment.topLeft,
									end: Alignment.bottomRight,
								),
								borderRadius: BorderRadius.circular(13),
							),
							child: const Icon(Icons.route_rounded, color: Colors.white, size: 22),
						),
						const SizedBox(width: 14),
						Expanded(
							child: Column(
								crossAxisAlignment: CrossAxisAlignment.start,
								children: [
									Text(
										roadmap['careerGoal'] ?? 'Untitled Roadmap',
										style: TextStyle(
											color: titleColor,
											fontSize: 15,
											fontWeight: FontWeight.w600,
										),
										maxLines: 1,
										overflow: TextOverflow.ellipsis,
									),
									const SizedBox(height: 5),
									Row(
										children: [
											if (dateStr.isNotEmpty) ...[
												Icon(Icons.calendar_today_rounded, size: 11, color: subtitleColor),
												const SizedBox(width: 3),
												Text(
													dateStr,
													style: TextStyle(color: subtitleColor, fontSize: 11),
												),
												const SizedBox(width: 8),
											],
											Container(
												padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
												decoration: BoxDecoration(
													color: AppTheme.spectralOrange.withValues(
														alpha: _isDark ? 0.15 : 0.1,
													),
													borderRadius: BorderRadius.circular(6),
												),
												child: Text(
													'$weeklyHours h/wk',
													style: const TextStyle(
														color: AppTheme.spectralOrange,
														fontSize: 11,
														fontWeight: FontWeight.w600,
													),
												),
											),
										],
									),
								],
							),
						),
						PopupMenuButton(
							itemBuilder: (context) => [
								PopupMenuItem(
									child: const Text('Delete'),
									onTap: () => _deleteRoadmap(roadmap['_id']),
								),
							],
							icon: Icon(Icons.more_vert, color: subtitleColor, size: 20),
						),
					],
				),
			),
		);
	}

	Widget _buildEmptyRoadmaps(Color titleColor) {
		final subtitleColor = _isDark
			? _darkSubtext.withValues(alpha: 0.6)
			: AppTheme.neutral500;

		return Padding(
			padding: const EdgeInsets.symmetric(vertical: 24),
			child: Column(
				children: [
					Container(
						padding: const EdgeInsets.all(26),
						decoration: BoxDecoration(
							color: (_isDark ? AppTheme.spectralMagenta : AppTheme.spectralMagenta)
								.withValues(alpha: _isDark ? 0.12 : 0.08),
							shape: BoxShape.circle,
						),
						child: Icon(
							Icons.add_road_rounded,
							size: 48,
							color: _isDark ? _darkAccent : AppTheme.spectralMagenta,
						),
					),
					const SizedBox(height: 20),
					Text(
						'No roadmaps yet',
						style: TextStyle(
							color: titleColor,
							fontSize: 20,
							fontWeight: FontWeight.w700,
						),
					),
					const SizedBox(height: 8),
					Text(
						'Let AI plan your career path',
						style: TextStyle(color: subtitleColor, fontSize: 14),
						textAlign: TextAlign.center,
					),
					const SizedBox(height: 24),
					GestureDetector(
						onTap: _navigateToRoadmapGeneration,
						child: Container(
							padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
							decoration: BoxDecoration(
								gradient: const LinearGradient(
									colors: [AppTheme.spectralMagenta, AppTheme.spectralOrange],
									begin: Alignment.topLeft,
									end: Alignment.bottomRight,
								),
								borderRadius: BorderRadius.circular(16),
								boxShadow: [
									BoxShadow(
										color: AppTheme.spectralMagenta.withValues(alpha: 0.35),
										blurRadius: 12,
										offset: const Offset(0, 4),
									),
								],
							),
							child: const Text(
								'Generate Roadmap',
								style: TextStyle(
									color: Colors.white,
									fontSize: 15,
									fontWeight: FontWeight.w700,
								),
							),
						),
					),
				],
			),
		);
	}
}
