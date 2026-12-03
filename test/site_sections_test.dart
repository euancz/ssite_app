import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ssiteapp/services/cms_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'section editor merges CMS defaults with the saved revision and image',
    () async {
      final api = CmsApi(
        client: MockClient((request) async {
          if (request.url.path.endsWith('ssite_app_sections')) {
            return http.Response(
              jsonEncode({
                'home-banner': {
                  'revision': 4,
                  'content': {
                    'heading': 'School news',
                    'logo_image': 'site-sections/logo.jpg',
                  },
                },
              }),
              200,
            );
          }
          return http.Response('{"role":"adviser"}', 200);
        }),
      );
      final page = await api.toolPage('sections/home-banner', {});
      final items = page['items'] as List;
      expect(items.first['image'], endsWith('/site-sections/logo.jpg'));
      final fields = {
        for (final field in items.last['fields']) field['key']: field['value'],
      };
      expect(fields['revision'], '4');
      expect(fields['heading'], 'School news');
      expect(fields['campus'], 'Mabalacat City College');
    },
  );

  test('non-adviser workspace has no section editor', () async {
    final api = CmsApi(
      client: MockClient(
        (request) async => http.Response('{"role":"admin","modules":[]}', 200),
      ),
    );
    final workspace = await api.toolPage('workspace', {});
    expect(jsonEncode(workspace), isNot(contains('Edit site sections')));
    await expectLater(api.toolPage('sections', {}), throwsFormatException);
  });
}
