import '../widgets/site_content.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdfrx/pdfrx.dart';

import '../app_theme.dart';
import 'account_tools.dart';
import '../services/cms_api.dart';
import '../services/member_profile.dart';
import '../widgets/cms_hero.dart';
import '../widgets/cms_footer.dart';
import '../widgets/cms_navigation.dart';

part 'content/cms_page.dart';
part 'content/post_cards.dart';
part 'content/about_content.dart';
part 'content/document_content.dart';
part 'content/sponsor_card.dart';
part 'content/content_widgets.dart';
part 'content/global_search.dart';
part 'content/community_hero.dart';
part 'member_account.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({
    super.key,
    required this.onSignOut,
    this.api,
    this.profile,
  });
  final VoidCallback onSignOut;
  final CmsApi? api;
  final MemberProfile? profile;
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _tab = 0;
  Map<String, int> unread = {};
  int accountRequest = 0;
  late final _api = widget.api ?? CmsApi.instance;
  late final _profile = ValueNotifier<MemberProfile?>(widget.profile);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadAccount();
  }

  @override
  void didUpdateWidget(MainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profile != null) _profile.value = widget.profile;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _profile.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadAccount();
    }
  }

  Future<void> _loadAccount() async {
    if (!_api.supportsWebsite || widget.profile != null) return;
    try {
      final request = ++accountRequest;
      final user = await _api.currentUser();
      if (!mounted || request != accountRequest) return;
      _profile.value = MemberProfile.fromCms(user);
      final counts = await _api.notificationCounts();
      if (mounted && request == accountRequest) setState(() => unread = counts);
    } on CmsUnauthorized {
      if (mounted) _endSession();
    } catch (_) {
      // Keep the last known account options during a connection interruption.
    }
  }

  Future<void> _openAccount() async {
    final action = await showDialog<_AccountAction>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (ctx) => Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 72, 12, 12),
          child: Material(
            elevation: 8,
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: line),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: _MemberAccount(
                profile: _profile,
                showSite: _api.supportsWebsite,
              ),
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (action == _AccountAction.signOut) {
      _endSession();
    } else if (action == _AccountAction.refresh) {
      _keys[_tab].currentState?.reload();
      _loadAccount();
    } else if (action != null) {
      await _openTool(action);
    }
  }

  Future<void> _openTool(_AccountAction action) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AccountTools(
          api: _api,
          path: action.name,
          onUnauthorized: _endSession,
        ),
      ),
    );
    if (mounted) {
      _loadAccount();
      _keys[_tab].currentState?.reload();
    }
  }

  void _openSearch() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => _GlobalSearch(api: _api)));
  }

  void _endSession() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    widget.onSignOut();
  }

  final _keys = List.generate(5, (_) => GlobalKey<_CmsPageState>());
  void _select(int index) {
    if (_tab == index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _keys[_tab].currentState?._dismissSuggestions();
    setState(() => _tab = index);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 768;
    final logoSize = width <= 380
        ? 38.0
        : compact
        ? 42.0
        : 60.0;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: width <= 380
            ? 10
            : compact
            ? 14
            : 24,
        title: Row(
          children: [
            context.sectionImage(
              'app-header',
              'logo_image',
              'assets/images/ssite_logo_cropped.png',
              width: logoSize,
              height: logoSize,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      compact || constraints.maxWidth < 240
                          ? context.copy('app-header', 'initials', 'SSITE')
                          : "${context.copy('app-header', 'brand_line_one', 'STUDENT SOCIETY IN INFORMATION')}\n${context.copy('app-header', 'brand_line_two', 'TECHNOLOGY EDUCATION')}",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 18 : 13,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                    Text(
                      context.copy(
                        'app-header',
                        'campus',
                        'Mabalacat City College',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search all content',
            icon: const Icon(Icons.search_rounded),
            onPressed: _openSearch,
          ),
          if (_api.supportsWebsite)
            IconButton(
              tooltip: 'Notifications',
              icon: Badge.count(
                count: unread['total'] ?? 0,
                isLabelVisible: (unread['total'] ?? 0) > 0,
                child: const Icon(Icons.notifications_outlined),
              ),
              onPressed: () => _openTool(_AccountAction.notifications),
            ),
          IconButton(
            tooltip: 'Account options',
            onPressed: _openAccount,
            icon: ValueListenableBuilder<MemberProfile?>(
              valueListenable: _profile,
              builder: (_, profile, _) =>
                  _MemberAvatar(profile: profile, size: 36),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: compact
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(80),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: CmsNavigation(
                    unread: unread,
                    selectedIndex: _tab,
                    onSelect: _select,
                    compact: false,
                  ),
                ),
              ),
      ),
      body: CustomPaint(
        painter: const _GridPainter(),
        child: SafeArea(
          top: false,
          child: IndexedStack(
            index: _tab,
            children: [
              CmsPage(
                key: _keys[0],
                kind: 'home',
                onSelect: _select,
                api: widget.api,
              ),
              CmsPage(
                key: _keys[1],
                kind: 'discover',
                onSelect: _select,
                api: widget.api,
              ),
              CmsPage(
                key: _keys[2],
                kind: 'liquidations',
                onSelect: _select,
                api: widget.api,
              ),
              CmsPage(
                key: _keys[3],
                kind: 'documents',
                onSelect: _select,
                api: widget.api,
              ),
              CmsPage(
                key: _keys[4],
                kind: 'about',
                onSelect: _select,
                api: widget.api,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          compact && MediaQuery.viewInsetsOf(context).bottom == 0
          ? CmsNavigation(
              unread: unread,
              selectedIndex: _tab,
              onSelect: _select,
            )
          : null,
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()..color = const Color(0x0D17324D);
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), pen);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}
