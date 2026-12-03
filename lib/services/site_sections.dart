part of 'cms_api.dart';

class SiteSections extends ChangeNotifier {
  Map<String, dynamic> _definitions = {};
  Map<String, dynamic> _saved = {};
  Future<void>? _loading;
  Future<void> loadDefaults() => _loading ??= _loadDefaults();

  Future<void> _loadDefaults() async {
    _definitions = jsonDecode(
      await rootBundle.loadString('assets/site_sections.json'),
    );
    notifyListeners();
  }

  String value(String section, String field, [String fallback = '']) =>
      _saved[section]?['content']?[field] ??
      _definitions[section]?['fields']?[field] ??
      fallback;

  String? image(String section, String field) =>
      _photo(_saved[section]?['content']?[field]);

  String get policyText {
    String policy(String key) => value('policies', key);
    final email = policy('contact_email');
    return [
      value('landing-policies', 'acceptable_use_heading'),
      value('landing-policies', 'acceptable_use_text'),
      policy('terms_heading'),
      policy('terms_text'),
      "${policy('account_security')} $email.",
      policy('privacy_heading'),
      policy('account_data'),
      policy('profile_data'),
      "${policy('privacy_contact')} $email.",
    ].join('\n\n');
  }

  _Row editor(String path) {
    if (path == 'sections')
      return {
        'title': 'Site sections',
        'items': [
          _link('Preview landing page', 'landing-preview'),
          for (final entry in _definitions.entries)
            _link(entry.value['label'], 'sections/${entry.key}'),
        ],
      };
    final section = path.split('/').last;
    final definition = _definitions[section];
    if (definition == null) throw const FormatException('Unknown section.');
    final fields = (definition['fields'] as Map).keys.cast<String>();
    return {
      'title': definition['label'],
      'items': [
        for (final field in fields.where((key) => key.endsWith('_image')))
          if (image(section, field) case final String url)
            {'title': field.replaceAll('_', ' '), 'image': url},
        {
          'changes_only': true,
          ..._act('Save section', path, [
            _field('revision', _saved[section]?['revision'] ?? 0, 'hidden'),
            for (final field in fields)
              _field(
                field,
                value(section, field),
                field.endsWith('_image')
                    ? 'image'
                    : value(section, field).length > 80
                    ? 'long'
                    : 'text',
              ),
          ]),
        },
      ],
    };
  }

  void _replace(_Row rows) {
    _saved = rows;
    notifyListeners();
  }
}

extension SiteSectionAccess on CmsApi {
  Future<void> refreshSections() async {
    final token = bearer;
    await siteSections.loadDefaults();
    final rows = await _rpc('ssite_app_sections', {});
    if (token == bearer) siteSections._replace(rows);
  }

  Future<_Row> _saveSection(String section, _Row data) async {
    final fields = Map<String, dynamic>.from(data);
    final revision = int.parse(fields.remove('revision').toString());
    for (final key
        in fields.keys.where((field) => field.endsWith('_image')).toList()) {
      final bytes = base64Decode(fields[key]['data']);
      final decoder = img.findDecoderForData(bytes);
      if (decoder is! img.JpegDecoder &&
          decoder is! img.PngDecoder &&
          decoder is! img.WebPDecoder) {
        throw const FormatException('Choose a JPEG, PNG or WebP image.');
      }
      final info = decoder!.startDecode(bytes);
      if (info == null || info.width > 6000 || info.height > 6000)
        throw const FormatException(
          'Images must be at most 6000 by 6000 pixels.',
        );
      final frame = decoder.decodeFrame(0);
      if (frame == null) throw const FormatException('Unreadable image.');
      final jpeg = img.encodeJpg(img.bakeOrientation(frame));
      final ticket = await _rpc('ssite_app_section_image', {
        'section_key': section,
        'field': key,
        'encoded': base64Encode(jpeg),
      });
      await Supabase.instance.client.storage
          .from(ticket['bucket'])
          .uploadBinary(
            ticket['path'],
            jpeg,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
      fields[key] = ticket['path'];
    }
    final result = await _rpc('ssite_app_save_section', {
      'section_key': section,
      'expected_revision': revision,
      'fields': fields,
    });
    unawaited(cleanRetiredFiles().catchError((Object _) {}));
    return result;
  }
}
