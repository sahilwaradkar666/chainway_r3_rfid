import 'dart:async';
import 'package:flutter/material.dart';
import 'package:chainway_r3_rfid/chainway_r3_rfid.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chainway R3 RFID Demo',
      theme: ThemeData(useMaterial3: true),
      home: const RfidHomePage(),
    );
  }
}

class RfidHomePage extends StatefulWidget {
  const RfidHomePage({super.key});

  @override
  State<RfidHomePage> createState() => _RfidHomePageState();
}

class _RfidHomePageState extends State<RfidHomePage> {
  final ChainwayR3Rfid _rfid = ChainwayR3Rfid();

  bool _isScanning = false;
  String _readerVersion = 'Unknown';

  final Map<String, int> _tagCounts = {};
  final Map<String, String> _latestRssi = {};
  int _totalReads = 0;

  StreamSubscription<RfidTag>? _subscription;

  @override
  void initState() {
    super.initState();
    _initReader();
    _listenTags();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _rfid.stopInventory();
    super.dispose();
  }

  Future<void> _initReader() async {
    final version = await _rfid.getReaderVersion();
    setState(() => _readerVersion = version);
  }

  void _listenTags() {
    _subscription = _rfid.tagStream.listen((tag) {
      setState(() {
        _totalReads++;
        _tagCounts[tag.epc] = (_tagCounts[tag.epc] ?? 0) + 1;
        _latestRssi[tag.epc] = tag.rssi;
      });
    });
  }

  Future<void> _start() async {
    final ok = await _rfid.startInventory();
    if (ok) {
      setState(() => _isScanning = true);
    }
  }

  Future<void> _stop() async {
    await _rfid.stopInventory();
    setState(() => _isScanning = false);
  }

  void _clear() {
    setState(() {
      _tagCounts.clear();
      _latestRssi.clear();
      _totalReads = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chainway R3 RFID'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showPowerDialog,
          )
        ],
      ),
      body: Column(
        children: [
          _buildInfoCard(),
          _buildControls(),
          _buildStats(),
          Expanded(child: _buildTagList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isScanning ? _stop : _start,
        icon: Icon(_isScanning ? Icons.stop : Icons.play_arrow),
        label: Text(_isScanning ? 'Stop' : 'Start'),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      margin: const EdgeInsets.all(12),
      child: ListTile(
        leading: const Icon(Icons.usb),
        title: const Text('USB Reader Connected'),
        subtitle: Text('Firmware: $_readerVersion'),
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _isScanning ? null : _start,
              child: const Text('Start'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: _isScanning ? _stop : null,
              child: const Text('Stop'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: _tagCounts.isEmpty ? null : _clear,
              child: const Text('Clear'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stat('Unique', _tagCounts.length.toString()),
          _stat('Reads', _totalReads.toString()),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label),
      ],
    );
  }

  Widget _buildTagList() {
    if (_tagCounts.isEmpty) {
      return const Center(child: Text('No tags scanned'));
    }

    final epcs = _tagCounts.keys.toList();

    return ListView.builder(
      itemCount: epcs.length,
      itemBuilder: (_, i) {
        final epc = epcs[i];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              child: Text(_tagCounts[epc].toString()),
            ),
            title: Text(
              epc,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            subtitle: Text('RSSI: ${_latestRssi[epc]}'),
          ),
        );
      },
    );
  }

  Future<void> _showPowerDialog() async {
    int power = await _rfid.getPower();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Set Power'),
        content: StatefulBuilder(
          builder: (_, setStateDialog) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Power: $power'),
              Slider(
                min: 5,
                max: 30,
                divisions: 25,
                value: power.toDouble(),
                onChanged: (v) async {
                  await _rfid.setPower(v.toInt());
                  power = v.toInt();
                  setStateDialog(() {});
                },
              )
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          )
        ],
      ),
    );
  }
}
