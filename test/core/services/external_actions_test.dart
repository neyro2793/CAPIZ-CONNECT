import 'package:capiz_connect/core/services/external_actions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Phone handoff normalizes formatting without placing a call', () {
    expect(
      ExternalActions.phoneUri('+63 (36) 123-4567').toString(),
      'tel:+63361234567',
    );
    expect(
      ExternalActions.phoneUri('(036) 123-4567').toString(),
      'tel:0361234567',
    );
  });

  test('Email and map handoffs use explicit external URIs', () {
    expect(
      ExternalActions.emailUri('office@example.gov.ph').toString(),
      'mailto:office@example.gov.ph',
    );
    final directions = ExternalActions.directionsUri('Roxas City, Capiz');
    expect(directions.scheme, 'https');
    expect(directions.host, 'www.google.com');
    expect(directions.queryParameters['query'], 'Roxas City, Capiz');

    final route = ExternalActions.routeDirectionsUri(
      'Baybay Beach, Roxas City, Capiz, Philippines',
    );
    expect(route.scheme, 'https');
    expect(route.host, 'www.google.com');
    expect(route.path, '/maps/dir/');
    expect(route.queryParameters['api'], '1');
    expect(
      route.queryParameters['destination'],
      'Baybay Beach, Roxas City, Capiz, Philippines',
    );
    expect(route.queryParameters.containsKey('origin'), isFalse);
  });
}
