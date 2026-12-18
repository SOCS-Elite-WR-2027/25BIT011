class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator instance = ServiceLocator._();
  final Map<Type, Object> _entries = <Type, Object>{};

  void register<T extends Object>(T instance) {
    _entries[T] = instance;
  }

  T get<T extends Object>() {
    final instance = _entries[T];
    if (instance == null) {
      throw StateError('No service registered for $T');
    }
    return instance as T;
  }
}
