extension IterableX<T> on Iterable<T> {
  List<T> distinctBy<K>(K Function(T element) key) {
    final seen = <K>{};
    return where((element) => seen.add(key(element))).toList();
  }
}
