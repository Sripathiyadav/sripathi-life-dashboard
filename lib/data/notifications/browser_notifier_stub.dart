import '../../domain/repositories/notifier.dart';

class BrowserNotifier implements Notifier {
  const BrowserNotifier();

  @override
  bool get isSupported => false;

  @override
  Future<bool> askPermission() async => false;

  @override
  bool show(String title, String text) => false;
}
