part of 'main_screen.dart';

enum _AccountAction { profile, notifications, workspace, refresh, signOut }

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({required this.profile, required this.size});

  final MemberProfile? profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    final words = profile?.name.trim().split(RegExp(r'\s+')) ?? [];
    final initials = words
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();
    final placeholder = ColoredBox(
      color: const Color(0xFFD9F0FA),
      child: Center(
        child: initials.isEmpty
            ? Icon(Icons.person_outline, color: navy, size: size * .52)
            : Text(
                initials,
                style: TextStyle(
                  color: navy,
                  fontSize: size * .32,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
    final photo = profile?.photoBytes;
    final url = profile?.photoUrl;
    if (photo != null || url != null) {
      return SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: photo != null
              ? Image.memory(
                  photo,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => placeholder,
                )
              : Image.network(
                  url!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
      );
    }
    return SizedBox.square(
      dimension: size,
      child: ClipOval(child: placeholder),
    );
  }
}

class _MemberAccount extends StatelessWidget {
  const _MemberAccount({required this.profile, required this.showSite});

  final bool showSite;
  final ValueNotifier<MemberProfile?> profile;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
      children: [
        ValueListenableBuilder<MemberProfile?>(
          valueListenable: profile,
          builder: (context, member, _) => Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFF4F8FA),
              border: Border(bottom: BorderSide(color: line)),
            ),
            child: Row(
              children: [
                _MemberAvatar(profile: member, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member?.name ?? 'SSITE member',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (member?.email case final email?)
                        Text(
                          email,
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (showSite) ...[
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Edit profile'),
            onTap: () => Navigator.pop(context, _AccountAction.profile),
          ),
          ValueListenableBuilder<MemberProfile?>(
            valueListenable: profile,
            builder: (context, user, _) => user?.canAccessWorkspace == true
                ? ListTile(
                    leading: const Icon(Icons.dashboard_outlined),
                    title: const Text('Staff workspace'),
                    onTap: () =>
                        Navigator.pop(context, _AccountAction.workspace),
                  )
                : const SizedBox.shrink(),
          ),
        ],
        ListTile(
          leading: const Icon(Icons.refresh_rounded),
          title: const Text('Refresh content'),
          onTap: () => Navigator.pop(context, _AccountAction.refresh),
        ),
        ListTile(
          leading: const Icon(Icons.logout_rounded),
          title: const Text('Sign out'),
          onTap: () => Navigator.pop(context, _AccountAction.signOut),
        ),
      ],
    ),
  );
}
