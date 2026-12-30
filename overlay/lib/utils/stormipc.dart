// How stormchat and my other programs on the mac talk to each other
// (stormtools' docs/stormipc.md): one line of json each way, over a socket.
// Notifications go to stormstate, and it asks here for a room to be opened or
// read.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:fluffychat/config/setting_keys.dart';
import 'package:fluffychat/widgets/fluffy_chat_app.dart';
import 'package:matrix/matrix.dart';

const _me = 'stormchat';
const _wait = Duration(seconds: 3);
const _verbs = {
  'open': 'a room, by its id, in front',
  'read': 'a room, by its id, marked as read',
};

String _socket(String service) =>
    '${Platform.environment['HOME']}/.local/state/$service/sock';

InternetAddress _address(String path) =>
    InternetAddress(path, type: InternetAddressType.unix);

/// Its answer, or an exception.
Future<Object?> _call(String service, String verb, Object args) async {
  final socket = await Socket.connect(_address(_socket(service)), 0)
      .timeout(_wait);
  try {
    socket.writeln(jsonEncode({'verb': verb, 'args': args, 'from': _me}));
    final line = await utf8.decoder
        .bind(socket)
        .transform(const LineSplitter())
        .first
        .timeout(_wait);
    final said = jsonDecode(line) as Map<String, Object?>;
    if (said['error'] != null) throw Exception(said['error']);
    return said['ok'];
  } finally {
    socket.destroy();
  }
}

String _id(String roomId) => '$_me:$roomId';

/// One for each room, its last message. False if stormstate isn't there to
/// take it, so macOS can.
Future<bool> raiseNotification({
  required Room room,
  required String title,
  required String body,
  required DateTime when,
}) async {
  Map<String, Object> ask(String verb) => {
    'call': [_me, verb, room.id],
  };
  try {
    await _call('stormstate', 'notify', {
      'id': _id(room.id),
      'source': 'chat',
      'title': title,
      'body': body,
      'at': when.millisecondsSinceEpoch,
      'click': ask('open'),
      'actions': [
        {'label': 'read', ...ask('read')},
      ],
    });
    return true;
  } catch (e, s) {
    Logs().w('stormstate did not take the notification', e, s);
    return false;
  }
}

/// It's been read, here or on another device.
Future<void> clearNotification(String roomId) async {
  try {
    await _call('stormstate', 'notify', {'clear': _id(roomId)});
  } catch (e) {
    Logs().w('stormstate did not clear the notification', e);
  }
}

/// Rooms read while this wasn't running, so nobody said.
Future<void> clearRead(List<Client> clients) async {
  try {
    final topic = await _call('stormstate', 'get', 'notifications');
    final all = (topic as Map<String, Object?>)['all'] as List<Object?>? ?? [];
    for (final id in all.map((n) => (n as Map<String, Object?>)['id'])) {
      if (id is! String || !id.startsWith('$_me:')) continue;
      final roomId = id.substring(_me.length + 1);
      final room = clients.map((c) => c.getRoomById(RoomId(roomId))).nonNulls;
      if (room.isEmpty || room.every((r) => !r.isUnread)) {
        await clearNotification(roomId);
      }
    }
  } catch (e) {
    Logs().w('could not ask stormstate what is up', e);
  }
}

Future<Object?> _answer(
  Map<String, Object?> asked,
  List<Client> clients,
) async {
  final verb = asked['verb'];
  if (verb == 'verbs') return _verbs;
  if (verb == 'routes') return <Object>[];
  if (!_verbs.containsKey(verb)) throw "don't know $verb";
  final roomId = asked['args'];
  final room = clients
      .map((c) => roomId is String ? c.getRoomById(RoomId(roomId)) : null)
      .nonNulls
      .firstOrNull;
  if (room == null) throw 'no room $roomId';
  if (verb == 'open') {
    FluffyChatApp.router.go('/rooms/${room.id}?client=${room.client.clientName}');
    // it may have no window, and only macOS can bring one to the front
    await Process.run('/usr/bin/open', ['-b', 'fr.stormblessed.chat']);
  } else {
    final last = room.lastEvent?.eventId;
    if (last == null) throw 'nothing to read in $roomId';
    await room.setReadMarker(
      EventId(last),
      mRead: last,
      public: AppSettings.sendPublicReadReceipts.value,
    );
  }
  return 'done';
}

/// `clients` is the app's own list, so one that signs in later is in it.
Future<void> serveStormipc(List<Client> clients) async {
  try {
    final file = File(_socket(_me));
    await file.parent.create(recursive: true);
    // a killed one leaves its socket behind
    if (FileSystemEntity.typeSync(file.path) !=
        FileSystemEntityType.notFound) {
      await file.delete();
    }
    final server = await ServerSocket.bind(_address(file.path), 0);
    await Process.run('/bin/chmod', ['600', file.path]);
    server.listen((socket) async {
      try {
        final line = await utf8.decoder
            .bind(socket)
            .transform(const LineSplitter())
            .first
            .timeout(_wait);
        final asked = jsonDecode(line) as Map<String, Object?>;
        socket.writeln(jsonEncode({'ok': await _answer(asked, clients)}));
      } catch (e) {
        socket.writeln(jsonEncode({'error': '$e'}));
      }
      await socket.flush();
      await socket.close();
    }, onError: (Object e) => Logs().w('stormipc', e));
  } catch (e, s) {
    Logs().w('stormipc is not being served', e, s);
  }
}
