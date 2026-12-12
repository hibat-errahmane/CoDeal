class ReturnResult {
  final bool state;
  final String message;

  const ReturnResult({this.state = false, this.message = ''});

  const ReturnResult.success([this.message = '']) : state = true;

  const ReturnResult.failure([this.message = '']) : state = false;
}
