/// The retry policy for every provider container in this application: none.
///
/// Riverpod 3 retries a failed provider on its own, with backoff. Here a
/// failure is already decided where it happens: the repositories return a
/// refusal instead of throwing, the offline queue owns its own retries, and a
/// 403 asked again ten times is ten requests that answer the same. So a
/// failure stays a failure until somebody refreshes, as it did under
/// Riverpod 2.
///
/// It is a function and not a line in `main.dart` so that the tests build
/// their containers with the same policy as the application.
Duration? noRetry(int retryCount, Object error) => null;
