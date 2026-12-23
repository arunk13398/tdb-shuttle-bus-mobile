import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  final WebSocketChannel channel;

  WebSocketService(String url)
      : channel = WebSocketChannel.connect(Uri.parse(url)) {
    _waitForConnection();
  }

  Future<void> _waitForConnection() async {
    channel.ready;
  }
  Stream get stream => channel.stream;

  Future<void> sendMessage(Map<String, dynamic> message) async {
    final jsonString = json.encode(message);
    if (channel.closeCode == null) {
      channel.sink.add(jsonString);
    } else {
    }
  }

  Future<void> initialMessage(Map<String, dynamic> message) async {
    final jsonString = json.encode(message);
    channel.sink.add(jsonString);
  }

  Future<void> dispose() async {
    if (channel.closeCode == null) {
      await channel.sink.close();
    }
  }
}
