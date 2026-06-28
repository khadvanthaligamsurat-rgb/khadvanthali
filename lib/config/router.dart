import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Services & Config
import '../config/supabase_config.dart';
import '../services/family_service.dart';
import '../services/group_service.dart';
import '../services/result_service.dart';
import '../services/advertisement_service.dart';

// Providers
import '../providers/auth_provider.dart';

// Models
import '../models/result_model.dart';
import '../models/advertisement_model.dart';
import '../models/group_model.dart';
import '../models/celebration_model.dart';

// Screens
import '../screens/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/pending_approval_screen.dart';
import '../screens/auth/rejected_screen.dart';
import '../screens/family/family_head_form_screen.dart';
import '../screens/family/family_members_setup_screen.dart';
import '../screens/dashboard/main_dashboard_screen.dart';
import '../screens/dashboard/home_screen.dart';
import '../screens/explore/explore_screen.dart';
import '../screens/groups/groups_chat_screen.dart';
import '../screens/advertisements/advertisement_feed_screen.dart';
import '../screens/admin/admin_management_screen.dart';
import '../screens/dashboard/profile_screen.dart';
import '../screens/chat/chat_list_screen.dart';
import '../screens/groups/group_chat_screen.dart';
import '../screens/groups/group_info_screen.dart';
import '../screens/groups/group_members_management_screen.dart';
import '../screens/groups/group_permissions_screen.dart';
import '../screens/groups/group_control_panel_screen.dart';
import '../screens/celebrations/celebration_gallery_screen.dart';
import '../screens/results/result_detail_screen.dart';
import '../screens/results/upload_result_screen.dart';
import '../screens/advertisements/create_advertisement_screen.dart';
import '../screens/advertisements/user_advertisements_screen.dart';
import '../screens/advertisements/advertisement_details_screen.dart';
import '../screens/admin/approval_queue_screen.dart';
import '../screens/admin/celebration_management_screen.dart';
import '../screens/admin/admin_surname_requests_screen.dart';
import '../screens/admin/admin_village_requests_screen.dart';
import '../screens/admin/admin_members_screen.dart';
import '../screens/admin/admin_member_detail_screen.dart';
import '../screens/family/family_management_screen.dart';
import '../screens/family/add_family_member_screen.dart';
import '../screens/dashboard/about_app_screen.dart';
import '../screens/admin/app_builds_management_screen.dart';
import '../screens/download/download_screen.dart';
import '../screens/sos/sos_dashboard_screen.dart';
import '../screens/sos/request_help_screen.dart';
import '../screens/sos/city_ambassadors_screen.dart';

// Global navigation key
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Factory to build a GoRouter instance using dynamic state dependencies (like AuthProvider)
GoRouter createRouter(AuthProvider authProvider) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    refreshListenable: authProvider,

    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => SplashScreen(
          onFinish: () {
            context.go('/home');
          },
        ),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/pending',
        builder: (context, state) => const PendingApprovalScreen(),
      ),
      GoRoute(
        path: '/rejected',
        builder: (context, state) => const RejectedScreen(),
      ),
      GoRoute(
        path: '/setup-family-head',
        builder: (context, state) => const FamilyHeadFormScreen(),
      ),
      GoRoute(
        path: '/setup-members',
        builder: (context, state) => const FamilyMembersSetupScreen(),
      ),
      GoRoute(
        path: '/sos',
        builder: (context, state) => const SosDashboardScreen(),
        routes: [
          GoRoute(
            path: 'request',
            builder: (context, state) => const RequestHelpScreen(),
          ),
          GoRoute(
            path: 'ambassadors',
            builder: (context, state) => const CityAmbassadorsScreen(),
          ),
        ]
      ),

      // StatefulShellRoute for persistent bottom/sidebar/rail layout
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainDashboardScreen(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home Feed
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => HomeScreen(
                  embedded: true,
                  onNavigateTo: (index) {
                    switch (index) {
                      case 1:
                        context.go('/results');
                        break;
                      case 2:
                        context.go('/groups');
                        break;
                      case 3:
                        context.go('/ads');
                        break;
                      case 4:
                        context.go('/admin');
                        break;
                    }
                  },
                ),
                routes: [
                  GoRoute(
                    path: 'chat',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const ChatListScreen(),
                    routes: [
                      GoRoute(
                        path: 'group/:groupId',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) {
                          final String groupId =
                              state.pathParameters['groupId']!;
                          final extra = state.extra as Map<String, dynamic>?;
                          final String groupName =
                              extra?['name'] as String? ?? 'Group';

                          return GroupChatScreen(
                            groupId: groupId,
                            groupName: groupName,
                          );
                        },
                        routes: [
                          GoRoute(
                            path: 'info',
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) {
                              final extraGroup = state.extra as GroupModel?;
                              if (extraGroup != null) {
                                return GroupInfoScreen(group: extraGroup);
                              }
                              return FutureBuilder<GroupModel?>(
                                future: GroupService().getGroupById(
                                  state.pathParameters['groupId']!,
                                ),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return const Scaffold(
                                      body: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  }
                                  if (snapshot.hasError ||
                                      !snapshot.hasData ||
                                      snapshot.data == null) {
                                    return const Scaffold(
                                      body: Center(
                                        child: Text('Group not found'),
                                      ),
                                    );
                                  }
                                  return GroupInfoScreen(group: snapshot.data!);
                                },
                              );
                            },
                            routes: [
                              GoRoute(
                                path: 'members',
                                parentNavigatorKey: rootNavigatorKey,
                                builder: (context, state) {
                                  final extraGroup = state.extra as GroupModel?;
                                  if (extraGroup != null) {
                                    return GroupMembersManagementScreen(
                                      group: extraGroup,
                                    );
                                  }
                                  return FutureBuilder<GroupModel?>(
                                    future: GroupService().getGroupById(
                                      state.pathParameters['groupId']!,
                                    ),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const Scaffold(
                                          body: Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        );
                                      }
                                      if (snapshot.hasError ||
                                          !snapshot.hasData ||
                                          snapshot.data == null) {
                                        return const Scaffold(
                                          body: Center(
                                            child: Text('Group not found'),
                                          ),
                                        );
                                      }
                                      return GroupMembersManagementScreen(
                                        group: snapshot.data!,
                                      );
                                    },
                                  );
                                },
                              ),
                              GoRoute(
                                path: 'permissions',
                                parentNavigatorKey: rootNavigatorKey,
                                builder: (context, state) {
                                  final extraGroup = state.extra as GroupModel?;
                                  if (extraGroup != null) {
                                    return GroupPermissionsScreen(
                                      group: extraGroup,
                                    );
                                  }
                                  return FutureBuilder<GroupModel?>(
                                    future: GroupService().getGroupById(
                                      state.pathParameters['groupId']!,
                                    ),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const Scaffold(
                                          body: Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        );
                                      }
                                      if (snapshot.hasError ||
                                          !snapshot.hasData ||
                                          snapshot.data == null) {
                                        return const Scaffold(
                                          body: Center(
                                            child: Text('Group not found'),
                                          ),
                                        );
                                      }
                                      return GroupPermissionsScreen(
                                        group: snapshot.data!,
                                      );
                                    },
                                  );
                                },
                              ),
                              GoRoute(
                                path: 'control',
                                parentNavigatorKey: rootNavigatorKey,
                                builder: (context, state) {
                                  final extraGroup = state.extra as GroupModel?;
                                  if (extraGroup != null) {
                                    return GroupControlPanelScreen(
                                      group: extraGroup,
                                    );
                                  }
                                  return FutureBuilder<GroupModel?>(
                                    future: GroupService().getGroupById(
                                      state.pathParameters['groupId']!,
                                    ),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const Scaffold(
                                          body: Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        );
                                      }
                                      if (snapshot.hasError ||
                                          !snapshot.hasData ||
                                          snapshot.data == null) {
                                        return const Scaffold(
                                          body: Center(
                                            child: Text('Group not found'),
                                          ),
                                        );
                                      }
                                      return GroupControlPanelScreen(
                                        group: snapshot.data!,
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'celebrations',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      final celebration = state.extra as CelebrationModel?;
                      if (celebration == null) {
                        return const Scaffold(
                          body: Center(child: Text('No celebration selected.')),
                        );
                      }
                      return CelebrationGalleryScreen(celebration: celebration);
                    },
                  ),
                ],
              ),
            ],
          ),

          // Branch 1: Results Listings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/results',
                builder: (context, state) =>
                    const ExploreScreen(embedded: true),
                routes: [
                  GoRoute(
                    path: 'detail/:resultId',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      final extraResult = state.extra as ResultModel?;
                      if (extraResult != null) {
                        return ResultDetailScreen(result: extraResult);
                      }
                      return FutureBuilder<ResultModel>(
                        future: ResultService().getResultById(
                          state.pathParameters['resultId']!,
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Scaffold(
                              body: Center(child: CircularProgressIndicator()),
                            );
                          }
                          if (snapshot.hasError || !snapshot.hasData) {
                            return const Scaffold(
                              body: Center(child: Text('Result not found')),
                            );
                          }
                          return ResultDetailScreen(result: snapshot.data!);
                        },
                      );
                    },
                  ),
                  GoRoute(
                    path: 'upload',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const UploadResultScreen(),
                  ),
                ],
              ),
            ],
          ),

          // Branch 2: Chat Groups
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/groups',
                builder: (context, state) =>
                    const GroupsChatScreen(embedded: true),
              ),
            ],
          ),

          // Branch 3: Notice Board & Ads
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/ads',
                builder: (context, state) =>
                    const AdvertisementFeedScreen(embedded: true),
                routes: [
                  GoRoute(
                    path: 'create',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        const CreateAdvertisementScreen(),
                  ),
                  GoRoute(
                    path: 'detail/:adId',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      final extraAd = state.extra as AdvertisementModel?;
                      if (extraAd != null) {
                        return AdvertisementDetailsScreen(ad: extraAd);
                      }
                      return FutureBuilder<AdvertisementModel?>(
                        future: AdvertisementService().getAdvertisementById(
                          state.pathParameters['adId']!,
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Scaffold(
                              body: Center(child: CircularProgressIndicator()),
                            );
                          }
                          if (snapshot.hasError ||
                              !snapshot.hasData ||
                              snapshot.data == null) {
                            return const Scaffold(
                              body: Center(child: Text('Post not found')),
                            );
                          }
                          return AdvertisementDetailsScreen(ad: snapshot.data!);
                        },
                      );
                    },
                  ),
                  GoRoute(
                    path: 'user',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        const UserAdvertisementsScreen(),
                    routes: [
                      GoRoute(
                        path: 'create',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) =>
                            const CreateAdvertisementScreen(),
                      ),
                      GoRoute(
                        path: 'detail/:adId',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) {
                          final extraAd = state.extra as AdvertisementModel?;
                          if (extraAd != null) {
                            return AdvertisementDetailsScreen(ad: extraAd);
                          }
                          return FutureBuilder<AdvertisementModel?>(
                            future: AdvertisementService().getAdvertisementById(
                              state.pathParameters['adId']!,
                            ),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Scaffold(
                                  body: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }
                              if (snapshot.hasError ||
                                  !snapshot.hasData ||
                                  snapshot.data == null) {
                                return const Scaffold(
                                  body: Center(child: Text('Post not found')),
                                );
                              }
                              return AdvertisementDetailsScreen(
                                ad: snapshot.data!,
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Branch 4: Admin Section
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin',
                builder: (context, state) =>
                    const AdminManagementScreen(embedded: true),
                routes: [
                  GoRoute(
                    path: 'approvals',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const ApprovalQueueScreen(),
                  ),
                  GoRoute(
                    path: 'celebrations',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        const CelebrationManagementScreen(),
                  ),
                  GoRoute(
                    path: 'surnames',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        const AdminSurnameRequestsScreen(),
                  ),
                  GoRoute(
                    path: 'villages',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        const AdminVillageRequestsScreen(),
                  ),
                  GoRoute(
                    path: 'builds',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        const AppBuildsManagementScreen(),
                  ),
                  GoRoute(
                    path: 'members',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const AdminMembersScreen(),
                    routes: [
                      GoRoute(
                        path: 'detail/:memberId',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) {
                          final extraMember =
                              state.extra as Map<String, dynamic>?;
                          if (extraMember != null) {
                            return AdminMemberDetailScreen(member: extraMember);
                          }
                          return FutureBuilder<Map<String, dynamic>?>(
                            future: SupabaseConfig.client
                                .from('family_members')
                                .select()
                                .eq('id', state.pathParameters['memberId']!)
                                .maybeSingle(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Scaffold(
                                  body: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }
                              if (snapshot.hasError ||
                                  !snapshot.hasData ||
                                  snapshot.data == null) {
                                return const Scaffold(
                                  body: Center(child: Text('Member not found')),
                                );
                              }
                              return AdminMemberDetailScreen(
                                member: snapshot.data!,
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Branch 5: Profile Section
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) =>
                    const ProfileScreen(embedded: true),
                routes: [
                  GoRoute(
                    path: 'about',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const AboutAppScreen(),
                  ),
                  GoRoute(
                    path: 'download',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const DownloadScreen(),
                  ),
                  GoRoute(
                    path: 'family',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const FamilyManagementScreen(),
                    routes: [
                      GoRoute(
                        path: 'add',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) {
                          final extraArgs =
                              state.extra as Map<String, dynamic>?;
                          return AddFamilyMemberScreen(
                            familyHeadId:
                                extraArgs?['familyHeadId'] as String? ??
                                authProvider.currentUser!.id,
                            isInitialSetup:
                                extraArgs?['isInitialSetup'] as bool? ?? false,
                            memberToEdit:
                                extraArgs?['memberToEdit']
                                    as Map<String, dynamic>?,
                            prefilledRelationship:
                                extraArgs?['prefilledRelationship'] as String?,
                            prefilledSurnameId:
                                extraArgs?['prefilledSurnameId'] as String?,
                            prefilledSurnameText:
                                extraArgs?['prefilledSurnameText'] as String?,
                            prefilledGender:
                                extraArgs?['prefilledGender'] as String?,
                            coupleWithMemberId:
                                extraArgs?['coupleWithMemberId'] as String?,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],

    // Global Redirection Guard
    redirect: (context, state) async {
      if (authProvider.isLoading) {
        return null;
      }

      final user = authProvider.currentUser;
      final isAuthenticated = authProvider.isAuthenticated && user != null;

      final String location = state.matchedLocation;
      final bool isGoingToLogin = location == '/login';
      final bool isGoingToSplash = location == '/splash';

      if (!isAuthenticated) {
        if (!isGoingToLogin && !isGoingToSplash) {
          return '/login';
        }
        return null;
      }

      // Authenticated users should skip login and splash
      if (isGoingToLogin || isGoingToSplash || location == '/') {
        if (user.isAdminOrHigher) return '/home';
        if (user.isPending) return '/pending';
        if (user.isRejected) return '/rejected';
      }

      // Access limits
      if (user.isPending) {
        if (location != '/pending') return '/pending';
        return null;
      }

      if (user.isRejected) {
        if (location != '/rejected') return '/rejected';
        return null;
      }

      // Check onboarding gates
      if (user.needsFamilyHeadRegistration && !user.isAdminOrHigher) {
        final family = await FamilyService().getFamilyByUserId(user.id);
        if (family == null) {
          if (location != '/setup-family-head') return '/setup-family-head';
          return null;
        }
      }

      if (user.isFamilyHead == true && !user.isAdminOrHigher) {
        final family = await FamilyService().getFamilyByUserId(user.id);
        if (family != null) {
          final members = await family.userId != null
              ? await FamilyService().getFamilyMembers(family.userId)
              : [];
          if (members.length <= 1) {
            if (location != '/setup-members') return '/setup-members';
            return null;
          }
        }
      }

      if (location == '/' ||
          location == '/login' ||
          location == '/splash' ||
          location == '/pending' ||
          location == '/rejected' ||
          location == '/setup-family-head' ||
          location == '/setup-members') {
        return '/home';
      }

      return null;
    },
  );
}
