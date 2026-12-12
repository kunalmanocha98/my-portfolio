import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';
import 'package:portfolio/core/data/firebase_paths.dart';
import 'package:url_launcher/url_launcher.dart';

/// Side effects the page triggers: opening links, the CV, the mail app, and
/// copying to the clipboard.
class LinkService {
  /// [storage] defaults to the app's Firebase Storage, looked up only when
  /// the CV is opened.
  const LinkService([this._storage]);

  final FirebaseStorage? _storage;

  Future<void> open(String url) =>
      launchUrl(Uri.parse(url), webOnlyWindowName: '_blank');

  /// Opens the CV stored at [cvPath] inside the Storage CV folder.
  Future<void> openCv(String cvPath) async {
    final url = await (_storage ?? FirebaseStorage.instance)
        .ref(FirebasePaths.cvFolder)
        .child(cvPath)
        .getDownloadURL();
    await launchUrl(Uri.parse(url), webOnlyWindowName: '_blank');
  }

  Future<void> email(String to, {String subject = '', String body = ''}) =>
      launchUrl(mailto(to, subject: subject, body: body));

  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  /// `Uri(queryParameters:)` encodes spaces as '+', which mail apps show
  /// literally, so the query is percent-encoded by hand.
  static Uri mailto(String to, {String subject = '', String body = ''}) => Uri(
        scheme: 'mailto',
        path: to,
        query: 'subject=${Uri.encodeComponent(subject)}'
            '&body=${Uri.encodeComponent(body)}',
      );
}
