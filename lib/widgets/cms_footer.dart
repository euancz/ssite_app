import 'site_content.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_theme.dart';

class CmsFooter extends StatelessWidget {
  const CmsFooter({super.key, this.section = 'app-footer'});
  final String section;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Color(0xff8ad5f4),
      border: Border(top: BorderSide(color: blue, width: 2)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                context.sectionImage(
                  section,
                  'organization_logo_image',
                  'assets/images/ssite_logo_cropped.png',
                  width: 64,
                  height: 64,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "${context.copy(section, 'organization_line_one', 'STUDENT SOCIETY IN INFORMATION')} ${context.copy(section, 'organization_line_two', 'TECHNOLOGY EDUCATION')}",
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              context.copy(
                section,
                'description',
                'The student organization for Information Technology at Mabalacat City College.',
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              children: [
                for (final item in ['ics', 'mcc', 'ssite'])
                  context.sectionImage(
                    section,
                    {
                      'ics': 'institute_logo_image',
                      'mcc': 'college_logo_image',
                      'ssite': 'society_logo_image',
                    }[item]!,
                    'assets/images/$item-badge.png',
                    height: 64,
                    width: 64,
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              context.copy(section, 'contact_heading', 'Contact Us'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final item in [
              (
                Icons.location_on_outlined,
                context.copy(
                  section,
                  'address',
                  'Dolores, Mabalacat City College',
                ),
                context.copy(
                  section,
                  'map_url',
                  'https://www.google.com/maps/search/?api=1&query=Mabalacat%20City%20College%20Dolores',
                ),
              ),
              (
                Icons.facebook,
                context.copy(section, 'facebook_label', 'SSITE on Facebook'),
                context.copy(
                  section,
                  'facebook_url',
                  'https://www.facebook.com/ICSSSITE',
                ),
              ),
              (
                Icons.mail_outline,
                context.copy(section, 'contact_email', 'ssite@gmail.com'),
                'mailto:${context.copy(section, 'contact_email', 'ssite@gmail.com')}',
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      if (await launchUrl(
                        Uri.parse(item.$3),
                        mode: LaunchMode.externalApplication,
                      ))
                        return;
                    } catch (_) {}
                    if (context.mounted)
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Could not open ${item.$2}.')),
                      );
                  },
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    foregroundColor: ink,
                    backgroundColor: const Color(0xffdff3fc),
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(item.$1, size: 20),
                  label: Text(item.$2),
                ),
              ),
            const Divider(height: 36, color: blue, thickness: 2),
            Text(
              '? ${DateTime.now().year} Student Society in Information Technology Education, Mabalacat City College',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    ),
  );
}
