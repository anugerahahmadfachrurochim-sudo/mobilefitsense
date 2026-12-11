import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/utils/helpers/profile_route.dart';

void main() {
  test('new Google user is sent to complete profile', () {
    expect(profileDestination(hasProfile: false), ProfileDestination.profile);
  });

  test('existing Google user is sent to home', () {
    expect(profileDestination(hasProfile: true), ProfileDestination.home);
  });
}
