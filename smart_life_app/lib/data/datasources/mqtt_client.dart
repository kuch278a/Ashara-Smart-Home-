import 'dart:async';
import 'dart:convert';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:smart_life_app/core/errors/failures.dart';

class MqttClientWrapper {
  MqttClientWrapper._();
  static MqttClientWrapper get instance => MqttClientWrapper._();

  MqttServerClient? _client;
  StreamSubscription? _updatesSubscription;

  final StreamController<Map<String, dynamic>> messageController =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get messageStream => messageController.stream;

  Future<void> connect({
    required String host,
    required int port,
    required String clientId,
    String? username,
    String? password,
    bool useSsl = false,
  }) async {
    _client = MqttServerClient.withPort(host, clientId, port)
      ..secure = useSsl
      ..onConnected = _onConnected
      ..onDisconnected = _onDisconnected
      ..onSubscribed = _onSubscribed
      ..onSubscribeFail = _onSubscribeFail
      ..onUnsubscribed = _onUnsubscribed;

    final connMessage = await _client!.connect(username, password);
    if (connMessage?.state != MqttConnectionState.connected) {
      await disconnect();
      throw NetworkFailure(
        message: 'MQTT connect failed: ${connMessage?.state}',
      );
    }

    _updatesSubscription = _client!.updates?.listen((event) {
      for (final msg in event) {
        final topic = msg.topic;
        final payload = msg.payload;
        if (payload is MqttPublishMessage) {
          final payloadStr = MqttPublishPayload.bytesToStringAsString(
            payload.payload.message,
          );
          try {
            final json = jsonDecode(payloadStr);
            messageController.add({'topic': topic, 'payload': json});
          } catch (_) {
            messageController.add({'topic': topic, 'payload': payloadStr});
          }
        }
      }
    });
  }

  void _onConnected() {}
  void _onDisconnected() {}
  void _onSubscribed(String topic) {}
  void _onSubscribeFail(String topic) {}
  void _onUnsubscribed(String? topic) {}

  Future<void> subscribe(String topic) async {
    await _client?.subscribe(topic, MqttQos.atLeastOnce);
  }

  Future<void> unsubscribe(String topic) async {
    _client?.unsubscribe(topic);
  }

  Future<void> publish(String topic, dynamic payload) async {
    final builder = MqttClientPayloadBuilder();
    builder.addString(payload is String ? payload : payload.toString());
    _client!.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
  }

  Future<void> disconnect() async {
    await _updatesSubscription?.cancel();
    _updatesSubscription = null;
    _client?.disconnect();
    _client = null;
  }

  void dispose() {
    disconnect();
    messageController.close();
  }
}
