import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'widgets/site_content.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_theme.dart';
import 'cms_app_gate.dart';
import 'services/cms_api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const storage = FlutterSecureStorage();
  final saved = await storage.read(key: 'ssite_connection');
  if (saved != null) {
    final connection = jsonDecode(saved) as List;
    projectUrl = connection[0] as String;
    publishableKey = connection[1] as String;
  }
  if (projectUrl.isEmpty || publishableKey.isEmpty) {
    runApp(const MaterialApp(home: ConnectionSetup()));
    return;
  }
  await startApp();
}

Future<void> startApp() async {
  await Supabase.initialize(url: projectUrl, publishableKey: publishableKey);
  runApp(SSITEApp(client: Supabase.instance.client));
}

class ConnectionSetup extends StatefulWidget {
  const ConnectionSetup({super.key});
  @override
  State<ConnectionSetup> createState() => _ConnectionSetupState();
}

class _ConnectionSetupState extends State<ConnectionSetup> {
  String url = '', key = '', error = '';
  bool busy = false;

  Future<void> connect() async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        !key.trim().startsWith('sb_publishable_')) {
      setState(
        () => error =
            'Enter an HTTPS project URL and a Supabase publishable key.',
      );
      return;
    }
    setState(() => busy = true);
    projectUrl = uri.origin;
    publishableKey = key.trim();
    try {
      await Supabase.initialize(
        url: projectUrl,
        publishableKey: publishableKey,
      );
      await const FlutterSecureStorage().write(
        key: 'ssite_connection',
        value: jsonEncode([projectUrl, publishableKey]),
      );
      runApp(SSITEApp(client: Supabase.instance.client));
    } catch (_) {
      if (mounted)
        setState(() {
          busy = false;
          error =
              'Could not initialize the connection. Check your settings and restart the app.';
        });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Connect to SSITE')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Enter the Supabase settings for your evaluation project.'),
        TextField(
          decoration: const InputDecoration(labelText: 'Project URL'),
          onChanged: (v) => url = v,
        ),
        TextField(
          decoration: const InputDecoration(labelText: 'Publishable key'),
          onChanged: (v) => key = v,
        ),
        if (error.isNotEmpty) Text(error),
        FilledButton(
          onPressed: busy ? null : connect,
          child: const Text('Connect'),
        ),
      ],
    ),
  );
}

class SSITEApp extends StatelessWidget {
  const SSITEApp({super.key, required this.client});
  final SupabaseClient client;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'SSITE',
    theme: buildAppTheme(),
    builder: (context, child) =>
        SiteContent(sections: CmsApi.instance.siteSections, child: child!),
    home: CmsAppGate(client: client),
  );
}
