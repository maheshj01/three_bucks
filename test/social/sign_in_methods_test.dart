import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:three_bucks/data/remote/firebase/firebase_social_backend.dart';
import 'package:three_bucks/domain/social/account.dart';

void main() {
  test('iOS offers Apple and Google', () {
    expect(signInMethodsFor(TargetPlatform.iOS, isWeb: false), [
      SignInMethod.apple,
      SignInMethod.google,
    ]);
  });

  test('Android and other platforms offer Google only', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.macOS, TargetPlatform.windows]) {
      expect(signInMethodsFor(platform, isWeb: false), [SignInMethod.google], reason: '$platform');
    }
  });

  test('the web offers Google only, even on an iPhone browser', () {
    expect(signInMethodsFor(TargetPlatform.iOS, isWeb: true), [SignInMethod.google]);
  });

  group('Google sign-in that ends without an account', () {
    GoogleSignInException error(GoogleSignInExceptionCode code, [String? description]) =>
        GoogleSignInException(code: code, description: description);

    test('backing out is a cancel', () {
      const canceled = GoogleSignInExceptionCode.canceled;
      expect(isGoogleCancel(error(canceled, 'activity is cancelled by the user.')), isTrue);
      expect(isGoogleCancel(error(canceled)), isTrue);
    });

    test('Google turning the app down is an error, though reported as a cancel', () {
      expect(
        isGoogleCancel(error(GoogleSignInExceptionCode.canceled, '[16] Account reauth failed.')),
        isFalse,
      );
    });

    test('anything else is an error', () {
      expect(isGoogleCancel(error(GoogleSignInExceptionCode.unknownError)), isFalse);
    });
  });
}
