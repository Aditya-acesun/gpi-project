import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/connection_item.dart';
import '../../state/app_state.dart';
import '../../widgets/avatar_badge.dart';
import '../messaging/messaging_screen.dart';

class NetworkTab extends StatelessWidget {
  const NetworkTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final incoming = appState.peersByStatus(ConnectionStatus.pendingIncoming);
    final suggested = appState.peersByStatus(ConnectionStatus.suggested);
    final outgoing = appState.peersByStatus(ConnectionStatus.pendingOutgoing);
    final connected = appState.peersByStatus(ConnectionStatus.connected);

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.people_alt_outlined, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Manage My Network',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${connected.length} active connections • ${incoming.length} pending invitations',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (incoming.isNotEmpty) ...[
          _SectionTitle(
            title: 'Invitations (${incoming.length})',
            subtitle: 'Peers and alumni mentors wanting to connect',
          ),
          const SizedBox(height: 8),
          ...incoming.map(
            (peer) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _InvitationCard(
                peer: peer,
                onAccept: () {
                  appState.acceptConnection(peer.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Connected with ${peer.fullName}!'),
                    ),
                  );
                },
                onIgnore: () => appState.ignoreConnection(peer.id),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        _SectionTitle(
          title: 'Recommended Peers, Mentors & Recruiters',
          subtitle: 'Matched by university, degree track, and shared skills',
        ),
        const SizedBox(height: 8),
        if (suggested.isEmpty && outgoing.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'No new suggestions match your current search.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          ...[...suggested, ...outgoing].map(
            (peer) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PeerSuggestionCard(
                peer: peer,
                onConnect: () {
                  appState.sendConnectionRequest(peer.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Connection request sent to ${peer.fullName}.'),
                    ),
                  );
                },
              ),
            ),
          ),
        const SizedBox(height: 14),
        _SectionTitle(
          title: 'Your Connections (${connected.length})',
          subtitle: 'Message mentors and classmates directly',
        ),
        const SizedBox(height: 8),
        ...connected.map(
          (peer) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                leading: AvatarBadge(
                  initials: peer.initials,
                  colorValue: peer.colorValue,
                  radius: 22,
                ),
                title: Row(
                  children: [
                    Flexible(
                      child: Text(
                        peer.fullName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    RolePill(role: peer.role),
                  ],
                ),
                subtitle: Text(
                  '${peer.headline}\n${peer.university}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: OutlinedButton.icon(
                  onPressed: () {
                    final thread = appState.openOrStartThreadWithPeer(peer);
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChatThreadScreen(threadId: thread.id),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: const Text('Message'),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({
    required this.peer,
    required this.onAccept,
    required this.onIgnore,
  });

  final NetworkPeer peer;
  final VoidCallback onAccept;
  final VoidCallback onIgnore;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AvatarBadge(
              initials: peer.initials,
              colorValue: peer.colorValue,
              radius: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          peer.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      RolePill(role: peer.role),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    peer.headline,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    peer.reason,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: onIgnore,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: const Text('Ignore'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: onAccept,
                        child: const Text('Accept'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeerSuggestionCard extends StatelessWidget {
  const _PeerSuggestionCard({
    required this.peer,
    required this.onConnect,
  });

  final NetworkPeer peer;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    final isPending = peer.status == ConnectionStatus.pendingOutgoing;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AvatarBadge(
                  initials: peer.initials,
                  colorValue: peer.colorValue,
                  radius: 23,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              peer.fullName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          RolePill(role: peer.role),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        peer.headline,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${peer.university} • ${peer.location}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                isPending
                    ? OutlinedButton.icon(
                        onPressed: null,
                        icon: const Icon(Icons.schedule, size: 16),
                        label: const Text('Pending'),
                      )
                    : OutlinedButton.icon(
                        onPressed: onConnect,
                        icon: const Icon(Icons.person_add_alt_1, size: 16),
                        label: const Text('Connect'),
                      ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              peer.reason,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (peer.sharedSkills.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: peer.sharedSkills
                    .map(
                      (s) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          s,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
