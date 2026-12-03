# ELEC312 · SSITE mobile

The Flutter app displays SSITE content and lets authorized school members work with the shared CMS data. SSITE.apk is the Android evaluation build of the source in this archive.

## Install the supplied APK

On an Android device, open SSITE.apk and allow installation from the file manager if prompted. Alternatively, enable USB debugging, connect the device, and run `adb install -r SSITE.apk`. Launch **SSITE**. On first launch enter the HTTPS URL and the **publishable** key of your own configured Supabase project. Find these in the project's connection and API settings. The app saves the connection on the device. To enter different settings, clear SSITE's app storage in Android Settings.

## Prepare the shared backend

1. Follow the ELEC311 README to migrate the CMS tables in your evaluation Supabase project. Create the public bucket `ssite-public` and private bucket `ssite-private`.
2. In the Supabase SQL Editor, run each file in `supabase/migrations` once in ascending filename order. Use the project owner. This installs the mobile schema, functions and access policies.
3. In the SQL Editor, replace the bracketed placeholders below with your institution's tenant UUID and authorized email domain, then run the statement.

```sql
insert into ssite_mobile.settings
  (singleton, tenant, school_domain, private_bucket, public_bucket)
values
  (true, '<tenant UUID>'::uuid, '<school domain>', 'ssite-private', 'ssite-public')
on conflict (singleton) do update set
  tenant = excluded.tenant, school_domain = excluded.school_domain,
  private_bucket = excluded.private_bucket, public_bucket = excluded.public_bucket;
```

4. Enable the Azure provider in Supabase Authentication. Configure its Microsoft application credentials and school tenant. In Microsoft Entra, register the Web callback shown by Supabase. In Supabase's allowed redirect URLs, add `ssiteapp://auth/callback`. Sign in with an authorized school Microsoft account. The CMS role controls access to privileged features. There is no shared test password.

## Build from source

Use Flutter 3.44.9 with Dart 3.12.2, Android Studio with Android SDK and build tools, and a compatible Gradle JDK (Java 17 language target). Run `flutter doctor -v` and resolve Android toolchain items, including SDK licenses. Windows desktop plugin tooling can require Windows Developer Mode for symlinks. From the extracted folder run:

```sh
flutter pub get --enforce-lockfile
flutter test --no-pub
flutter build apk --release --no-pub
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. The Gradle configuration uses the local Android debug signing identity for evaluation. To run directly on a connected device, use `flutter run`. The same first-launch configuration screen is available in a fresh build. Keep database passwords, S3 credentials, secret keys, and Microsoft client secrets on the server.

## Example first-launch settings

See supabase.example.json for the two fields. Replace YOUR_PROJECT_REF with your Supabase project reference and replace the example key with the complete publishable key from your project's API Keys settings. Enter these two values on the APK's connection screen.
