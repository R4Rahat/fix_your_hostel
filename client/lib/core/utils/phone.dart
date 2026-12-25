import 'package:url_launcher/url_launcher.dart';

Future<void> callNumber(String number) async {
  await launchUrl(Uri(scheme: 'tel', path: number));
}
