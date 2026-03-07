import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';

class YouTubeResourcesScreen extends StatefulWidget {
  final String roadmapId;
  final String skillId;
  final String skillName;

  const YouTubeResourcesScreen({
    super.key,
    required this.roadmapId,
    required this.skillId,
    required this.skillName,
  });

  @override
  State<YouTubeResourcesScreen> createState() => _YouTubeResourcesScreenState();
}

class _YouTubeResourcesScreenState extends State<YouTubeResourcesScreen> {
  bool isLoading = true;
  List<dynamic> videos = [];
  Map<String, dynamic>? greatLearningCourse; // Great Learning course data
  List<dynamic>? alternativeResources; // Alternative docs/tutorials when GL not available
  String? error;
  Set<String> savedVideos = {};
  Set<String> watchedVideos = {}; // Track watched videos
  int videosWatched = 0; // Count of watched videos

  @override
  void initState() {
    super.initState();
    _loadYouTubeVideos();
  }

  Future<void> _loadYouTubeVideos() async {
    try {
      setState(() {
        isLoading = true;
        error = null;
      });
      
      final data = await ApiService.getSuggestedResources(
        widget.roadmapId,
        widget.skillId,
      );

      if (mounted) {
        if (data != null && data['videos'] != null) {
          setState(() {
            videos = data['videos'] ?? [];
            greatLearningCourse = data['greatLearningCourse'];
            alternativeResources = data['alternativeResources'];
            isLoading = false;
          });
        } else {
          setState(() {
            error = 'No YouTube videos found for this skill';
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = 'Error loading videos: $e';
          isLoading = false;
        });
      }
    }
  }

  void _openYouTubeVideo(String videoId) async {
    final url = 'https://www.youtube.com/watch?v=$videoId';
    debugPrint('🎬 Opening YouTube video: $url');
    
    try {
      // Mark video as watched before opening
      if (!watchedVideos.contains(videoId)) {
        setState(() {
          watchedVideos.add(videoId);
          videosWatched += 1;
        });
        debugPrint('✅ Video marked as watched: $videoId');

        // If user has watched at least 1 video, mark skill as completed
        if (videosWatched >= 1) {
          _markSkillAsCompleted();
        }
      }

      // Try to open the URL
      final uri = Uri.parse(url);
      debugPrint('📱 Checking if URL can be launched...');
      
      if (await canLaunchUrl(uri)) {
        debugPrint('✅ URL can be launched, opening...');
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        debugPrint('✅ URL launched successfully');
      } else {
        debugPrint('⚠️ Cannot launch with externalApplication, trying platformDefault');
        // If YouTube app is not available, try opening in browser
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.platformDefault);
          debugPrint('✅ URL launched with platformDefault');
        } else {
          debugPrint('❌ Cannot launch URL at all');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Could not open YouTube video: $url'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Error opening YouTube video: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _markSkillAsCompleted() async {
    try {
      // Call API to mark skill as completed
      final success = await ApiService.updateSkillProgress(
        widget.roadmapId,
        widget.skillId,
        true, // Mark as completed
      );

      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎉 Skill marked as completed! Great work!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Error marking skill as completed: $e');
    }
  }

  Future<void> _saveVideo(Map<String, dynamic> video) async {
    try {
      setState(() => isLoading = true);
      final success = await ApiService.addSuggestedResource(
        widget.roadmapId,
        widget.skillId,
        video['title'] ?? 'Untitled Video',
        video['videoId'] ?? '',
        video['channel'] ?? 'YouTube',
        video['description'],
        video['duration'],
        video['level'] ?? 'Intermediate',
      );

      if (mounted) {
        setState(() => isLoading = false);
        if (success) {
          setState(() {
            savedVideos.add(video['videoId']);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✓ Video saved to your learning resources!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to save video'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Color _getLevelColor(String? level) {
    switch (level?.toLowerCase()) {
      case 'beginner':
        return Colors.green;
      case 'intermediate':
        return Colors.orange;
      case 'advanced':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  IconData _getLevelIconData(String? level) {
    switch (level?.toLowerCase()) {
      case 'beginner':
        return Icons.school;
      case 'intermediate':
        return Icons.trending_up;
      case 'advanced':
        return Icons.star;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Learn ${widget.skillName}',
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              'Learning Resources',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _loadYouTubeVideos,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Popular YouTube Video Section
                      _buildYouTubeSection(),
                      
                      const SizedBox(height: 24),
                      
                      // Great Learning Certification Course Section
                      _buildGreatLearningSection(),
                    ],
                  ),
                ),
    );
  }

  // Build YouTube Video Section
  Widget _buildYouTubeSection() {
    if (videos.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(Icons.video_library, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 8),
            Text(
              'No videos available',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    final video = videos[0];
    final isSaved = savedVideos.contains(video['videoId']);
    final isWatched = watchedVideos.contains(video['videoId']);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(Icons.play_circle_filled, color: Colors.red.shade700, size: 20),
            ),
            const SizedBox(width: 10),
            const Text(
              'Popular Tutorial Video',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.3,
              ),
            ),
            const Spacer(),
            if (video['viewCount'] != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.red.shade100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.visibility_outlined, size: 13, color: Colors.red.shade600),
                    const SizedBox(width: 4),
                    Text(
                      '${video['viewCount']} views',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        // Card
        Card(
          elevation: 4,
          shadowColor: Colors.black.withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail with overlay
              GestureDetector(
                onTap: () => _openYouTubeVideo(video['videoId'] ?? ''),
                child: Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        'https://img.youtube.com/vi/${video['videoId']}/hqdefault.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade900,
                          child: const Icon(Icons.play_circle_outline, color: Colors.white54, size: 64),
                        ),
                      ),
                    ),
                    // Bottom gradient overlay
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.55),
                            ],
                            stops: const [0.45, 1.0],
                          ),
                        ),
                      ),
                    ),
                    // Play button
                    Positioned.fill(
                      child: Center(
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withValues(alpha: 0.45),
                                blurRadius: 18,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 34),
                        ),
                      ),
                    ),
                    // Duration badge (bottom-right, YouTube-style)
                    if (video['duration'] != null)
                      Positioned(
                        bottom: 9,
                        right: 9,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            video['duration'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    // Watched badge (top-left)
                    if (isWatched)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.green.shade600,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_outline, size: 13, color: Colors.white),
                              SizedBox(width: 4),
                              Text(
                                'Watched',
                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Video details
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      video['title'] ?? 'Untitled Video',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        height: 1.35,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    // Channel + level in one row
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(Icons.play_circle, size: 16, color: Colors.red.shade700),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            video['channel'] ?? 'YouTube',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Level chip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getLevelColor(video['level']).withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _getLevelColor(video['level']).withValues(alpha: 0.35),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getLevelIconData(video['level']),
                                size: 11,
                                color: _getLevelColor(video['level']),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                video['level'] ?? 'Intermediate',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _getLevelColor(video['level']),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (video['description'] != null && video['description'].isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        video['description'],
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade500, height: 1.45),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 14),
                    Divider(color: Colors.grey.shade100, height: 1),
                    const SizedBox(height: 14),
                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: FilledButton.icon(
                            onPressed: () => _openYouTubeVideo(video['videoId'] ?? ''),
                            icon: const Icon(Icons.play_arrow_rounded, size: 18),
                            label: Text(
                              isWatched ? 'Watch Again' : 'Watch Now',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: OutlinedButton.icon(
                            onPressed: isSaved ? null : () => _saveVideo(video),
                            icon: Icon(
                              isSaved ? Icons.bookmark : Icons.bookmark_border,
                              size: 17,
                            ),
                            label: Text(
                              isSaved ? 'Saved' : 'Save',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isSaved ? Colors.grey.shade400 : Colors.indigo.shade700,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: BorderSide(
                                color: isSaved ? Colors.grey.shade300 : Colors.indigo.shade300,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (videos.length > 1) ...[
          const SizedBox(height: 22),
          _buildMoreVideosSection(),
        ],
      ],
    );
  }

  // Horizontal scroll recommendation strip
  Widget _buildMoreVideosSection() {
    final moreVideos = videos.sublist(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.video_library_outlined, size: 18, color: Colors.grey.shade800),
            ),
            const SizedBox(width: 10),
            const Text(
              'More Videos',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${moreVideos.length} videos',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 230,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: moreVideos.length,
            padding: const EdgeInsets.only(right: 4),
            itemBuilder: (context, index) {
              final video = moreVideos[index];
              final isWatched = watchedVideos.contains(video['videoId']);
              return _buildVideoRecommendationCard(video, isWatched);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVideoRecommendationCard(Map<String, dynamic> video, bool isWatched) {
    return GestureDetector(
      onTap: () => _openYouTubeVideo(video['videoId'] ?? ''),
      child: Container(
        width: 175,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    'https://img.youtube.com/vi/${video['videoId']}/hqdefault.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade800,
                      child: const Icon(Icons.play_circle_outline, color: Colors.white54, size: 36),
                    ),
                  ),
                ),
                // Subtle dark overlay
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.45)],
                        stops: const [0.5, 1.0],
                      ),
                    ),
                  ),
                ),
                // Play icon (small, center)
                Positioned.fill(
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.88),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withValues(alpha: 0.4),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
                    ),
                  ),
                ),
                // Duration badge
                if (video['duration'] != null)
                  Positioned(
                    bottom: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        video['duration'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                // Watched badge
                if (isWatched)
                  Positioned(
                    top: 5,
                    left: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.green.shade600,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check, size: 10, color: Colors.white),
                          SizedBox(width: 3),
                          Text('Watched', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video['title'] ?? 'Untitled',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        letterSpacing: -0.1,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      video['channel'] ?? 'YouTube',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    // Level chip
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: _getLevelColor(video['level']).withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _getLevelColor(video['level']).withValues(alpha: 0.3),
                          width: 0.7,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getLevelIconData(video['level']),
                            size: 9,
                            color: _getLevelColor(video['level']),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            video['level'] ?? 'Intermediate',
                            style: TextStyle(
                              fontSize: 10,
                              color: _getLevelColor(video['level']),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build Great Learning Certification Section
  Widget _buildGreatLearningSection() {
    // If Great Learning course is available, show it
    if (greatLearningCourse != null) {
      return _buildGreatLearningCard();
    }
    
    // Otherwise, show alternative resources
    if (alternativeResources != null && alternativeResources!.isNotEmpty) {
      return _buildAlternativeResourcesSection();
    }
    
    return const SizedBox.shrink();
  }

  // Build the Great Learning card (when available)
  Widget _buildGreatLearningCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.workspace_premium, color: Colors.amber.shade700, size: 28),
            const SizedBox(width: 8),
            const Text(
              'Get Certified',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified, size: 14, color: Colors.green.shade700),
                  const SizedBox(width: 4),
                  Text(
                    'Free Certificate',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [Colors.amber.shade50, Colors.orange.shade50],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Great Learning Logo/Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.school,
                          color: Colors.orange.shade700,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              greatLearningCourse!['provider'] ?? 'Great Learning',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              greatLearningCourse!['title'] ?? 'Certification Course',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Course Details
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildCourseTag(
                        Icons.access_time,
                        greatLearningCourse!['duration'] ?? 'Self-paced',
                        Colors.blue,
                      ),
                      _buildCourseTag(
                        Icons.workspace_premium,
                        'Certificate',
                        Colors.amber.shade700,
                      ),
                      _buildCourseTag(
                        Icons.money_off,
                        'Free',
                        Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Description
                  Text(
                    'Earn a free certificate from Great Learning Academy. '
                    'Learn from industry experts with hands-on projects and '
                    'boost your career with a verified certification.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // CTA Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openGreatLearningCourse(),
                      icon: const Icon(Icons.launch),
                      label: const Text('Start Free Course'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCourseTag(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Build Alternative Resources Section (when Great Learning is not available)
  Widget _buildAlternativeResourcesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.menu_book, color: Colors.blue.shade700, size: 28),
            const SizedBox(width: 8),
            const Text(
              'Learning Resources',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_stories, size: 14, color: Colors.blue.shade700),
                  const SizedBox(width: 4),
                  Text(
                    'Official Docs',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [Colors.blue.shade50, Colors.indigo.shade50],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Documentation & Tutorials',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Learn from official sources and trusted tutorials',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // List of alternative resources
                  ...alternativeResources!.map((resource) => _buildResourceItem(resource)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Build a single resource item
  Widget _buildResourceItem(Map<String, dynamic> resource) {
    IconData getIconForType(String type) {
      switch (type.toLowerCase()) {
        case 'documentation':
          return Icons.description;
        case 'tutorial':
          return Icons.school;
        case 'free course':
          return Icons.play_circle_outline;
        case 'book':
          return Icons.menu_book;
        case 'community':
          return Icons.forum;
        case 'search':
          return Icons.search;
        default:
          return Icons.link;
      }
    }

    Color getColorForType(String type) {
      switch (type.toLowerCase()) {
        case 'documentation':
          return Colors.blue.shade700;
        case 'tutorial':
          return Colors.green.shade700;
        case 'free course':
          return Colors.purple.shade700;
        case 'book':
          return Colors.brown.shade700;
        case 'community':
          return Colors.orange.shade700;
        case 'search':
          return Colors.grey.shade700;
        default:
          return Colors.indigo.shade700;
      }
    }

    final type = resource['type'] ?? 'Link';
    final icon = getIconForType(type);
    final color = getColorForType(type);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => _openAlternativeResource(resource['url'] ?? '', resource['title'] ?? ''),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resource['title'] ?? 'Resource',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            type,
                            style: TextStyle(
                              fontSize: 10,
                              color: color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          resource['provider'] ?? '',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.open_in_new, color: Colors.grey.shade400, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  void _openAlternativeResource(String url, String title) async {
    if (url.isEmpty) return;
    
    debugPrint('📚 Opening resource: $url');
    
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('📖 Opening: $title'),
              backgroundColor: Colors.blue,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Error opening resource: $e');
    }
  }

  void _openGreatLearningCourse() async {
    if (greatLearningCourse == null || greatLearningCourse!['url'] == null) {
      return;
    }
    
    final url = greatLearningCourse!['url'];
    debugPrint('📚 Opening Great Learning course: $url');
    
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        debugPrint('✅ Great Learning course opened successfully');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🎓 Great! Complete the course to earn your certificate!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        debugPrint('⚠️ Cannot launch Great Learning URL');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not open course: $url'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Error opening Great Learning course: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
