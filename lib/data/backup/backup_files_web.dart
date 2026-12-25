import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

void downloadTextFile(String name, String text) {
  final blob = web.Blob(
    [text.toJS].toJS,
    web.BlobPropertyBag(type: 'application/json'),
  );
  final url = web.URL.createObjectURL(blob);
  web.HTMLAnchorElement()
    ..href = url
    ..download = name
    ..click();
  web.URL.revokeObjectURL(url);
}

/// The text of the file the user picks, or null when they cancel.
Future<String?> pickTextFile() {
  final result = Completer<String?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = '.json';
  // Safari only opens the file dialog of an element that is on the page.
  input.style.display = 'none';
  web.document.body?.append(input);

  void finish(FutureOr<String?> text) {
    input.remove();
    if (!result.isCompleted) result.complete(text);
  }

  input.addEventListener(
    'change',
    ((web.Event _) {
      final file = input.files?.item(0);
      finish(file?.text().toDart.then((text) => text.toDart));
    }).toJS,
  );
  input.addEventListener('cancel', ((web.Event _) => finish(null)).toJS);
  input.click();
  return result.future;
}
