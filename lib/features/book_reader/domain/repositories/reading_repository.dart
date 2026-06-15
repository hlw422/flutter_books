abstract class ReadingRepository {
  Future<String?> getPosition(String fileName);
  Future<void> savePosition(String fileName, String position);
}
