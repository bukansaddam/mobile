import 'package:akar/features/linmas/member_chat/presentation/models/member_chat_models.dart';
import 'package:flutter/foundation.dart';

// shortcut: in-memory mock store for frontend-only phase, replace with MemberChatBloc + WebSocket/API repository when backend is ready
class MemberChatMockStore extends ValueNotifier<List<MemberChatRoom>> {
  MemberChatMockStore._() : super(_initialRooms());

  static final MemberChatMockStore instance = MemberChatMockStore._();

  static const String currentUserId = 'me';
  static const String currentUserName = 'Anda';
  static const String logoAssetPath = 'assets/logo_aslinmas_chat.png';

  int _messageSeq = 500;
  int _roomSeq = 100;

  static const List<MemberContact> contacts = [
    MemberContact(
      id: 'c-hendra',
      name: 'Hendra Wijaya',
      roleLabel: 'Komandan Regu',
      unit: 'Pos Ronda RW 04',
      isOnline: true,
    ),
    MemberContact(
      id: 'c-siti',
      name: 'Siti Rahmawati',
      roleLabel: 'Koordinator Wilayah',
      unit: 'Kelurahan Sukamaju',
      isOnline: true,
    ),
    MemberContact(
      id: 'c-agus',
      name: 'Agus Santoso',
      roleLabel: 'Anggota Linmas',
      unit: 'Pos Ronda RW 02',
      isOnline: false,
    ),
    MemberContact(
      id: 'c-budi',
      name: 'Budi Hartono',
      roleLabel: 'Anggota Linmas',
      unit: 'Pos Ronda RW 04',
      isOnline: true,
    ),
    MemberContact(
      id: 'c-dewi',
      name: 'Dewi Lestari',
      roleLabel: 'Petugas Administrasi',
      unit: 'Sekretariat Linmas',
      isOnline: false,
    ),
    MemberContact(
      id: 'c-ridwan',
      name: 'Ridwan Pratama',
      roleLabel: 'Anggota Linmas',
      unit: 'Pos Ronda RW 05',
      isOnline: true,
    ),
  ];

  static List<MemberChatRoom> _initialRooms() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    return [
      MemberChatRoom(
        id: 'room-regu-rw04',
        type: MemberChatType.group,
        name: 'Regu Ronda RW 04',
        subtitle: 'Koordinasi piket malam & patroli wilayah RW 04',
        memberIds: const ['me', 'c-hendra', 'c-budi', 'c-agus'],
        unreadCount: 2,
        createdAt: yesterday.add(const Duration(hours: 19)),
        messages: [
          MemberChatMessage(
            id: 'm-101',
            senderId: 'c-hendra',
            senderName: 'Hendra Wijaya',
            text:
                'Selamat malam rekan-rekan, piket shift 1 dimulai pukul 21.00 di Pos Utama RW 04.',
            sentAt: yesterday.add(const Duration(hours: 20, minutes: 30)),
            isMe: false,
          ),
          MemberChatMessage(
            id: 'm-102',
            senderId: currentUserId,
            senderName: currentUserName,
            text: 'Siap Dan, saya sudah berada di lokasi pos utama.',
            sentAt: yesterday.add(const Duration(hours: 20, minutes: 42)),
            isMe: true,
          ),
          MemberChatMessage(
            id: 'm-103',
            senderId: 'c-budi',
            senderName: 'Budi Hartono',
            text:
                'Patroli blok C dan gerbang timur baru selesai, kondisi aman terkendali.',
            sentAt: today.add(const Duration(hours: 8, minutes: 10)),
            isMe: false,
          ),
          MemberChatMessage(
            id: 'm-104',
            senderId: 'c-hendra',
            senderName: 'Hendra Wijaya',
            text:
                'Terima kasih laporannya. Nanti sore jam 16.00 ada apel singkat di balai warga.',
            sentAt: today.add(const Duration(hours: 8, minutes: 25)),
            isMe: false,
          ),
        ],
      ),
      MemberChatRoom(
        id: 'room-dm-siti',
        type: MemberChatType.direct,
        name: 'Siti Rahmawati',
        subtitle: 'Koordinator Wilayah, Kelurahan Sukamaju',
        memberIds: const ['me', 'c-siti'],
        unreadCount: 1,
        isOnline: true,
        createdAt: yesterday.add(const Duration(hours: 14)),
        messages: [
          MemberChatMessage(
            id: 'm-201',
            senderId: 'c-siti',
            senderName: 'Siti Rahmawati',
            text:
                'Pagi Pak, apakah rekap kegiatan bank sampah minggu ini sudah diunggah?',
            sentAt: today.add(const Duration(hours: 7, minutes: 50)),
            isMe: false,
          ),
        ],
      ),
      MemberChatRoom(
        id: 'room-korwil-sukamaju',
        type: MemberChatType.group,
        name: 'Koordinasi Kelurahan Sukamaju',
        subtitle: 'Kanal gabungan seluruh anggota Linmas kelurahan',
        memberIds: const [
          'me',
          'c-siti',
          'c-hendra',
          'c-dewi',
          'c-ridwan',
        ],
        unreadCount: 0,
        createdAt: yesterday.add(const Duration(hours: 9)),
        messages: [
          MemberChatMessage(
            id: 'm-301',
            senderId: 'c-dewi',
            senderName: 'Dewi Lestari',
            text:
                'Pengumuman: distribusi seragam baru untuk anggota aktif dapat diambil mulai hari Senin.',
            sentAt: yesterday.add(const Duration(hours: 15, minutes: 15)),
            isMe: false,
          ),
          MemberChatMessage(
            id: 'm-302',
            senderId: 'c-ridwan',
            senderName: 'Ridwan Pratama',
            text: 'Siap Bu Dewi, terima kasih infonya.',
            sentAt: yesterday.add(const Duration(hours: 15, minutes: 22)),
            isMe: false,
          ),
        ],
      ),
      MemberChatRoom(
        id: 'room-dm-agus',
        type: MemberChatType.direct,
        name: 'Agus Santoso',
        subtitle: 'Anggota Linmas, Pos Ronda RW 02',
        memberIds: const ['me', 'c-agus'],
        unreadCount: 0,
        isOnline: false,
        createdAt: yesterday.subtract(const Duration(days: 1)),
        messages: [
          MemberChatMessage(
            id: 'm-401',
            senderId: currentUserId,
            senderName: currentUserName,
            text: 'Mas Agus, besok jadi tukar jadwal piket jam 22.00?',
            sentAt: yesterday.add(const Duration(hours: 11, minutes: 10)),
            isMe: true,
          ),
          MemberChatMessage(
            id: 'm-402',
            senderId: 'c-agus',
            senderName: 'Agus Santoso',
            text: 'Jadi Mas, aman. Nanti saya kabari sebelum berangkat.',
            sentAt: yesterday.add(const Duration(hours: 11, minutes: 18)),
            isMe: false,
          ),
        ],
      ),
    ];
  }

  int get totalUnreadCount =>
      value.fold<int>(0, (sum, room) => sum + room.unreadCount);

  MemberChatRoom? findRoomById(String roomId) {
    for (final room in value) {
      if (room.id == roomId) return room;
    }
    return null;
  }

  MemberContact? findContactById(String contactId) {
    for (final contact in contacts) {
      if (contact.id == contactId) return contact;
    }
    return null;
  }

  List<MemberContact> membersOfRoom(MemberChatRoom room) {
    final result = <MemberContact>[];
    for (final memberId in room.memberIds) {
      if (memberId == currentUserId) {
        result.add(
          const MemberContact(
            id: currentUserId,
            name: 'Anda',
            roleLabel: 'Petugas ASLINMAS',
            unit: 'Aktif saat ini',
            isOnline: true,
          ),
        );
      } else {
        final found = findContactById(memberId);
        if (found != null) result.add(found);
      }
    }
    return result;
  }

  void markRoomAsRead(String roomId) {
    final index = value.indexWhere((r) => r.id == roomId);
    if (index == -1 || value[index].unreadCount == 0) return;
    final updated = List<MemberChatRoom>.from(value);
    updated[index] = updated[index].copyWith(unreadCount: 0);
    value = updated;
  }

  void sendMessage({
    required String roomId,
    required String text,
    MemberChatReplyRef? replyTo,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final index = value.indexWhere((r) => r.id == roomId);
    if (index == -1) return;

    final message = MemberChatMessage(
      id: 'm-${_messageSeq++}',
      senderId: currentUserId,
      senderName: currentUserName,
      text: trimmed,
      sentAt: DateTime.now(),
      isMe: true,
      replyTo: replyTo,
    );

    final updatedRoom = value[index].copyWith(
      messages: [...value[index].messages, message],
      unreadCount: 0,
    );
    final updatedList = List<MemberChatRoom>.from(value)
      ..removeAt(index)
      ..insert(0, updatedRoom);
    value = updatedList;
  }

  void deleteOwnMessage({
    required String roomId,
    required String messageId,
  }) {
    final index = value.indexWhere((r) => r.id == roomId);
    if (index == -1) return;

    final room = value[index];
    final nextMessages = room.messages.map((msg) {
      if (msg.id == messageId && msg.isMe) {
        return msg.copyWith(isDeleted: true);
      }
      return msg;
    }).toList();

    final updated = List<MemberChatRoom>.from(value);
    updated[index] = room.copyWith(messages: nextMessages);
    value = updated;
  }

  MemberChatRoom openOrCreateDirectRoom(MemberContact contact) {
    for (final room in value) {
      if (!room.isGroup && room.memberIds.contains(contact.id)) {
        return room;
      }
    }

    final newRoom = MemberChatRoom(
      id: 'room-dm-${_roomSeq++}',
      type: MemberChatType.direct,
      name: contact.name,
      subtitle: '${contact.roleLabel}, ${contact.unit}',
      memberIds: [currentUserId, contact.id],
      messages: const [],
      unreadCount: 0,
      isOnline: contact.isOnline,
      createdAt: DateTime.now(),
    );
    value = [newRoom, ...value];
    return newRoom;
  }

  MemberChatRoom createGroupRoom({
    required String name,
    required List<MemberContact> members,
  }) {
    final cleanName = name.trim();
    final ids = <String>[
      currentUserId,
      ...members.map((m) => m.id).where((id) => id != currentUserId),
    ];
    final newRoom = MemberChatRoom(
      id: 'room-group-${_roomSeq++}',
      type: MemberChatType.group,
      name: cleanName,
      subtitle: '${ids.length} anggota',
      memberIds: ids,
      messages: const [],
      unreadCount: 0,
      createdAt: DateTime.now(),
    );
    value = [newRoom, ...value];
    return newRoom;
  }

  void reset() {
    _messageSeq = 500;
    _roomSeq = 100;
    value = _initialRooms();
  }

  void resetForTest() {
    reset();
  }
}
