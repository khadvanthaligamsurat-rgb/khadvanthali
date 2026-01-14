import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../services/group_service.dart';
import '../../models/enums.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';

/// Screen to create a new group with visibility and permission controls
class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _groupService = GroupService();
  final _userService = UserService();

  GroupVisibility _selectedVisibility = GroupVisibility.public;
  final Set<String> _selectedMemberIds = {};
  List<UserModel> _availableUsers = [];
  bool _isLoadingUsers = false;

  @override
  void initState() {
    super.initState();
    _loadAvailableUsers();
  }

  Future<void> _loadAvailableUsers() async {
    setState(() => _isLoadingUsers = true);
    try {
      final users = await _userService.getApprovedUsers();
      final currentUserId = context.read<AuthProvider>().currentUser!.id;
      setState(() {
        _availableUsers = users.where((u) => u.id != currentUserId).toList();
        _isLoadingUsers = false;
      });
    } catch (e) {
      setState(() => _isLoadingUsers = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createGroup() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate limited group has members
    if (_selectedVisibility == GroupVisibility.limited &&
        _selectedMemberIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one member for limited group'),
        ),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final groupProvider = context.read<GroupProvider>();

    try {
      await _groupService.createGroupWithVisibility(
        name: _nameController.text.trim(),
        createdBy: authProvider.currentUser!.id,
        visibility: _selectedVisibility.value,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        memberIds: _selectedVisibility == GroupVisibility.limited
            ? _selectedMemberIds.toList()
            : null,
      );

      if (!mounted) return;

      // Refresh groups list
      await groupProvider.loadUserGroups(authProvider.currentUser!.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Group created successfully!')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to create group: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Group')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Group Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Group Name *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.group),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Group name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Visibility Selection
            const Text(
              'Group Visibility',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  RadioListTile<GroupVisibility>(
                    title: Text(GroupVisibility.public.displayName),
                    subtitle: Text(GroupVisibility.public.description),
                    value: GroupVisibility.public,
                    groupValue: _selectedVisibility,
                    onChanged: (value) {
                      setState(() {
                        _selectedVisibility = value!;
                        _selectedMemberIds.clear();
                      });
                    },
                  ),
                  const Divider(height: 1),
                  RadioListTile<GroupVisibility>(
                    title: Text(GroupVisibility.limited.displayName),
                    subtitle: Text(GroupVisibility.limited.description),
                    value: GroupVisibility.limited,
                    groupValue: _selectedVisibility,
                    onChanged: (value) {
                      setState(() => _selectedVisibility = value!);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Member Selection (for limited groups)
            if (_selectedVisibility == GroupVisibility.limited) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Members',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${_selectedMemberIds.length} selected',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_isLoadingUsers)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_availableUsers.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No users available'),
                  ),
                )
              else
                Card(
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _availableUsers.length,
                    itemBuilder: (context, index) {
                      final user = _availableUsers[index];
                      final isSelected = _selectedMemberIds.contains(user.id);
                      return CheckboxListTile(
                        title: Text(user.fullName ?? user.email),
                        subtitle: Text(user.email),
                        secondary: CircleAvatar(
                          backgroundImage: user.profileImageUrl != null
                              ? NetworkImage(user.profileImageUrl!)
                              : null,
                          child: user.profileImageUrl == null
                              ? Text(
                                  (user.fullName ?? user.email)[0]
                                      .toUpperCase(),
                                )
                              : null,
                        ),
                        value: isSelected,
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              _selectedMemberIds.add(user.id);
                            } else {
                              _selectedMemberIds.remove(user.id);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: 24),
            ],

            // Create Button
            ElevatedButton(
              onPressed: _createGroup,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
              child: const Text('Create Group'),
            ),
          ],
        ),
      ),
    );
  }
}
