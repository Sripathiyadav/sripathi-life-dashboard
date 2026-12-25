/// Text saved under a name on this device.
abstract interface class KeyValueStore {
  Iterable<String> get keys;
  String? read(String key);
  void write(String key, String value);
  void remove(String key);
}
