import 'package:chatflow/core/theme.dart';
import 'package:chatflow/core/utils.dart';
import 'package:chatflow/core/widgets.dart';
import 'package:chatflow/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FlowUtils', () {
    test('direct chat id is order-independent', () {
      expect(FlowUtils.directChatId('b', 'a'), 'a_b');
      expect(FlowUtils.directChatId('a', 'b'), 'a_b');
    });

    test('chat list time: today, yesterday, weekday, date', () {
      final now = DateTime(2026, 12, 20, 15, 0); // Sunday
      expect(
        FlowUtils.chatListTime(DateTime(2026, 12, 20, 9, 5), now: now),
        '9:05 AM',
      );
      expect(
        FlowUtils.chatListTime(DateTime(2026, 12, 19, 9, 5), now: now),
        'Yesterday',
      );
      expect(
        FlowUtils.chatListTime(DateTime(2026, 12, 16, 9, 5), now: now),
        'Wednesday',
      );
      expect(
        FlowUtils.chatListTime(DateTime(2026, 11, 2, 9, 5), now: now),
        '02/11/2026',
      );
    });

    test('date separator labels', () {
      final now = DateTime(2026, 12, 20);
      expect(
        FlowUtils.dateSeparator(DateTime(2026, 12, 20, 8), now: now),
        'Today',
      );
      expect(
        FlowUtils.dateSeparator(DateTime(2026, 12, 19, 8), now: now),
        'Yesterday',
      );
      expect(
        FlowUtils.dateSeparator(DateTime(2026, 12, 1, 8), now: now),
        '1 December 2026',
      );
    });

    test('last seen respects privacy', () {
      expect(
        FlowUtils.lastSeenText(
          online: true,
          lastSeen: null,
          privacyAllows: false,
        ),
        '',
      );
      expect(
        FlowUtils.lastSeenText(
          online: true,
          lastSeen: null,
          privacyAllows: true,
        ),
        'online',
      );
    });

    test('duration text', () {
      expect(FlowUtils.durationText(65), '1:05');
      expect(FlowUtils.durationText(3725), '1:02:05');
    });

    test('media previews', () {
      expect(FlowUtils.previewForType('image', ''), '📷 Photo');
      expect(FlowUtils.previewForType('voice', ''), '🎙️ Voice message');
      expect(FlowUtils.previewForType('text', 'hello'), 'hello');
    });
  });

  group('ticks', () {
    test('sent -> delivered -> read', () {
      TickState t({
        bool read = false,
        List readBy = const [],
        List del = const [],
      }) => tickState(
        isRead: read,
        readBy: readBy,
        deliveredTo: del,
        otherUid: 'other',
        readReceiptsAllowed: true,
        myUid: 'me',
      );
      expect(t(), TickState.sent);
      expect(t(del: ['other']), TickState.delivered);
      expect(t(read: true, readBy: ['other'], del: ['other']), TickState.read);
    });

    test('read receipts off caps at delivered', () {
      final s = tickState(
        isRead: true,
        readBy: const ['other'],
        deliveredTo: const ['other'],
        otherUid: 'other',
        readReceiptsAllowed: false,
        myUid: 'me',
      );
      expect(s, TickState.delivered);
    });

    test('group read needs everyone', () {
      final s = tickState(
        isRead: false,
        readBy: const ['a'],
        deliveredTo: const ['a', 'b'],
        otherUid: '',
        readReceiptsAllowed: true,
        isGroup: true,
        participants: const ['me', 'a', 'b'],
        myUid: 'me',
      );
      expect(s, TickState.delivered);
    });
  });

  group('call signalling states', () {
    test('status parsing and activity', () {
      expect(callStatusFrom('ringing'), CallStatus.ringing);
      expect(callStatusFrom('accepted'), CallStatus.accepted);
      expect(callStatusFrom('nope'), CallStatus.unknown);
      expect(isCallActive(CallStatus.ringing), isTrue);
      expect(isCallActive(CallStatus.ended), isFalse);
    });

    test('ringing expiry after 60s', () {
      final now = DateTime(2026, 12, 20, 12, 2);
      expect(isRingingExpired(DateTime(2026, 12, 20, 12, 0), now: now), isTrue);
      expect(
        isRingingExpired(DateTime(2026, 12, 20, 12, 1, 30), now: now),
        isFalse,
      );
    });
  });

  group('models', () {
    test('legacy message fields still parse', () {
      final m = Message('1', {
        'text': 'hi',
        'sender id': 'u1',
        'receiver id': 'u2',
        'type': 'text',
        'isRead': true,
      });
      expect(m.senderId, 'u1');
      expect(m.isRead, isTrue);
    });

    test('chat summary flags and unread', () {
      final c = ChatSummary('x', {
        'participants': ['me', 'other'],
        'pinnedBy': ['me'],
        'unreadCounts': {'me': 3},
        'typing': {
          'other': DateTime.now().millisecondsSinceEpoch,
          'me': DateTime.now().millisecondsSinceEpoch,
        },
      });
      expect(c.pinnedFor('me'), isTrue);
      expect(c.unreadFor('me'), 3);
      expect(c.typingUids('me'), ['other']);
      expect(c.otherUid('me'), 'other');
    });
  });

  testWidgets('theme + avatar + ticks render light and dark', (tester) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: flowTheme(brightness),
          home: Scaffold(
            body: Column(
              children: [
                FlowAvatar(name: 'Fahad Riaz', online: true),
                Ticks(state: TickState.read),
                UnreadBadge(count: 120),
              ],
            ),
          ),
        ),
      );
      expect(find.text('FR'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
    }
  });

  testWidgets('empty state renders at phone width', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.forum_outlined,
            title: 'No chats yet',
            subtitle: 'Start a conversation with a friend or create a group.',
            actionLabel: 'New chat',
          ),
        ),
      ),
    );
    expect(find.text('No chats yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all chat wallpapers and tick states render', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                for (var i = 0; i < Wallpapers.names.length; i++)
                  SizedBox(
                    height: 120,
                    child: ChatWallpaper(index: i, child: Text('wp$i')),
                  ),
                const Ticks(state: TickState.sent),
                const Ticks(state: TickState.delivered),
                const Ticks(state: TickState.read),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('wp0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
