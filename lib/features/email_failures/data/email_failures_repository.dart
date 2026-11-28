import '../../../core/api/api_error_mapper.dart';
import '../../../core/api/api_failure.dart';
import '../../../core/api/generated/clients/email_failures_api.dart';
import '../../../core/api/generated/models/email_failure_out.dart';

/// How a read or a resend of failed emails ended.
sealed class EmailFailuresOutcome<T> {
  const EmailFailuresOutcome();
}

final class EmailFailuresRead<T> extends EmailFailuresOutcome<T> {
  const EmailFailuresRead(this.value);

  final T value;
}

final class EmailFailuresRefused<T> extends EmailFailuresOutcome<T> {
  const EmailFailuresRefused(this.failure);

  final ApiFailure failure;

  /// Whether the refusal is «not your place» and not a failure.
  bool get isForbidden => failure is ForbiddenFailure;
}

/// The emails that did not reach somebody, and one way to try again.
///
/// The server lists the most recent ones and decides which can be resent; this
/// repeats neither decision. Resending needs a connection: it sends an email,
/// and for an invitation it also replaces the person's temporary password.
class EmailFailuresRepository {
  EmailFailuresRepository(this._api);

  final EmailFailuresApi _api;

  Future<EmailFailuresOutcome<List<EmailFailureOut>>> list() =>
      _run(() => _api.listFailuresV1EmailFailuresGet());

  Future<EmailFailuresOutcome<EmailFailureOut>> resend(String id) => _run(
    () => _api.resendFailureV1EmailFailuresFailureIdResendPost(failureId: id),
  );

  Future<EmailFailuresOutcome<T>> _run<T>(Future<T> Function() call) async {
    try {
      return EmailFailuresRead(await call());
    } on Object catch (error) {
      return EmailFailuresRefused(ApiErrorMapper.fromAny(error));
    }
  }
}
