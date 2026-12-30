import 'dart:convert';
import 'dart:io';

import 'package:flutter_mydompet/features/online/services/api_client.dart';
import 'package:flutter_mydompet/features/online/services/session_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Server tiruan yang selalu membalas [status] dan [body].
Future<(HttpServer, List<String>)> fakeServer(int status, String body) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final requests = <String>[];
  server.listen((request) async {
    final sent = await utf8.decodeStream(request);
    final auth = request.headers.value(HttpHeaders.authorizationHeader);
    requests.add('${request.method} ${request.uri.path} $auth $sent');
    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(body);
    await request.response.close();
  });
  addTearDown(() => server.close(force: true));
  return (server, requests);
}

ApiClient client(HttpServer server) =>
    ApiClient('http://127.0.0.1:${server.port}/', token: 'abc');

Matcher apiError(String message, [int? status]) => throwsA(
      isA<ApiException>()
          .having((e) => e.message, 'message', message)
          .having((e) => e.statusCode, 'statusCode', status),
    );

void main() {
  test('unggah mengirim token dan isi cadangan', () async {
    final (server, requests) = await fakeServer(201, '{"id":1}');
    await client(server).upload(name: 'Juli ☕', data: '{}');

    expect(
      requests.single,
      'POST /api/backups Bearer abc {"name":"Juli ☕","data":"{}"}',
    );
  });

  test('daftar cadangan terbaca', () async {
    final (server, _) = await fakeServer(
      200,
      '[{"id":3,"name":"Juli","size":2048,'
      '"createdAt":"2027-01-08T10:00:00.000Z"}]',
    );
    final backups = await client(server).listBackups();

    expect(backups.single.name, 'Juli');
    expect(backups.single.size, 2048);
  });

  test('pesan dan status server diteruskan', () async {
    final (server, _) = await fakeServer(401, '{"message":"Silakan login"}');

    await expectLater(
      client(server).listBackups(),
      apiError('Silakan login', 401),
    );
  });

  test('balasan yang bukan dari DompetKos ditolak', () async {
    final (server, _) = await fakeServer(200, '<html></html>');

    await expectLater(
      client(server).listBackups(),
      apiError('Balasan server tidak dikenali'),
    );
  });

  test('server mati memberi pesan offline', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final api = client(server);
    await server.close(force: true);

    await expectLater(api.listBackups(), apiError(ApiClient.offlineMessage));
  });

  test('alamat server diperiksa', () {
    expect(ApiClient.parseBase('192.168.1.5:3000'), isNull);
    expect(ApiClient.parseBase('ftp://contoh.com'), isNull);
    expect(
      ApiClient.parseBase(' https://contoh.com/ ').toString(),
      'https://contoh.com',
    );
  });

  test('sesi tersimpan dan hilang saat keluar', () async {
    SharedPreferences.setMockInitialValues({});
    const account = Account(token: 't', name: 'Ani', email: 'ani@x.com');

    await SessionStore.save('http://server:3000', account);
    expect((await SessionStore.load()).account?.name, 'Ani');

    await SessionStore.logout();
    final session = await SessionStore.load();
    expect(session.account, isNull);
    expect(session.serverUrl, 'http://server:3000');
  });
}
