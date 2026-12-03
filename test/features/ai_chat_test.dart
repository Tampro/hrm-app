import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:attendance/core/network/api_client.dart';
import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/storage/token_storage.dart';
import 'package:attendance/features/ai_chat/ai_chat_controller.dart';
import 'package:attendance/features/ai_chat/ai_consent.dart';
import 'package:attendance/features/ai_chat/presentation/ai_chat_page.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart' hide Gradient;
import 'package:attendance/features/ai_chat/data/ai_chat_models.dart';
import 'package:attendance/features/ai_chat/data/ai_chat_repository.dart';
import 'package:attendance/features/auth/data/auth_models.dart';
import 'package:attendance/features/auth/data/auth_repository.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/features/employee/data/employee_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Future<List<AiChatEvent>> parse(String text) =>
    Stream.value(text).transform(const LineSplitter()).transform(const SseParser()).toList();

/// Answers /ai/chat with a fixed SSE body (or an error JSON with [status]).
class _Gateway implements HttpClientAdapter {
  _Gateway(this.body, {this.status = 200});
  final String body;
  final int status;
  Object? sent;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? b, Future<void>? c) async {
    sent = o.data;
    return ResponseBody.fromString(body, status, headers: {
      Headers.contentTypeHeader: [status == 200 ? 'text/event-stream' : Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

ApiClient _api(_Gateway g) =>
    ApiClient(baseUrl: 'http://gw/api/v1', tokens: MemoryTokenStorage(), dio: Dio()..httpClientAdapter = g);

/// Real answer shape seen on the stack (2026-12-03): `event:x` without a space.
const liveError = 'event:start\ndata:{"conversationId":"c15e"}\n\n'
    'event:error\ndata:{"code":"AIC_004","message":"Trợ lý AI tạm thời không khả dụng."}\n\n';

const happy = 'event: start\ndata: {"conversationId":"c1"}\n\n'
    ': keep-alive\n\n'
    'event: token\ndata: {"content":"Bước 1: "}\n\n'
    'event: token\ndata: {"content":"tạo đơn."}\n\n'
    'event: done\ndata: {"conversationId":"c1"}\n\n';

class _FakeRepo implements AiChatRepository {
  _FakeRepo(this.events);
  final List<AiChatEvent> events;
  final asked = <(String, String?)>[];
  Completer<void>? gate;

  @override
  Stream<AiChatEvent> ask(String message,
      {String? conversationId, List<AiAttachment> attachments = const [], CancelToken? cancel}) async* {
    asked.add((message, conversationId));
    if (gate != null) await gate!.future;
    for (final e in events) {
      yield e;
    }
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

SessionController _session() {
  final api = ApiClient(baseUrl: 'http://gw/api/v1', tokens: MemoryTokenStorage());
  return SessionController(AuthRepository(api, MemoryTokenStorage()), EmployeeRepository(api))
    ..user.value = CurrentUser(userId: '1', username: 'e', permissions: ['AI_KNOWLEDGE_USE']);
}

void main() {
  setUp(Get.reset);

  test('SSE: live format (no space), comments, spaced fields', () async {
    final live = await parse(liveError);
    expect(live[0], isA<AiChatStarted>().having((e) => e.conversationId, 'id', 'c15e'));
    expect(live[1], isA<AiChatFailed>().having((e) => e.code, 'code', 'AIC_004'));

    final ok = await parse(happy);
    expect(ok.whereType<AiChatToken>().map((t) => t.content).join(), 'Bước 1: tạo đơn.');
    expect(ok.last, isA<AiChatDone>());
  });

  test('SSE: multi-line data is joined; unknown events are ignored', () async {
    final e = await parse('event: ping\ndata: {}\n\nevent: token\ndata: {"content":\ndata: "x"}\n\n');
    expect(e.single, isA<AiChatToken>().having((t) => t.content, 'content', 'x'));
  });

  test('attachment rules mirror the backend', () {
    expect(AiAttachmentRules.check('png', 4 * 1024 * 1024), isNull);
    expect(AiAttachmentRules.check('jpg', 6 * 1024 * 1024), 'AIC_011');
    expect(AiAttachmentRules.check('docx', 20 * 1024 * 1024), isNull);
    expect(AiAttachmentRules.check('pdf', 10), 'AIC_010', reason: 'PDF is not accepted');
    expect(AiAttachmentRules.check('PNG', 10), isNull);
  });

  test('repository streams the answer and sends JSON without files', () async {
    final g = _Gateway(happy);
    final events = await AiChatRepository(_api(g)).ask('Quy trình?').toList();
    expect(events.whereType<AiChatToken>().length, 2);
    expect(g.sent, {'message': 'Quy trình?'});
  });

  test('repository: an error before the stream becomes ApiException with the code', () async {
    final g = _Gateway(jsonEncode({'result': false, 'code': 'AIC_003', 'message': 'Quá 10 câu/phút'}), status: 429);
    await expectLater(
      AiChatRepository(_api(g)).ask('x').toList(),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'AIC_003')),
    );
  });

  test('controller: tokens build the answer; the conversation id is reused', () async {
    final repo = _FakeRepo([const AiChatStarted('c1'), const AiChatToken('Xin '), const AiChatToken('chào'), const AiChatDone('c1')]);
    final c = AiChatController(repo, _session());
    await c.ask('Hi');
    await c.ask('Tiếp');
    expect(c.messages[1].text.value, 'Xin chào');
    expect(repo.asked, [('Hi', null), ('Tiếp', 'c1')]);
    expect(c.busy.value, isFalse);
  });

  test('controller: AIC_004 shows the message; AIC_001 locks the feature', () async {
    final c = AiChatController(_FakeRepo([const AiChatFailed('AIC_004', 'Thử lại sau')]), _session());
    await c.ask('x');
    expect(c.messages.last.error.value, 'Thử lại sau');
    expect(c.unavailable.value, isFalse);

    final c2 = AiChatController(_FakeRepo([const AiChatFailed('AIC_001', 'Chưa cấu hình')]), _session());
    await c2.ask('x');
    expect(c2.unavailable.value, isTrue);
  });

  test('controller: one question at a time; new conversation forgets the id', () async {
    final repo = _FakeRepo([const AiChatStarted('c9'), const AiChatDone('c9')])..gate = Completer<void>();
    final c = AiChatController(repo, _session());
    final first = c.ask('a');
    await c.ask('b'); // ignored while busy
    repo.gate!.complete();
    await first;
    expect(repo.asked.length, 1);

    c.newConversation();
    repo.gate = null;
    await c.ask('c');
    expect(repo.asked.last, ('c', null));
    expect(c.messages.length, 2);
  });

  test('logout clears the conversation', () async {
    final s = _session();
    final c = AiChatController(_FakeRepo([const AiChatToken('x')]), s)..onInit();
    await c.ask('q');
    s.user.value = null;
    await Future<void>.delayed(Duration.zero);
    expect(c.messages, isEmpty);
  });

  testWidgets('nothing is sent before the user agrees to the third-party AI; asked only once', (tester) async {
    Get.reset();
    final repo = _FakeRepo([const AiChatToken('ok')]);
    Get.put(AiChatController(repo, _session()));
    Get.put(AiConsent.memory());
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: AppLocalizations.supportedLocales,
      home: AiChatPage(),
    ));
    Future<void> ask(String q) async {
      await tester.enterText(find.byType(TextField), q);
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
    }

    await ask('first');
    expect(find.text('Send questions to an external AI service?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.asked, isEmpty, reason: 'declined: nothing leaves the device');

    await ask('second');
    await tester.tap(find.text('Agree'));
    await tester.pumpAndSettle();
    expect(repo.asked.single.$1, 'second');

    await ask('third');
    expect(find.text('Send questions to an external AI service?'), findsNothing);
    expect(repo.asked.length, 2);
    Get.reset();
  });
}
