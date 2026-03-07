import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';

class SuggestedResourcesScreen extends StatefulWidget {
  final String roadmapId;
  final String skillId;
  final String skillName;

  const SuggestedResourcesScreen({
    super.key,
    required this.roadmapId,
    required this.skillId,
    required this.skillName,
  });

  @override
  State<SuggestedResourcesScreen> createState() =>
      _SuggestedResourcesScreenState();
}

class _SuggestedResourcesScreenState extends State<SuggestedResourcesScreen> {
  bool isLoading = true;
  List<dynamic> suggestions = [];
  String? error;
  Set<String> savedResources = {};

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  Future<void> _loadSuggestions() async {
    try {
      setState(() => isLoading = true);
      final data = await ApiService.getSuggestedResources(
        widget.roadmapId,
        widget.skillId,
      );

      if (mounted) {
        if (data != null && data['suggestions'] != null) {
          setState(() {
            suggestions = data['suggestions'] ?? [];
            isLoading = false;
          });
        } else {
          setState(() {
            error = 'Failed to load resources';
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = 'Error: $e';
          isLoading = false;
        });
      }
    }
  }

  void _openUrl(String url) async {
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open URL: $e')),
      );
    }
  }

  Future<void> _saveResource(Map<String, dynamic> resource) async {
    try {
      setState(() => isLoading = true);
      final success = await ApiService.addSuggestedResource(
        widget.roadmapId,
        widget.skillId,
        resource['title'] ?? '',
        resource['url'] ?? '',
        resource['type'] ?? 'Other',
        resource['description'] ?? '',
        '',
        '',
      );

      if (mounted) {
        if (success) {
          setState(() {
            savedResources.add(resource['url']);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✓ Resource saved to your skill!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save resource')),
          );
        }
        setState(() => isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
        setState(() => isLoading = false);
      }
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'YouTube':
        return Colors.red;
      case 'Udemy':
        return Colors.purple;
      case 'Coursera':
        return Colors.blue;
      case 'Blog':
        return Colors.orange;
      case 'Documentation':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'YouTube':
        return Icons.play_circle_outline;
      case 'Udemy':
        return Icons.school;
      case 'Coursera':
        return Icons.workspace_premium;
      case 'Blog':
        return Icons.article;
      case 'Documentation':
        return Icons.description;
      default:
        return Icons.link;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.skillName} - Learning Resources'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        error!,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _loadSuggestions,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'AI-Curated Resources',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Click "Learn" to open a resource, or "Save" to add it to your skill',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (suggestions.isEmpty)
                      Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox,
                              size: 64,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No resources found',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: _loadSuggestions,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reload'),
                            ),
                          ],
                        ),
                      )
                    else
                      ...suggestions.map((resource) {
                        final isSaved =
                            savedResources.contains(resource['url']);
                        final typeColor = _getTypeColor(resource['type'] ?? 'Other');
                        final typeIcon = _getTypeIcon(resource['type'] ?? 'Other');

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          elevation: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: typeColor.withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Icon(
                                            typeIcon,
                                            color: typeColor,
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                resource['title'] ?? 'Untitled',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: typeColor
                                                      .withValues(alpha: 0.2),
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  resource['type'] ?? 'Other',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: typeColor,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    if (resource['description'] != null &&
                                        resource['description'].isNotEmpty)
                                      Text(
                                        resource['description'],
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[700],
                                          height: 1.5,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () => _openUrl(
                                          resource['url'] ?? '',
                                        ),
                                        icon: const Icon(Icons.open_in_new),
                                        label: const Text('Learn'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              typeColor.withValues(alpha: 0.8),
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: isSaved
                                            ? null
                                            : () => _saveResource(resource),
                                        icon: Icon(
                                          isSaved
                                              ? Icons.check
                                              : Icons.bookmark_border,
                                        ),
                                        label: Text(isSaved ? 'Saved' : 'Save'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
    );
  }
}
