import 'dart:math';
import '../models/game_room.dart';
import '../models/online_player.dart';

class RoomService {
  static final Map<String, GameRoom> _rooms = {};

  static String generateRoomCode() {
    const chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

    final random = Random();

    return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  }

  static GameRoom createRoom({
    required OnlinePlayer host,
    required String category,
    required int questionCount,
    required bool blitzMode,
  }) {
    String code = generateRoomCode();

    while (_rooms.containsKey(code)) {
      code = generateRoomCode();
    }

    final room = GameRoom(
      roomCode: code,
      hostId: host.id,
      players: [host.copyWith(host: true)],
      category: category,
      questionCount: questionCount,
      blitzMode: blitzMode,
    );

    _rooms[code] = room;

    return room;
  }

  static GameRoom? joinRoom({
    required String roomCode,
    required OnlinePlayer player,
  }) {
    final room = _rooms[roomCode];

    if (room == null) {
      return null;
    }

    if (room.isFull) {
      return null;
    }

    final updated = room.copyWith(players: [...room.players, player]);

    _rooms[roomCode] = updated;

    return updated;
  }

  static GameRoom? getRoom(String roomCode) {
    return _rooms[roomCode];
  }

  static void updateRoom(GameRoom room) {
    _rooms[room.roomCode] = room;
  }

  static void removeRoom(String roomCode) {
    _rooms.remove(roomCode);
  }

  static void leaveRoom({required String roomCode, required String playerId}) {
    final room = _rooms[roomCode];

    if (room == null) return;

    final players = room.players.where((p) => p.id != playerId).toList();

    if (players.isEmpty) {
      _rooms.remove(roomCode);
      return;
    }

    final hostId = players.first.host ? players.first.id : room.hostId;

    final updated = room.copyWith(hostId: hostId, players: players);

    _rooms[roomCode] = updated;
  }

  static List<GameRoom> getAllRooms() {
    return _rooms.values.toList();
  }

  static bool roomExists(String roomCode) {
    return _rooms.containsKey(roomCode);
  }
}
