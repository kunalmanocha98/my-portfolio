import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Side effects the page triggers: opening links, the CV, the mail app, and
/// copying to the clipboard.
class LinkService {
  const LinkService();

  /// The CV, served with the site from web/. Replace the file to update it.
  static const cvFile = 'Kunal-Manocha-CV.pdf';

  Future<void> open(String url) =>
      launchUrl(Uri.parse(url), webOnlyWindowName: '_blank');

  Future<void> openCv() =>
      launchUrl(Uri.base.resolve(cvFile), webOnlyWindowName: '_blank');

  Future<void> email(String to, {String subject = '', String body = ''}) =>
      launchUrl(mailto(to, subject: subject, body: body));

  /// Whether [text] reached the clipboard. Browsers can refuse the write
  /// (no permission, page not focused), which Flutter reports by throwing.
  Future<bool> copy(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      return true;
    } on PlatformException {
      return false;
    }
  }

  /// `Uri(queryParameters:)` encodes spaces as '+', which mail apps show
  /// literally, so the query is percent-encoded by hand.
  static Uri mailto(String to, {String subject = '', String body = ''}) => Uri(
        scheme: 'mailto',
        path: to,
        query: 'subject=${Uri.encodeComponent(subject)}'
            '&body=${Uri.encodeComponent(body)}',
      );
}
