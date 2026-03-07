import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';

class ResourceManagementScreen extends StatefulWidget {
  final String roadmapId;
  final String skillId;
  final String skillName;
  final List<dynamic> resources;

  const ResourceManagementScreen({
    super.key,
    required this.roadmapId,
    required this.skillId,
    required this.skillName,
    required this.resources,
  });

  @override
  State<ResourceManagementScreen> createState() =>
      _ResourceManagementScreenState();
}

class _ResourceManagementScreenState extends State<ResourceManagementScreen> {
  late List<dynamic> resources;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    resources = List.from(widget.resources);
  }

  void _showAddResourceDialog() {
    final titleController = TextEditingController();
    final urlController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedType = 'YouTube';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Resource'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Resource Title',
                  hintText: 'e.g., Flutter Basics Tutorial',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: urlController,
                decoration: InputDecoration(
                  labelText: 'URL',
                  hintText: 'https://example.com',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField(
                initialValue: selectedType,
                decoration: InputDecoration(
                  labelText: 'Resource Type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: ['YouTube', 'Udemy', 'Coursera', 'Blog', 'Documentation', 'Other']
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  selectedType = value ?? 'Other';
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'Notes about this resource',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final parentNavigator = Navigator.of(context);
              final dialogNavigator = Navigator.of(dialogContext);

              if (titleController.text.isEmpty || urlController.text.isEmpty) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Title and URL are required')),
                );
                return;
              }

              setState(() => isLoading = true);
              try {
                final success = await ApiService.addResource(
                  widget.roadmapId,
                  widget.skillId,
                  titleController.text,
                  urlController.text,
                  selectedType,
                  descriptionController.text.isEmpty
                      ? null
                      : descriptionController.text,
                );

                if (mounted) {
                  if (success) {
                    dialogNavigator.pop();
                    // Refresh resources list
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Resource added successfully')),
                    );
                    // Trigger parent refresh
                    parentNavigator.pop(true);
                  } else {
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Failed to add resource')),
                    );
                  }
                  setState(() => isLoading = false);
                }
              } catch (e) {
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                  setState(() => isLoading = false);
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _toggleFavorite(int index) async {
    final resource = resources[index];
    setState(() => isLoading = true);

    try {
      final success = await ApiService.updateResource(
        widget.roadmapId,
        widget.skillId,
        resource['_id'],
        favorite: !(resource['favorite'] ?? false),
      );

      if (mounted) {
        if (success) {
          setState(() {
            resources[index]['favorite'] = !(resources[index]['favorite'] ?? false);
          });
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

  void _toggleUsed(int index) async {
    final resource = resources[index];
    setState(() => isLoading = true);

    try {
      final success = await ApiService.updateResource(
        widget.roadmapId,
        widget.skillId,
        resource['_id'],
        used: !(resource['used'] ?? false),
      );

      if (mounted) {
        if (success) {
          setState(() {
            resources[index]['used'] = !(resources[index]['used'] ?? false);
          });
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

  void _deleteResource(int index) async {
    final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Resource?'),
            content: const Text('Are you sure you want to delete this resource?'),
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
        ) ??
        false;

    if (!confirm) return;

    setState(() => isLoading = true);

    try {
      final resource = resources[index];
      final success = await ApiService.deleteResource(
        widget.roadmapId,
        widget.skillId,
        resource['_id'],
      );

      if (mounted) {
        if (success) {
          setState(() {
            resources.removeAt(index);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Resource deleted successfully')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete resource')),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.skillName} - Resources'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : resources.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.link,
                        size: 64,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No Resources Added',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Add resources like tutorials, courses, and documentation',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _showAddResourceDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Resource'),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ElevatedButton.icon(
                      onPressed: _showAddResourceDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Resource'),
                    ),
                    const SizedBox(height: 16),
                    ...resources.asMap().entries.map((entry) {
                      final index = entry.key;
                      final resource = entry.value;
                      final isFavorite = resource['favorite'] ?? false;
                      final isUsed = resource['used'] ?? false;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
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
                                                color: Theme.of(context)
                                                    .primaryColor
                                                    .withValues(alpha: 0.1),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                resource['type'] ?? 'Other',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Theme.of(context)
                                                      .primaryColor,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () => _toggleFavorite(index),
                                        icon: Icon(
                                          isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: isFavorite
                                              ? Colors.red
                                              : Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (resource['description'] != null &&
                                      resource['description'].isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      resource['description'],
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _openUrl(resource['url'] ?? ''),
                                      icon: const Icon(Icons.open_in_new),
                                      label: const Text('Open'),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _toggleUsed(index),
                                      icon: Icon(
                                        isUsed
                                            ? Icons.check_circle
                                            : Icons.radio_button_unchecked,
                                      ),
                                      label: Text(isUsed ? 'Used' : 'Mark Used'),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    onPressed: () => _deleteResource(index),
                                    icon: const Icon(Icons.delete_outline),
                                    color: Colors.red,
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
      floatingActionButton: resources.isNotEmpty
          ? FloatingActionButton(
              onPressed: _showAddResourceDialog,
              tooltip: 'Add Resource',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
