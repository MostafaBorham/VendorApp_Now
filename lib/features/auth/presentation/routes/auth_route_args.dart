class VerificationRouteArgs {
  const VerificationRouteArgs({
    required this.email,
    this.isPasswordResetFlow = false,
  });

  final String email;
  final bool isPasswordResetFlow;
}

class CreateNewPasswordRouteArgs {
  const CreateNewPasswordRouteArgs({
    this.email,
    this.resetToken,
    this.isPasswordResetFlow = false,
  });

  final String? email;
  final String? resetToken;
  final bool isPasswordResetFlow;
}
