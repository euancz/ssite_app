import '../../widgets/site_content.dart';
import 'package:flutter/material.dart';

import '../../app_theme.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../widgets/cms_footer.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.errorMessage,
    required this.onSignIn,
    this.onPolicies,
  });
  final String? errorMessage;
  final Future<void> Function() onSignIn;
  final VoidCallback? onPolicies;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _openingSignIn = false;
  String? _launchError;

  Future<void> _signInWithMicrosoft() async {
    setState(() {
      _openingSignIn = true;
      _launchError = null;
    });
    try {
      await widget.onSignIn();
    } catch (_) {
      if (mounted) {
        setState(
          () => _launchError =
              'Could not open Microsoft sign-in. Check your internet connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _openingSignIn = false);
    }
  }

  final community = GlobalKey(), mobile = GlobalKey();
  void jump(GlobalKey section) {
    final anchor = section.currentContext;
    if (anchor != null)
      Scrollable.ensureVisible(
        anchor,
        duration: const Duration(milliseconds: 300),
      );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFEDF7FB),
    body: SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: const Color(0xff8ad5f4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 72),
                      child: Row(
                        children: [
                          context.sectionImage(
                            'landing-header',
                            'logo_image',
                            'assets/images/ssite_logo_cropped.png',
                            height: 42,
                            width: 42,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.copy(
                                    'landing-header',
                                    'initials',
                                    'SSITE',
                                  ),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  context.copy(
                                    'landing-header',
                                    'campus',
                                    'Mabalacat City College',
                                  ),
                                  style: TextStyle(fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            onPressed: _openingSignIn
                                ? null
                                : _signInWithMicrosoft,
                            icon: const _MicrosoftMark(),
                            label: Text(
                              context.copy(
                                'landing-header',
                                'sign_in_link',
                                'Sign in',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () => jump(community),
                          child: Text(
                            context.copy(
                              'landing-header',
                              'community_link',
                              'Community',
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => jump(mobile),
                          child: Text(
                            context.copy(
                              'landing-header',
                              'mobile_link',
                              'Mobile app',
                            ),
                          ),
                        ),
                        if (widget.onPolicies != null)
                          TextButton(
                            onPressed: widget.onPolicies,
                            child: Text(
                              context.copy(
                                'landing-header',
                                'policies_link',
                                'Policies',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 38, 20, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.copy(
                          'landing-welcome',
                          'eyebrow',
                          'SSITE at Mabalacat City College',
                        ),
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.3,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Semantics(
                        header: true,
                        child: Text.rich(
                          TextSpan(
                            text:
                                "${context.copy('landing-welcome', 'headline', 'Campus life.')}\n",
                            children: [
                              TextSpan(
                                text: context.copy(
                                  'landing-welcome',
                                  'accent_heading',
                                  'Closer to you.',
                                ),
                                style: TextStyle(color: Color(0xFF155571)),
                              ),
                            ],
                          ),
                          style: TextStyle(
                            fontSize: 42,
                            letterSpacing: -1.8,
                            height: 1.08,
                            fontWeight: FontWeight.w700,
                            color: navy,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        context.copy(
                          'landing-welcome',
                          'description',
                          'News, activities, and resources for the SSITE community at Mabalacat City College.',
                        ),
                        style: TextStyle(
                          color: muted,
                          fontSize: 14,
                          height: 1.85,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (widget.errorMessage != null ||
                          _launchError != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEEEE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _launchError ?? widget.errorMessage!,
                            style: const TextStyle(
                              color: Color(0xFF9B1C1C),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: OutlinedButton.icon(
                            onPressed: _openingSignIn
                                ? null
                                : _signInWithMicrosoft,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: navy,
                              side: const BorderSide(color: Color(0xFFA4B9C4)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            icon: _openingSignIn
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: navy,
                                    ),
                                  )
                                : const _MicrosoftMark(),
                            label: Text(
                              context.copy(
                                'landing-welcome',
                                'sign_in_button',
                                'Sign in with Microsoft',
                              ),
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        context.copy(
                          'landing-welcome',
                          'account_note',
                          'Use your MCC Microsoft account to get started.',
                        ),
                        style: TextStyle(color: muted, fontSize: 11),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => jump(community),
                          icon: const Icon(Icons.expand_more),
                          iconAlignment: IconAlignment.end,
                          label: Text(
                            context.copy(
                              'landing-welcome',
                              'explore_link',
                              'Explore SSITE',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 340),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: navy),
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: const [
                                BoxShadow(color: navy, offset: Offset(4, 4)),
                              ],
                            ),
                            child: CustomPaint(
                              painter: _LoginGridPainter(),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  22,
                                  20,
                                  22,
                                  14,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            "${context.copy('landing-welcome', 'poster_name_line_one', 'STUDENT SOCIETY IN')}\n${context.copy('landing-welcome', 'poster_name_line_two', 'INFORMATION TECHNOLOGY EDUCATION')}",
                                            style: TextStyle(
                                              fontSize: 8,
                                              letterSpacing: .6,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        context.sectionImage(
                                          'landing-welcome',
                                          'poster_logo_image',
                                          'assets/images/ssite-badge.png',
                                          width: 32,
                                          height: 32,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      context.copy(
                                        'landing-welcome',
                                        'poster_initials',
                                        'SSITE',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 82,
                                        height: 1.05,
                                        letterSpacing: -4,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    context.sectionImage(
                                      'landing-welcome',
                                      'mascot_image',
                                      'assets/images/rawri-26-27-community.jpg',
                                      height: 190,
                                      fit: BoxFit.contain,
                                      semanticLabel: context.copy(
                                        'landing-welcome',
                                        'mascot_description',
                                        'SSITE wolf mascot in a hoodie',
                                      ),
                                    ),
                                    const Divider(),
                                    Text(
                                      "${context.copy('landing-welcome', 'motto_line_one', 'Different minds.')} ${context.copy('landing-welcome', 'motto_line_two', 'One pack.')}",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.copy(
                          'landing-welcome',
                          'caption',
                          'Student Society in Information Technology Education',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: muted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ColoredBox(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 32),
                child: Column(
                  key: community,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.copy(
                        'landing-community',
                        'heading',
                        'What you’ll find on SSITE',
                      ),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      context.copy(
                        'landing-community',
                        'introduction',
                        'Sign in with your MCC Microsoft account to explore the site.',
                      ),
                    ),
                    for (final entry in [
                      (
                        context.copy(
                          'landing-community',
                          'articles_title',
                          'Articles',
                        ),
                        context.copy(
                          'landing-community',
                          'articles_description',
                          'SSITE announcements, news, and student stories.',
                        ),
                      ),
                      (
                        context.copy(
                          'landing-community',
                          'activities_title',
                          'Activities & achievements',
                        ),
                        context.copy(
                          'landing-community',
                          'activities_description',
                          'Upcoming events and student accomplishments.',
                        ),
                      ),
                      (
                        context.copy(
                          'landing-community',
                          'documents_title',
                          'Documents',
                        ),
                        context.copy(
                          'landing-community',
                          'documents_description',
                          'Files organized by category, semester, and academic year.',
                        ),
                      ),
                      (
                        context.copy(
                          'landing-community',
                          'transparency_title',
                          'Transparency',
                        ),
                        context.copy(
                          'landing-community',
                          'transparency_description',
                          'SSITE financial reports and supporting records.',
                        ),
                      ),
                    ]) ...[
                      const Divider(),
                      Text(
                        entry.$1,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(entry.$2),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              key: mobile,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.copy('landing-app', 'heading', 'SSITE mobile app'),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    context.copy(
                      'landing-app',
                      'description',
                      'Use your MCC Microsoft account to access SSITE updates and resources on your phone.',
                    ),
                  ),
                  if (context.sections case final sections?) ...[
                    for (final feature in [
                      'stories_feature',
                      'records_feature',
                      'officers_feature',
                    ])
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.check),
                        title: Text(sections.value('landing-app', feature)),
                      ),
                    if (Uri.tryParse(
                          sections.value('landing-app', 'download_url'),
                        )
                        case final Uri url
                        when ['http', 'https'].contains(url.scheme) &&
                            url.hasAuthority)
                      OutlinedButton.icon(
                        icon: const Icon(Icons.download_outlined),
                        label: Text(
                          sections.value('landing-app', 'download_button'),
                        ),
                        onPressed: () async {
                          try {
                            if (await launchUrl(
                              url,
                              mode: LaunchMode.externalApplication,
                            ))
                              return;
                          } catch (_) {}
                          if (context.mounted)
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Could not open the app download.',
                                ),
                              ),
                            );
                        },
                      ),
                  ],
                  if (widget.onPolicies != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: widget.onPolicies,
                        child: Text('Terms of Service and Privacy Policy'),
                      ),
                    ),
                ],
              ),
            ),
            if (context.sections case final sections?) ...[
              for (final section in [
                'landing-getting-started',
                'landing-policies',
                'landing-join',
              ])
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        sections.value(section, 'heading'),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        sections.value(
                          section,
                          section == 'landing-join'
                              ? 'description'
                              : 'introduction',
                        ),
                      ),
                      if (section == 'landing-getting-started')
                        for (final topic in ['account', 'profile', 'browse'])
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              sections.value(section, topic + '_heading'),
                            ),
                            subtitle: Text(
                              sections.value(section, topic + '_instructions'),
                            ),
                          ),
                      if (section == 'landing-policies')
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            sections.value(section, 'acceptable_use_heading'),
                          ),
                          subtitle: Text(
                            sections.value(section, 'acceptable_use_text'),
                          ),
                        ),
                      if (section == 'landing-join')
                        FilledButton(
                          onPressed: _openingSignIn
                              ? null
                              : _signInWithMicrosoft,
                          child: Text(
                            sections.value(section, 'sign_in_button'),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
            CmsFooter(section: 'landing-footer'),
          ],
        ),
      ),
    ),
  );
}

class _LoginGridPainter extends CustomPainter {
  const _LoginGridPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x183A9EAE)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MicrosoftMark extends StatelessWidget {
  const _MicrosoftMark();
  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 18,
    height: 18,
    child: Column(
      children: [
        Row(
          children: [
            _MicrosoftTile(color: Color(0xFFF25022)),
            SizedBox(width: 2),
            _MicrosoftTile(color: Color(0xFF7FBA00)),
          ],
        ),
        SizedBox(height: 2),
        Row(
          children: [
            _MicrosoftTile(color: Color(0xFF00A4EF)),
            SizedBox(width: 2),
            _MicrosoftTile(color: Color(0xFFFFB900)),
          ],
        ),
      ],
    ),
  );
}

class _MicrosoftTile extends StatelessWidget {
  const _MicrosoftTile({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) =>
      SizedBox(width: 8, height: 8, child: ColoredBox(color: color));
}
