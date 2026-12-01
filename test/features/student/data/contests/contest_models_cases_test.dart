@Timeout(Duration(seconds: 60))
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/contests/contest_models.dart';

import '../../fixtures/contest_fixture.dart';

void main() {
  group('ContestPage', () {
    for (final count in [0, 1, 12, 1001]) {
      test('should parse $count contests and discard malformed entries', () {
        final page = ContestPage.tryParse(
          pageJson([
            {'id': 'incomplete'},
            for (var i = 0; i < count; i++)
              contestSummaryJson(id: 'c$i', slug: 's$i'),
          ], totalPages: 1000000),
          ContestSummary.tryParse,
        )!;
        expect(page.items.map((c) => c.id), [
          for (var i = 0; i < count; i++) 'c$i',
        ]);
        expect(page.page, 1);
        expect(page.totalPages, 1000000);
        expect(page.hasMore, isTrue);
      });
    }
    for (final raw in [
      null,
      'bad-json',
      {'items': null},
      {'items': true},
    ]) {
      test('should reject corrupt contest page $raw', () {
        expect(ContestPage.tryParse(raw, ContestSummary.tryParse), isNull);
      });
    }
  });
  group('ContestSummary', () {
    test('should preserve long Unicode and large server counts', () {
      final title = List.filled(
        1000,
        'Thi tiếng Việt 😀 <script>x()</script>',
      ).join();
      final value = ContestSummary.tryParse({
        ...contestSummaryJson(title: title),
        'participant_count': '9007199254740991',
        'max_participants': 0,
        'prizes': [null, 1],
        'course': false,
      })!;
      expect(value.title, title);
      expect(value.participantCount, 9007199254740991);
      expect(value.maxParticipants, 0);
      expect(value.prizes, isEmpty);
      expect(value.courseTitle, isNull);
    });
    for (final field in ['id', 'slug', 'title', 'start_time', 'end_time']) {
      test('should reject summary missing required $field', () {
        expect(
          ContestSummary.tryParse({...contestSummaryJson(), field: null}),
          isNull,
        );
      });
    }
  });
  group('ContestSession', () {
    for (final field in ['attempt_id', 'deadline_at', 'server_time']) {
      test('should reject session missing required $field', () {
        expect(ContestSession.tryParse({...startJson(), field: null}), isNull);
      });
    }
    test('should allow empty questions without inventing answers', () {
      final session = ContestSession.tryParse({
        ...startJson(),
        'questions': [null, <String, Object?>{}, 3],
      })!;
      expect(session.questions, isEmpty);
      expect(session.attemptId, attemptId);
      expect(
        session.deadlineAt.difference(session.serverTime),
        const Duration(minutes: 30),
      );
    });
  });
  group('ContestMyResult', () {
    test('should distinguish hidden answers from published empty review', () {
      final hidden = ContestMyResult.tryParse({
        ...myResultJson(),
        'questions': null,
      })!;
      final published = ContestMyResult.tryParse({
        ...myResultJson(),
        'questions': <Object?>[],
      })!;
      expect(hidden.questions, isNull);
      expect(published.questions, isEmpty);
      expect(hidden.participation!.score, 20);
      expect(hidden.participation!.rank, isNull);
    });
  });
  group('ContestCertificate', () {
    for (final raw in [
      null,
      <String, Object?>{},
      {'certificate_number': ' '},
      {'certificate_number': 4},
    ]) {
      test('should reject certificate without valid number $raw', () {
        expect(ContestCertificate.tryParse(raw), isNull);
      });
    }
    test('should accept missing optional certificate metadata', () {
      final cert = ContestCertificate.tryParse({
        'certificate_number': 'CT-001',
      })!;
      expect(cert.certificateNumber, 'CT-001');
      expect(cert.userName, isEmpty);
      expect(cert.contestTitle, isEmpty);
      expect(cert.issuedAt, isNull);
      expect(cert.rank, isNull);
    });
  });
}
