import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ExternalActions {
  static Uri phoneUri(String phoneNumber) {
    var value = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    if (value.startsWith('+')) {
      value = '+${value.substring(1).replaceAll('+', '')}';
    } else {
      value = value.replaceAll('+', '');
    }
    return Uri(scheme: 'tel', path: value);
  }

  static Uri emailUri(String emailAddress) {
    return Uri(scheme: 'mailto', path: emailAddress.trim());
  }

  static Uri directionsUri(String query) {
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    });
  }

  static Uri routeDirectionsUri(String destination) {
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination.trim(),
    });
  }

  static Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri);
    } on Exception {
      return false;
    }
  }

  static Future<bool> shareText(String text) async {
    try {
      final result = await SharePlus.instance.share(ShareParams(text: text));
      return result.status != ShareResultStatus.unavailable;
    } on Exception {
      return false;
    }
  }
}
