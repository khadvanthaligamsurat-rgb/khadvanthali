import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../services/group_service.dart';
import 'group_chat_screen.dart';
import 'create_group_screen.dart';

/// Screen showing user's groups
class GroupsListScreen extends StatefulWidget {
  const GroupsListScreen({super.key});

  @override
  State<GroupsListScreen> createState() => _GroupsListScreenState();
}

class _GroupsListScreenState extends State<GroupsListScreen> {
  final _groupService = GroupService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadGroups();
    });
  }

  Future<void> _loadGroups() async {
    final authProvider = context.read<AuthProvider>();
    final groupProvider = context.read<GroupProvider>();

    // Use getUserAccessibleGroups to filter by visibility
    final groups = await _groupService.getUserAccessibleGroups(
      authProvider.currentUser!.id,
    );

    groupProvider.setUserGroups(groups);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Groups'),
        actions: [
          // Show create group button only for admin and higher
          if (user.isAdminOrHigher)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateGroupScreen(),
                  ),
                );
                _loadGroups();
              },
            ),
        ],
      ),
      body: Consumer<GroupProvider>(
        builder: (context, groupProvider, child) {
          if (groupProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (groupProvider.userGroups.isEmpty) {
            return const Center(child: Text('No groups available'));
          }

          return RefreshIndicator(
            onRefresh: _loadGroups,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: groupProvider.userGroups.length,
              itemBuilder: (context, index) {
                final group = groupProvider.userGroups[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: group.imageUrl != null
                          ? NetworkImage(group.imageUrl!)
                          : null,
                      child: group.imageUrl == null
                          ? const Icon(Icons.group)
                          : null,
                    ),
                    title: Row(
                      children: [
                        Flexible(child: Text(group.name)),
                        const SizedBox(width: 8),
                        if (group.isDefault)
                          const Chip(
                            label: Text(
                              'Default',
                              style: TextStyle(fontSize: 10),
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        if (group.isLimited)
                          Chip(
                            label: const Text(
                              'Limited',
                              style: TextStyle(fontSize: 10),
                            ),
                            backgroundColor: Colors.orange[100],
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                      ],
                    ),
                    subtitle: group.description != null
                        ? Text(
                            group.description!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : null,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GroupChatScreen(
                            groupId: group.id,
                            groupName: group.name,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
