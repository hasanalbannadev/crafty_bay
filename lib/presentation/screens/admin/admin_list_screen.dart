import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/ui_utils.dart';
import '../../widgets/async_view.dart';
import 'admin_form_screen.dart';
import 'admin_resource.dart';

/// একটা বিভাগের তালিকা: + দিয়ে নতুন, edit icon, delete icon
class AdminListScreen extends ConsumerStatefulWidget {
  final AdminResource resource;

  const AdminListScreen({super.key, required this.resource});

  @override
  ConsumerState<AdminListScreen> createState() => _AdminListScreenState();
}

class _AdminListScreenState extends ConsumerState<AdminListScreen> {
  late Future<List<AdminRow>> _rows;

  @override
  void initState() {
    super.initState();
    _rows = widget.resource.load(ref);
  }

  void _reload() => setState(() => _rows = widget.resource.load(ref));

  Future<void> _open([AdminRow? row]) async {
    final saved = await pushPage<bool>(
      context,
      AdminFormScreen(resource: widget.resource, row: row),
    );
    if (saved == true) _reload();
  }

  Future<void> _delete(AdminRow row) async {
    try {
      await widget.resource.delete(ref, row.id);
      _reload();
    } catch (e) {
      if (mounted) showMessage(context, e, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = widget.resource.update != null;

    return Scaffold(
      appBar: AppBar(title: Text(widget.resource.title), leading: const BackButton()),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _open,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: FutureBuilder<List<AdminRow>>(
        future: _rows,
        builder: (_, snap) => AsyncView<List<AdminRow>>(
          value: snap.hasError
              ? AsyncError(snap.error!, StackTrace.empty)
              : snap.hasData
                  ? AsyncData(snap.data!)
                  : const AsyncLoading(),
          onRetry: _reload,
          builder: (rows) => rows.isEmpty
              ? const Center(child: Text('কিছু নেই'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: rows.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) => ListTile(
                    title: Text(rows[i].title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(rows[i].subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (canEdit)
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _open(rows[i]),
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 20, color: AppColors.danger),
                        onPressed: () => _delete(rows[i]),
                      ),
                    ]),
                  ),
                ),
        ),
      ),
    );
  }
}
