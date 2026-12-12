import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:portfolio/app.dart';
import 'package:portfolio/core/services/link_service.dart';
import 'package:portfolio/core/theme/app_typography.dart';
import 'package:portfolio/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts download while Firebase starts. A font that fails to load leaves
  // its text in the fallback font; it doesn't stop the page.
  AppType.preload().ignore();
  await Future.wait([
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    AppType.preloadLoaderFont().catchError((Object _) {}),
  ]);
  runApp(PortfolioApp(
    content: ContentRepositories.firestore(FirebaseFirestore.instance),
    links: const LinkService(),
  ));
}
