import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import 'admin_resource.dart';

/// Create / Edit form। `row` দিলে edit (update API), না দিলে create
class AdminFormScreen extends ConsumerStatefulWidget {
  final AdminResource resource;
  final AdminRow? row;

  const AdminFormScreen({super.key, required this.resource, this.row});

  @override
  ConsumerState<AdminFormScreen> createState() => _AdminFormScreenState();
}

class _AdminFormScreenState extends ConsumerState<AdminFormScreen> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _c;

  bool get _editing => widget.row != null;

  List<AdminField> get _fields => widget.resource.fields
      .where((f) => !(_editing && f.createOnly))
      .toList();

  @override
  void initState() {
    super.initState();
    _c = {
      for (final f in widget.resource.fields)
        f.key: TextEditingController(text: widget.row?.values[f.key] ?? ''),
    };
    _fetchLatest();
  }

  /// Edit এ server থেকে সর্বশেষ তথ্য এনে ঘর ভরে (না পারলে তালিকার তথ্যই থাকে)
  Future<void> _fetchLatest() async {
    final row = widget.row, refresh = widget.resource.refresh;
    if (row == null || refresh == null) return;
    try {
      final fresh = await refresh(ref, row);
      if (!mounted) return;
      for (final e in fresh.values.entries) {
        _c[e.key]?.text = e.value;
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final body = buildBody(
      widget.resource.fields,
      {for (final e in _c.entries) e.key: e.value.text},
      creating: !_editing,
    );
    final r = widget.resource;
    if (_editing) {
      await r.update!(ref, widget.row!.id, body);
    } else {
      await r.create(ref, body);
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${_editing ? 'Edit' : 'New'} ${widget.resource.title}'),
        leading: const BackButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(children: [
            for (final f in _fields) ...[
              AppTextField(
                controller: _c[f.key]!,
                hint: f.label,
                keyboardType:
                    f.kind == FieldKind.number ? TextInputType.number : null,
                validator: f.required ? requiredField : null,
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 6),
            PrimaryButton(label: 'Save', onPressed: _save),
          ]),
        ),
      ),
    );
  }
}
