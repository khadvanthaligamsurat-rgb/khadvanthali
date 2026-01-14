import 'package:flutter/material.dart';
import '../../services/group_service.dart';
import '../../models/group_model.dart';
import '../../models/enums.dart';

/// Group permissions management screen
class GroupPermissionsScreen extends StatefulWidget {
  final GroupModel group;

  const GroupPermissionsScreen({super.key, required this.group});

  @override
  State<GroupPermissionsScreen> createState() => _GroupPermissionsScreenState();
}

class _GroupPermissionsScreenState extends State<GroupPermissionsScreen> {
  final _groupService = GroupService();
  Map<String, bool> _permissions = {};
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    setState(() => _isLoading = true);
    try {
      final permissions = await _groupService.getGroupPermissions(
        widget.group.id,
      );
      final permMap = <String, bool>{};
      for (final perm in permissions) {
        permMap[perm['permission_type']] = perm['is_enabled'];
      }
      setState(() {
        _permissions = permMap;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _savePermissions() async {
    setState(() => _isSaving = true);
    try {
      await _groupService.updateGroupPermissions(
        groupId: widget.group.id,
        permissions: _permissions,
      );

      print('Permissions updated successfully');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permissions updated successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      print('Error saving permissions: $e');
      setState(() => _isSaving = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update permissions: $e')),
      );
    }
  }

  void _applyPreset(String preset) {
    setState(() {
      switch (preset) {
        case 'messages_only':
          _permissions['messages'] = true;
          _permissions['video'] = false;
          _permissions['files'] = false;
          _permissions['media'] = false;
          break;
        case 'media_only':
          _permissions['messages'] = false;
          _permissions['video'] = true;
          _permissions['files'] = true;
          _permissions['media'] = true;
          break;
        case 'all':
          _permissions['messages'] = true;
          _permissions['video'] = true;
          _permissions['files'] = true;
          _permissions['media'] = true;
          break;
        case 'none':
          _permissions['messages'] = false;
          _permissions['video'] = false;
          _permissions['files'] = false;
          _permissions['media'] = false;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Permissions'),
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _isSaving ? null : _savePermissions,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Quick Presets
                const Text(
                  'Quick Presets',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Messages Only'),
                      onPressed: () => _applyPreset('messages_only'),
                    ),
                    ActionChip(
                      label: const Text('Media Only'),
                      onPressed: () => _applyPreset('media_only'),
                    ),
                    ActionChip(
                      label: const Text('All'),
                      onPressed: () => _applyPreset('all'),
                    ),
                    ActionChip(
                      label: const Text('None'),
                      onPressed: () => _applyPreset('none'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Individual Permissions
                const Text(
                  'Content Type Permissions',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(GroupPermissionType.messages.displayName),
                        subtitle: Text(
                          GroupPermissionType.messages.description,
                        ),
                        value: _permissions['messages'] ?? false,
                        onChanged: (value) {
                          setState(() => _permissions['messages'] = value);
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(GroupPermissionType.video.displayName),
                        subtitle: Text(GroupPermissionType.video.description),
                        value: _permissions['video'] ?? false,
                        onChanged: (value) {
                          setState(() => _permissions['video'] = value);
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(GroupPermissionType.files.displayName),
                        subtitle: Text(GroupPermissionType.files.description),
                        value: _permissions['files'] ?? false,
                        onChanged: (value) {
                          setState(() => _permissions['files'] = value);
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: Text(GroupPermissionType.media.displayName),
                        subtitle: Text(GroupPermissionType.media.description),
                        value: _permissions['media'] ?? false,
                        onChanged: (value) {
                          setState(() => _permissions['media'] = value);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Info Card
                Card(
                  color: Colors.blue[50],
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'These settings apply to all members. Individual member permissions can override these settings.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
