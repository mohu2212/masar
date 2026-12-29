/// Where one asynchronous operation stands.
///
/// Switch on it without a `default`, so a new value fails to compile until
/// every screen handles it.
enum RequestState { nothing, loading, success, error }
