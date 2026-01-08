// Simple placeholder for Hive/local storage service

class HiveService {
  HiveService._private();
  static final HiveService instance = HiveService._private();

  Future<void> init() async {
    // TODO: initialize Hive boxes here
  }
}
