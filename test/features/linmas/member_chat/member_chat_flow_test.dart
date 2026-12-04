import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/member_chat/presentation/pages/member_chat_list_page.dart';
import 'package:akar/features/linmas/member_chat/presentation/pages/member_chat_room_page.dart';
import 'package:akar/features/linmas/member_chat/presentation/pages/new_member_chat_page.dart';
import 'package:akar/features/linmas/member_chat/presentation/state/member_chat_mock_store.dart';
import 'package:akar/features/linmas/member_chat/presentation/widgets/member_chat_app_bar_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

GoRouter _buildTestMemberChatRouter() {
  return GoRouter(
    initialLocation: AppRouter.memberChatListPath,
    routes: [
      GoRoute(
        path: AppRouter.memberChatListPath,
        name: AppRouter.memberChatList,
        builder: (context, state) => const MemberChatListPage(),
      ),
      GoRoute(
        path: AppRouter.memberChatNewPath,
        name: AppRouter.memberChatNew,
        builder: (context, state) => const NewMemberChatPage(),
      ),
      GoRoute(
        path: AppRouter.memberChatRoomPath,
        name: AppRouter.memberChatRoom,
        builder: (context, state) => MemberChatRoomPage(
          roomId: state.pathParameters['roomId'] ?? '',
        ),
      ),
    ],
  );
}

void main() {
  const linmasUser = UserEntity(
    id: 1,
    name: 'Petugas Linmas',
    role: 'officer',
    needsDataUpdate: false,
    isDataUpdated: true,
    isInitialQuizCompleted: true,
  );

  const masyarakatUser = UserEntity(
    id: 2,
    name: 'Warga Masyarakat',
    role: 'member',
    needsDataUpdate: false,
    isDataUpdated: true,
  );

  const authLinmas = AuthAuthenticated(user: linmasUser, token: 'linmas-token');
  const authMasyarakat = AuthAuthenticated(
    user: masyarakatUser,
    token: 'member-token',
  );

  setUp(() {
    MemberChatMockStore.instance.resetForTest();
  });

  group('ASLINMAS Chat route guards', () {
    const linmasChatLocations = [
      AppRouter.memberChatListPath,
      AppRouter.memberChatNewPath,
      '/member-chat/room-regu-rw04',
    ];

    test('allows authenticated ASLINMAS to access all member chat routes', () {
      for (final location in linmasChatLocations) {
        final redirect = AppRouter.resolveRedirect(
          authState: authLinmas,
          location: location,
          hasAllPermissions: true,
          hasCompletedSurvey: true,
        );
        expect(redirect, isNull, reason: 'ASLINMAS should access $location');
      }
    });

    test('blocks Masyarakat from member chat routes to /masyarakat/main', () {
      for (final location in linmasChatLocations) {
        final redirect = AppRouter.resolveRedirect(
          authState: authMasyarakat,
          location: location,
          hasAllPermissions: true,
          hasCompletedSurvey: false,
        );
        expect(
          redirect,
          AppRouter.masyarakatMainPath,
          reason: 'Masyarakat must be blocked from $location',
        );
      }
    });

    test('redirects unauthenticated users to /welcome', () {
      final redirect = AppRouter.resolveRedirect(
        authState: const AuthUnauthenticated(),
        location: AppRouter.memberChatListPath,
        hasAllPermissions: true,
        hasCompletedSurvey: true,
      );
      expect(redirect, AppRouter.welcomePath);
    });
  });

  group('MemberChatMockStore behavior', () {
    test('tracks unread count, messages, reply, delete, DM and group creation', () {
      final store = MemberChatMockStore.instance;
      expect(store.totalUnreadCount, 3);

      store.markRoomAsRead('room-regu-rw04');
      expect(store.totalUnreadCount, 1);

      store.sendMessage(roomId: 'room-regu-rw04', text: 'Siap meluncur ke pos');
      final room = store.findRoomById('room-regu-rw04')!;
      expect(room.lastMessage?.text, 'Siap meluncur ke pos');
      expect(room.lastMessage?.isMe, isTrue);

      store.deleteOwnMessage(
        roomId: 'room-regu-rw04',
        messageId: room.lastMessage!.id,
      );
      expect(
        store.findRoomById('room-regu-rw04')!.lastMessage?.isDeleted,
        isTrue,
      );

      final contact = MemberChatMockStore.contacts.last;
      final dm = store.openOrCreateDirectRoom(contact);
      expect(store.openOrCreateDirectRoom(contact).id, dm.id);

      final group = store.createGroupRoom(
        name: 'Posko RW 07',
        members: MemberChatMockStore.contacts.take(2).toList(),
      );
      expect(group.isGroup, isTrue);
      expect(group.memberIds.length, 3);
    });
  });

  group('ASLINMAS Chat UI & navigation flows', () {
    testWidgets('AppBar chat button shows reactive unread count', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            appBar: AppBar(
              actions: [
                MemberChatAppBarButton(onPressed: () => tapped = true),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('3'), findsOneWidget);
      MemberChatMockStore.instance.markRoomAsRead('room-regu-rw04');
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);

      await tester.tap(find.byTooltip('ASLINMAS Chat'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets(
      'List filters, opens group chat, sends message, replies, deletes, and shows info',
      (tester) async {
        final router = _buildTestMemberChatRouter();
        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            routerConfig: router,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('ASLINMAS Chat'), findsOneWidget);
        expect(find.text('Regu Ronda RW 04'), findsOneWidget);
        expect(find.text('Siti Rahmawati'), findsOneWidget);

        // Filter to Grup only
        await tester.tap(find.text('Grup'));
        await tester.pumpAndSettle();
        expect(find.text('Regu Ronda RW 04'), findsOneWidget);
        expect(find.text('Siti Rahmawati'), findsNothing);

        // Open Regu Ronda RW 04
        await tester.tap(find.text('Regu Ronda RW 04'));
        await tester.pumpAndSettle();
        expect(MemberChatMockStore.instance.totalUnreadCount, 1);

        // Send a new message
        await tester.enterText(find.byType(TextField), 'Laporan gerbang aman');
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Kirim pesan'));
        await tester.pumpAndSettle();
        expect(find.text('Laporan gerbang aman'), findsOneWidget);

        // Long press own message -> Balas Pesan
        await tester.longPress(find.text('Laporan gerbang aman'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Balas Pesan'));
        await tester.pumpAndSettle();
        expect(find.text('Membalas Anda'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'Lanjut patroli blok D');
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Kirim pesan'));
        await tester.pumpAndSettle();
        expect(find.text('Lanjut patroli blok D'), findsOneWidget);

        // Long press own message -> Hapus Pesan
        await tester.longPress(find.text('Lanjut patroli blok D'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hapus Pesan'));
        await tester.pumpAndSettle();
        expect(find.text('Anda menghapus pesan ini'), findsOneWidget);

        // Open group info sheet
        await tester.tap(find.byTooltip('Info grup'));
        await tester.pumpAndSettle();
        expect(find.text('Anggota Grup (4)'), findsOneWidget);
      },
    );

    testWidgets('Creates a new group chat in Dark Mode and navigates into room', (
      tester,
    ) async {
      final router = _buildTestMemberChatRouter();
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Percakapan baru'));
      await tester.pumpAndSettle();
      expect(find.text('Mulai Percakapan'), findsOneWidget);

      await tester.tap(find.text('Buat Grup').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Nama Grup'),
        'Patroli Malam RW 09',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hendra Wijaya'));
      await tester.tap(find.text('Siti Rahmawati'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Buat Grup'));
      await tester.pumpAndSettle();

      expect(find.text('Patroli Malam RW 09'), findsWidgets);
      expect(find.text('3 anggota'), findsWidgets);
    });

    testWidgets(
      'Embedded mode omits AppPageBar while keeping search, filters, and new chat action',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: MemberChatListPage(isEmbedded: true)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppBar), findsNothing);
        expect(find.text('ASLINMAS Chat'), findsOneWidget);
        expect(find.byTooltip('Percakapan baru'), findsOneWidget);
        expect(find.text('Regu Ronda RW 04'), findsOneWidget);
      },
    );
  });
}
