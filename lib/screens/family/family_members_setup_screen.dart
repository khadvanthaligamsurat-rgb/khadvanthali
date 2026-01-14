import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/family_provider.dart';
import '../dashboard/main_dashboard_screen.dart';
import 'add_family_member_screen.dart';

class FamilyMembersSetupScreen extends StatefulWidget {
  const FamilyMembersSetupScreen({super.key});

  @override
  State<FamilyMembersSetupScreen> createState() =>
      _FamilyMembersSetupScreenState();
}

class _FamilyMembersSetupScreenState extends State<FamilyMembersSetupScreen> {
  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    final familyProvider = context.read<FamilyProvider>();
    if (familyProvider.currentFamily != null) {
      await familyProvider.loadFamilyMembers(
        familyProvider.currentFamily!.userId,
      );

      // Auto-add head as member if not present (check is inside the provider method)
      if (mounted) {
        await familyProvider.addFamilyHeadAsMember();
      }
    }
  }

  void _navigateToAddFamilyMember() async {
    final familyProvider = context.read<FamilyProvider>();
    if (familyProvider.currentFamily == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait for family data to load')),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddFamilyMemberScreen(
          familyHeadId: familyProvider.currentFamily!.userId,
          isInitialSetup: false, // We will handle flow manually here
        ),
      ),
    );
    _loadMembers();
  }

  void _completeSetup() {
    final familyProvider = context.read<FamilyProvider>();
    // Filter out "Self" relation to count other members
    final otherMembers = familyProvider.familyMembers
        .where((m) => m.relationship != 'Self')
        .toList();

    if (otherMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one other family member.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const MainDashboardScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Family Members'),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<FamilyProvider>(
        builder: (context, familyProvider, child) {
          final members = familyProvider.familyMembers;
          final otherMembersCount = members
              .where((m) => m.relationship != 'Self')
              .length;

          if (familyProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Please add all your family members to complete the setup.',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: members.length,
                  itemBuilder: (context, index) {
                    final member = members[index];
                    final isSelf = member.relationship == 'Self';
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isSelf
                              ? Colors.blue
                              : Colors.blueGrey,
                          child: Icon(
                            isSelf ? Icons.person : Icons.group,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(member.fullName),
                        subtitle: Text(member.relationship),
                        trailing: isSelf
                            ? const Chip(label: Text('Head'))
                            : null, // Maybe add delete later if needed
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _navigateToAddFamilyMember,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Family Member'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _completeSetup,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                          backgroundColor: otherMembersCount > 0
                              ? null
                              : Colors.grey,
                        ),
                        child: const Text('Complete Setup'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
