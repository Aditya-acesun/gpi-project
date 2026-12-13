import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import '../../widgets/avatar_badge.dart';
import '../feed/create_post_sheet.dart';
import '../feed/home_feed_tab.dart';
import '../jobs/jobs_learning_tab.dart';
import '../messaging/messaging_screen.dart';
import '../network/network_tab.dart';
import '../notifications/notifications_tab.dart';
import '../profile/profile_screen.dart';

/// LinkedIn-style Single-Page Application (SPA) Shell preserving tab state
/// via [IndexedStack] with a persistent search bar and 5-slot navigation.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
    );
  }

  void _openMessaging() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const MessagingListScreen()),
    );
  }

  void _openPostComposer() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CreatePostSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.currentUser;
    if (user == null) return const SizedBox.shrink();

    // Sync controller if cleared externally
    if (appState.searchQuery.isEmpty && _searchCtrl.text.isNotEmpty) {
      _searchCtrl.clear();
    }

    // Map bottom bar index (0,1,2=Post,3,4) -> IndexedStack index (0,1,2,3)
    final stackIndex = switch (appState.activeTabIndex) {
      0 => 0,
      1 => 1,
      3 => 2,
      4 => 3,
      _ => 0,
    };

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 62,
        titleSpacing: 12,
        title: Row(
          children: [
            InkWell(
              onTap: _openProfile,
              borderRadius: BorderRadius.circular(24),
              child: Tooltip(
                message: 'Open Profile',
                child: AvatarBadge(
                  initials: user.avatarInitials,
                  colorValue: user.avatarColorValue,
                  radius: 19,
                  showOpenToWorkRing: user.openToOpportunities,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 40,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: appState.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search peers, mentors, internships, skills...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: appState.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              appState.setSearchQuery('');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    fillColor: AppColors.primarySoft.withValues(alpha: 0.45),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Messaging',
              onPressed: _openMessaging,
              icon: Badge(
                isLabelVisible: appState.unreadMessagesCount > 0,
                label: Text('${appState.unreadMessagesCount}'),
                child: const Icon(Icons.chat_bubble_outline),
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: IndexedStack(
            index: stackIndex,
            children: [
              HomeFeedTab(onOpenProfile: _openProfile),
              const NetworkTab(),
              const NotificationsTab(),
              const JobsLearningTab(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primarySoft,
        selectedIndex: appState.activeTabIndex,
        onDestinationSelected: (index) {
          if (index == 2) {
            _openPostComposer();
            return;
          }
          appState.setTab(index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppColors.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: appState.pendingInvitationsCount > 0,
              label: Text('${appState.pendingInvitationsCount}'),
              child: const Icon(Icons.people_outline),
            ),
            selectedIcon: Badge(
              isLabelVisible: appState.pendingInvitationsCount > 0,
              label: Text('${appState.pendingInvitationsCount}'),
              child: const Icon(Icons.people, color: AppColors.primary),
            ),
            label: 'Network',
          ),
          const NavigationDestination(
            icon: Icon(Icons.add_box_outlined),
            selectedIcon: Icon(Icons.add_box, color: AppColors.primary),
            label: 'Post',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: appState.unreadNotificationsCount > 0,
              label: Text('${appState.unreadNotificationsCount}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: appState.unreadNotificationsCount > 0,
              label: Text('${appState.unreadNotificationsCount}'),
              child: const Icon(Icons.notifications, color: AppColors.primary),
            ),
            label: 'Alerts',
          ),
          const NavigationDestination(
            icon: Icon(Icons.work_outline),
            selectedIcon: Icon(Icons.work, color: AppColors.primary),
            label: 'Jobs',
          ),
        ],
      ),
    );
  }
}
