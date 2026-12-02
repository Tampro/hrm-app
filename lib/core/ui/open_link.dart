import 'dart:io';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/env.dart';

/// Links from the backend are built for the gateway's public host. On the
/// Android emulator `localhost` is the emulator itself: point such links at
/// the host of [Env.apiBaseUrl] (e.g. 10.0.2.2) instead.
Uri? resolveLink(String? url) {
  if (url == null || url.isEmpty) return null;
  final uri = Uri.tryParse(url);
  if (uri == null) return null;
  final api = Uri.parse(Env.apiBaseUrl);
  if (!uri.hasScheme) return api.resolve(url);
  if ((uri.host == 'localhost' || uri.host == '127.0.0.1') && uri.host != api.host) {
    return uri.replace(host: api.host);
  }
  return uri;
}

/// Opens a time-limited file link (document, attachment) in the browser or viewer.
Future<void> openLink(String? url, {void Function()? onError}) async {
  final uri = resolveLink(url);
  if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    onError?.call();
  }
}

/// Saves [bytes] as [fileName] in the app's temp folder and opens it with the
/// system viewer (PDF letters). Returns false when nothing can open it.
Future<bool> openBytes(List<int> bytes, String fileName) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes, flush: true);
  final result = await OpenFilex.open(file.path, type: 'application/pdf');
  return result.type == ResultType.done;
}
