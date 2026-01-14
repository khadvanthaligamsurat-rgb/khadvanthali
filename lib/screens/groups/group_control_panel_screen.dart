import 'package:flutter/material.dart';
import '../../services/group_service.dart';
import '../../models/group_model.dart';
import 'group_permissions_screen.dart';
import 'group_members_management_screen.dart';

/// Admin-only group control panel
class GroupControlPanelScreen extends StatefulWidget {
  final GroupModel group;

  const GroupControlPanelScreen({super.key, required this.group});

  @override
  State<GroupControlPanelScreen> createState() =>
      _GroupControlPanelScreenState();
}

class _GroupControlPanelScreenState extends State<GroupControlPanelScreen> {
  final _groupService = GroupService();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late GroupModel _currentGroup;

  @override
  void initState() {
    super.initState();
    _currentGroup = widget.group;
    _nameController.text = _currentGroup.name;
    _descriptionController.text = _currentGroup.description ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _updateGroupInfo() async {
    try {
      await _groupService.updateGroup(_currentGroup.id, {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Group updated successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update group: $e')));
    }
  }

  Future<void> _reloadGroupData() async {
    try {
      final updatedGroup = await _groupService.getGroupById(_currentGroup.id);
      if (updatedGroup != null && mounted) {
        setState(() {
          _currentGroup = updatedGroup;
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _deleteGroup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Group'),
        content: const Text(
          'Are you sure you want to delete this group? This action cannot be undone.',
        ),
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
      await _groupService.deleteGroup(_currentGroup.id);

      if (!mounted) return;
      Navigator.pop(context); // Close control panel
      Navigator.pop(context); // Close group info
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Group deleted successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete group: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Group Control Panel')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Group Settings Section
          const Text(
            'Group Settings',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Group Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _updateGroupInfo,
                    child: const Text('Save Changes'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Visibility Section
          const Text(
            'Visibility',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                RadioListTile<String>(
                  title: const Text('Public'),
                  subtitle: const Text('Visible and accessible to all users'),
                  value: 'public',
                  groupValue: _currentGroup.visibility,
                  onChanged: (value) async {
                    if (value != null) {
                      try {
                        await _groupService.updateGroupVisibility(
                          _currentGroup.id,
                          value,
                        );
                        if (mounted) {
                          await _reloadGroupData();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Visibility updated to Public'),
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to update visibility: $e'),
                            ),
                          );
                        }
                      }
                    }
                  },
                ),
                const Divider(height: 1),
                RadioListTile<String>(
                  title: const Text('Limited'),
                  subtitle: const Text('Only visible to selected members'),
                  value: 'limited',
                  groupValue: _currentGroup.visibility,
                  onChanged: (value) async {
                    if (value != null) {
                      try {
                        await _groupService.updateGroupVisibility(
                          _currentGroup.id,
                          value,
                        );
                        if (mounted) {
                          await _reloadGroupData();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Visibility updated to Limited'),
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to update visibility: $e'),
                            ),
                          );
                        }
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Permissions Section
          const Text(
            'Permissions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.security),
              title: const Text('Manage Permissions'),
              subtitle: const Text('Control what members can send'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        GroupPermissionsScreen(group: _currentGroup),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Members Section
          const Text(
            'Members',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Manage Members'),
              subtitle: const Text('Add, remove, or change member roles'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        GroupMembersManagementScreen(group: _currentGroup),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Danger Zone
          const Text(
            'Danger Zone',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.red[50],
            child: ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text(
                'Delete Group',
                style: TextStyle(color: Colors.red),
              ),
              subtitle: const Text('Permanently delete this group'),
              onTap: _deleteGroup,
            ),
          ),
        ],
      ),
    );
  }
}
