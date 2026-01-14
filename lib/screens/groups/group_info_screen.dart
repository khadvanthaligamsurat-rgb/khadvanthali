import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/group_service.dart';
import '../../models/group_model.dart';
import 'group_control_panel_screen.dart';

/// Group information and profile screen
class GroupInfoScreen extends StatefulWidget {
  final GroupModel group;

  const GroupInfoScreen({super.key, required this.group});

  @override
  State<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends State<GroupInfoScreen> {
  final _groupService = GroupService();
  List<Map<String, dynamic>> _members = [];
  bool _isLoading = true;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadGroupInfo();
  }

  Future<void> _loadGroupInfo() async {
    setState(() => _isLoading = true);
    try {
      final currentUserId = context.read<AuthProvider>().currentUser!.id;

      // Load members
      final members = await _groupService.getGroupMembersWithRoles(
        widget.group.id,
      );

      // Check if current user is admin
      final isAdmin = await _groupService.isUserGroupAdmin(
        groupId: widget.group.id,
        userId: currentUserId,
      );

      setState(() {
        _members = members;
        _isAdmin = isAdmin;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Group Info')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Group Image and Name
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: widget.group.imageUrl != null
                            ? NetworkImage(widget.group.imageUrl!)
                            : null,
                        child: widget.group.imageUrl == null
                            ? const Icon(Icons.group, size: 50)
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        widget.group.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (widget.group.description != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          widget.group.description!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Group Settings Card
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.visibility),
                        title: const Text('Visibility'),
                        trailing: Chip(
                          label: Text(
                            widget.group.isPublic ? 'Public' : 'Limited',
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.people),
                        title: const Text('Members'),
                        trailing: Text('${_members.length}'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Members List
                const Text(
                  'Members',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _members.length,
                    itemBuilder: (context, index) {
                      final member = _members[index];
                      final user = member['users'];
                      final role = member['role'] as String;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: user['profile_image_url'] != null
                              ? NetworkImage(user['profile_image_url'])
                              : null,
                          child: user['profile_image_url'] == null
                              ? Text(
                                  (user['full_name'] ?? user['email'])[0]
                                      .toUpperCase(),
                                )
                              : null,
                        ),
                        title: Text(user['full_name'] ?? user['email']),
                        subtitle: Text(user['email']),
                        trailing: role == 'admin'
                            ? const Chip(
                                label: Text('Admin'),
                                backgroundColor: Colors.blue,
                                labelStyle: TextStyle(color: Colors.white),
                              )
                            : role == 'restricted'
                            ? const Chip(
                                label: Text('Restricted'),
                                backgroundColor: Colors.orange,
                              )
                            : null,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Admin Controls
                if (_isAdmin) ...[
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              GroupControlPanelScreen(group: widget.group),
                        ),
                      ).then((_) => _loadGroupInfo());
                    },
                    icon: const Icon(Icons.settings),
                    label: const Text('Group Control Panel'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                const SizedBox(height: 16),
              ],
            ),
    );
  }
}
