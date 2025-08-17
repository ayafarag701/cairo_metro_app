import 'package:cairo_metro/pages/route_details_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/metro_service.dart';
import '../models/route_details.dart';

class MetroHomePage extends StatelessWidget {
  MetroHomePage({super.key});

  final MetroService _service = MetroService();

  final RxnString _from = RxnString();
  final RxnString _to = RxnString();
  final Rxn<RouteDetails> _details = Rxn<RouteDetails>();

  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  void _showAddressDialog(
    BuildContext context,
    RxnString target,
    TextEditingController controller,
  ) {
    final TextEditingController _addressController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Address'),
        content: TextField(
          controller: _addressController,
          decoration: const InputDecoration(hintText: 'Type address here'),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              try {
                final nearest = await _service.getNearestStationFromAddress(
                  _addressController.text,
                );
                target.value = nearest;
                controller.text = nearest;
                Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(e.toString())));
              }
            },
            child: const Text('Confirm'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stations = _service.stations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cairo Metro'),
        backgroundColor: Color(0xFFFBC02D),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Hello👋',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            // From Station Row
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => DropdownMenu<String>(
                      hintText: 'From Station',
                      enableSearch: true,
                      enableFilter: true,
                      controller: _fromController,
                      requestFocusOnTap: true,
                      dropdownMenuEntries: [
                        for (var s in stations)
                          DropdownMenuEntry(value: s, label: s),
                      ],
                      onSelected: (v) {
                        _from.value = v;
                        _fromController.text = v ?? '';
                      },
                      initialSelection: _from.value,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.location_on_outlined,
                    color: Colors.redAccent,
                  ),
                  onPressed: () async {
                    try {
                      final pos = await _service.getCurrentLocation();
                      final nearest = _service.getNearestStation(pos);
                      _from.value = nearest;
                      _fromController.text = nearest;
                    } catch (e) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(e.toString())));
                    }
                  },
                ),
                ElevatedButton(
                  onPressed: () =>
                      _showAddressDialog(context, _from, _fromController),
                  child: const Text('Address'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // To Station Row
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => DropdownMenu<String>(
                      hintText: 'To Station',
                      enableSearch: true,
                      enableFilter: true,
                      controller: _toController,
                      dropdownMenuEntries: [
                        for (var s in stations)
                          DropdownMenuEntry(value: s, label: s),
                      ],
                      onSelected: (v) {
                        _to.value = v;
                        _toController.text = v ?? '';
                      },
                      initialSelection: _to.value,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () =>
                      _showAddressDialog(context, _to, _toController),
                  child: const Text('Address'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Obx(
              () => ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFBC02D),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: (_from.value != null && _to.value != null)
                    ? () {
                        try {
                          final d = _service.getRoute(_from.value!, _to.value!);
                          _details.value = d;
                        } catch (e) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(e.toString())));
                        }
                      }
                    : null,
                child: const Text(
                  'Show Details',
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Obx(
              () => _details.value != null
                  ? Expanded(
                      child: SingleChildScrollView(
                        child: _ResultCard(details: _details.value!),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                _from.value = null;
                _to.value = null;
                _details.value = null;
                _fromController.clear();
                _toController.clear();
              },
              child: const Text(
                'Clear',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final RouteDetails details;

  const _ResultCard({required this.details});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow(Icons.route, 'Number of Stops', details.stops.toString()),
            _infoRow(Icons.timer, 'Expected Time', details.timeFormatted),
            _infoRow(Icons.attach_money, 'Cost', '${details.cost} EGP'),
            _infoRow(
              Icons.directions,
              'Direction',
              details.direction.isEmpty ? '—' : details.direction,
            ),

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RouteDetailsPage(details: details),
                      ),
                    );
                  },
                  child: const Text(
                    'Full Route',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(icon, color: Colors.amber.shade700),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(color: Colors.black54),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}
