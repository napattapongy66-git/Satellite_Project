import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/satellite_provider.dart';
import '../models/satellite_model.dart';

class SatelliteAddUpdateScreen extends StatefulWidget {
  static const routeName = '/satellite-add-update';
  const SatelliteAddUpdateScreen({super.key});

  @override
  State<SatelliteAddUpdateScreen> createState() => _SatelliteAddUpdateScreenState();
}

class _SatelliteAddUpdateScreenState extends State<SatelliteAddUpdateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _norad = TextEditingController();
  final _operator = TextEditingController();
  final _desc = TextEditingController();
  final _image = TextEditingController();
  DateTime? _launch;
  String _status = 'Active';
  String _orbit = 'LEO';
  String? _id;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = ModalRoute.of(context)?.settings.arguments;
    if (id is String && _id == null) {
      final p = context.read<SatelliteProvider>();
      final s = p.items.firstWhere((e) => e.id == id);
      _id = s.id;
      _name.text = s.name;
      _norad.text = s.noradId;
      _operator.text = s.operatorName;
      _desc.text = s.description;
      _image.text = s.imageUrl;
      _launch = s.launchDate;
      _status = s.status;
      _orbit = s.orbitType;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _norad.dispose();
    _operator.dispose();
    _desc.dispose();
    _image.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(context: context, firstDate: DateTime(now.year - 30), lastDate: DateTime(now.year + 1), initialDate: _launch ?? now);
    if (d != null) setState(() => _launch = d);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final p = context.read<SatelliteProvider>();
    final sat = Satellite(
      id: _id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      noradId: _norad.text.trim(),
      operatorName: _operator.text.trim(),
      orbitType: _orbit,
      status: _status,
      launchDate: _launch ?? DateTime.now(),
      description: _desc.text.trim(),
      imageUrl: _image.text.trim(),
    );
    if (_id == null) {
      await p.add(sat);
    } else {
      await p.update(sat);
    }
    if (mounted) Navigator.pop(context);
  }

  Widget _glass(Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(colors: [Color(0x112244FF), Color(0x118E6CFF)]),
        border: Border.all(color: const Color(0x336C8CFF)),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final pad = w < 600 ? 16.0 : 20.0;
        final twoCol = w >= 600;

        return Scaffold(
          appBar: AppBar(title: Text(_id == null ? 'Add Satellite' : 'Edit Satellite')),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(pad),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  if (_image.text.trim().isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      height: 180,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0x336C8CFF))),
                      clipBehavior: Clip.antiAlias,
                      child: Image.network(_image.text.trim(), fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image))),
                    ),
                  _glass(TextFormField(controller: _image, decoration: const InputDecoration(labelText: 'Image URL', border: InputBorder.none, contentPadding: EdgeInsets.all(16)), onChanged: (_) => setState(() {}))),
                  _glass(TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Name', border: InputBorder.none, contentPadding: EdgeInsets.all(16)), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null)),
                  _glass(TextFormField(controller: _norad, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'NORAD ID', border: InputBorder.none, contentPadding: EdgeInsets.all(16)), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null)),
                  _glass(TextFormField(controller: _operator, decoration: const InputDecoration(labelText: 'Operator', border: InputBorder.none, contentPadding: EdgeInsets.all(16)), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null)),
                  twoCol
                      ? Row(
                          children: [
                            Expanded(
                              child: _glass(
                                DropdownButtonFormField<String>(
                                  value: _orbit,
                                  items: const ['LEO', 'MEO', 'GEO', 'HEO'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                  onChanged: (v) => setState(() => _orbit = v!),
                                  decoration: const InputDecoration(labelText: 'Orbit', border: InputBorder.none, contentPadding: EdgeInsets.all(16)),
                                ),
                              ),
                            ),
                            Expanded(
                              child: _glass(
                                DropdownButtonFormField<String>(
                                  value: _status,
                                  items: const ['Active', 'Standby', 'Deorbited'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                  onChanged: (v) => setState(() => _status = v!),
                                  decoration: const InputDecoration(labelText: 'Status', border: InputBorder.none, contentPadding: EdgeInsets.all(16)),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _glass(
                              DropdownButtonFormField<String>(
                                value: _orbit,
                                items: const ['LEO', 'MEO', 'GEO', 'HEO'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                onChanged: (v) => setState(() => _orbit = v!),
                                decoration: const InputDecoration(labelText: 'Orbit', border: InputBorder.none, contentPadding: EdgeInsets.all(16)),
                              ),
                            ),
                            _glass(
                              DropdownButtonFormField<String>(
                                value: _status,
                                items: const ['Active', 'Standby', 'Deorbited'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                onChanged: (v) => setState(() => _status = v!),
                                decoration: const InputDecoration(labelText: 'Status', border: InputBorder.none, contentPadding: EdgeInsets.all(16)),
                              ),
                            ),
                          ],
                        ),
                  _glass(ListTile(title: Text(_launch == null ? 'Launch Date' : _launch!.toLocal().toString().split(' ').first), trailing: const Icon(Icons.date_range), onTap: _pickDate)),
                  _glass(TextFormField(controller: _desc, maxLines: 4, decoration: const InputDecoration(labelText: 'Description', border: InputBorder.none, contentPadding: EdgeInsets.all(16)))),
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _submit, icon: const Icon(Icons.save_outlined), label: const Text('Save'))),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
