/// Masks accidental phone numbers or email addresses in in-app chat messages
/// so neighbours communicate without exposing private contact details.
abstract final class ChatPrivacyGuard {
  static final RegExp _emailPattern = RegExp(
    r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b',
  );
  static final RegExp _phonePattern = RegExp(
    r'(?:\+?\d[\d\s\-()]{6,}\d)',
  );

  static ({String sanitizedText, bool wasRedacted}) sanitize(String input) {
    var result = input.trim();
    var redacted = false;

    if (_emailPattern.hasMatch(result)) {
      result = result.replaceAll(_emailPattern, '[private email hidden]');
      redacted = true;
    }

    if (_phonePattern.hasMatch(result)) {
      result = result.replaceAll(_phonePattern, '[private number hidden]');
      redacted = true;
    }

    return (sanitizedText: result, wasRedacted: redacted);
  }
}
