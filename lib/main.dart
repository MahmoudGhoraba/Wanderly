import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/services/notification_service.dart';
import 'core/utils/firestore_seeder.dart';
import 'firebase/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  await Supabase.initialize(
    url: 'https://gehfrdskbwcobjzpuxnp.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdlaGZyZHNrYndjb2JqenB1eG5wIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg1MTkxNDIsImV4cCI6MjA5NDA5NTE0Mn0.Swe1Jjvgj_KpXmSEAZpghNKVmwelValwy5-uHuEbV1M',
  );

  // Match system chrome to the Stitch surface color (#fbf8fe)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light, // iOS
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  // Enable edge-to-edge rendering so the Stitch surface fills the full screen
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await NotificationService.instance.init();

  await FirestoreSeeder.seedDemoSuperUsers();
  await FirestoreSeeder.seedNewCairoPlaces();
  await FirestoreSeeder.seedCairoPlaces();
  await FirestoreSeeder.seedWorldPlaces();

  runApp(const ProviderScope(child: WanderlyApp()));
}
