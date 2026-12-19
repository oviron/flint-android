import 'dart:convert';

import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Concord wire contract', () {
    test('ActionResult -> CoreEvent -> Log decodes Concord log envelope', () {
      const raw =
          '{"id":"","method":"message","code":0,"data":{"type":"log","data":{"LogLevel":"warning","Payload":"[TCP] concord -> example.com:443"}}}';
      final result = ActionResult.fromJson(
        json.decode(raw) as Map<String, dynamic>,
      );
      expect(result.method, ActionMethod.message);
      expect(result.code, ResultType.success);
      final event = CoreEvent.fromJson(result.data as Map<String, dynamic>);
      expect(event.type, CoreEventType.log);
      final log = Log.fromJson(event.data as Map<String, dynamic>);
      expect(log.logLevel, LogLevel.warning);
      expect(log.payload, '[TCP] concord -> example.com:443');
    });

    test('ActionResult -> CoreEvent -> TrackerInfo preserves providerChains', () {
      const raw =
          '{"id":"","method":"message","code":0,"data":{"type":"connections","data":{"connections":[{"id":"c42","upload":11,"download":22,"start":"2023-11-14T22:13:20Z","metadata":{"network":"tcp","type":"tun","sourceIP":"172.19.0.1","destinationIP":"1.1.1.1","sourcePort":"50000","destinationPort":"443","host":"example.com","process":"com.example","processPath":"","uid":10123},"chains":["node-a","auto"],"providerChains":["prov-a",""],"rule":"MATCH","rulePayload":""}]}}}';
      final result = ActionResult.fromJson(
        json.decode(raw) as Map<String, dynamic>,
      );
      final event = CoreEvent.fromJson(result.data as Map<String, dynamic>);
      expect(event.type, CoreEventType.connections);
      final list =
          (event.data as Map<String, dynamic>)['connections'] as List<dynamic>;
      final tracker = TrackerInfo.fromJson(list.single as Map<String, dynamic>);
      expect(tracker.id, 'c42');
      expect(tracker.upload, 11);
      expect(tracker.download, 22);
      expect(tracker.metadata.host, 'example.com');
      expect(tracker.chains, ['node-a', 'auto']);
      expect(tracker.providerChains, ['prov-a', '']);
    });

    test('DnsQuery decodes buffered Concord dns.watch entry', () {
      const raw =
          '{"domain":"github.com","type":"A","answers":["140.82.121.4"],"rcode":"NOERROR","error":"","delay":42,"time":"2023-11-14T22:13:20Z"}';
      final query = DnsQuery.fromJson(json.decode(raw) as Map<String, dynamic>);
      expect(query.domain, 'github.com');
      expect(query.type, 'A');
      expect(query.answers, ['140.82.121.4']);
      expect(query.rcode, 'NOERROR');
      expect(query.delay, 42);
      expect(query.time.toUtc(), DateTime.utc(2023, 11, 14, 22, 13, 20));
    });

    test('ExternalProvider decodes translated Concord ProviderInfo', () {
      const raw =
          '{"name":"sub-a","type":"Proxy","vehicle-type":"HTTP","count":12,"update-at":"2023-11-14T22:13:20Z","subscription-info":{"Upload":10,"Download":20,"Total":100,"Expire":1700000000}}';
      final provider = ExternalProvider.fromJson(
        json.decode(raw) as Map<String, dynamic>,
      );
      expect(provider.name, 'sub-a');
      expect(provider.type, 'Proxy');
      expect(provider.vehicleType, 'HTTP');
      expect(provider.count, 12);
      expect(provider.subscriptionInfo?.upload, 10);
      expect(provider.subscriptionInfo?.download, 20);
      expect(provider.subscriptionInfo?.total, 100);
      expect(provider.subscriptionInfo?.expire, 1700000000);
    });

    test('Delay decodes normalized delay.run item', () {
      const raw =
          '{"name":"qde-xhttp","url":"https://www.gstatic.com/generate_204","value":57}';
      final delay = Delay.fromJson(json.decode(raw) as Map<String, dynamic>);
      expect(delay.name, 'qde-xhttp');
      expect(delay.value, 57);
    });

    test('ProxiesData decodes translated Concord proxy.groups', () {
      const raw =
          '{"proxies":{"GLOBAL":{"name":"GLOBAL","type":"Selector","all":["DIRECT"],"now":"DIRECT","history":[]}},"all":["GLOBAL"]}';
      final data = ProxiesData.fromJson(
        json.decode(raw) as Map<String, dynamic>,
      );
      expect(data.all, ['GLOBAL']);
      expect(data.proxies.containsKey('GLOBAL'), isTrue);
    });
  });
}
