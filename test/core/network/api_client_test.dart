import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:final_ucp/core/errors/exceptions.dart';
import 'package:final_ucp/core/network/api_client.dart';

void main() {
  group('ApiClient', () {
    test(
      'maps invalid credentials response to user friendly message',
      () async {
        final client = ApiClient(
          MockClient(
            (_) async => http.Response(
              '{"success":false,"message":"Invalid credentials"}',
              401,
            ),
          ),
        );

        expect(
          () => client.post<Map<String, dynamic>>('/auth/login'),
          throwsA(
            isA<ServerException>().having(
              (exception) => exception.message,
              'message',
              'Email atau password salah',
            ),
          ),
        );
      },
    );
  });
}
