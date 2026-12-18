class JsonImportService {
  const JsonImportService();

  Object? import(String source) {
    if (source.isEmpty) {
      return null;
    }
    return source;
  }
}
