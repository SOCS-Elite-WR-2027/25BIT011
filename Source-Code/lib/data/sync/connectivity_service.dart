class ConnectivityService {
  const ConnectivityService();

  Stream<bool> watchOnline() => Stream.value(false);
}
