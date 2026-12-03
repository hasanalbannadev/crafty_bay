import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/usecases/review_usecases.dart';
import '../providers/auth_provider.dart';
import '../providers/product_providers.dart';
import '../providers/repository_providers.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

/// Screen for writing a review. Pass `existing` to edit it (update-review API)
class CreateReviewScreen extends ConsumerStatefulWidget {
  final String productId;
  final ReviewEntity? existing;

  const CreateReviewScreen({super.key, required this.productId, this.existing});

  @override
  ConsumerState<CreateReviewScreen> createState() => _CreateReviewScreenState();
}

class _CreateReviewScreenState extends ConsumerState<CreateReviewScreen> {
  late final TextEditingController _first;
  late final TextEditingController _last;
  late final TextEditingController _comment;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).valueOrNull;
    _first = TextEditingController(text: user?.firstName ?? '');
    _last = TextEditingController(text: user?.lastName ?? '');
    _comment = TextEditingController(text: widget.existing?.comment ?? '');
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _comment.text.trim();
    if (text.isEmpty) throw const ApiException('Write a review first');

    final repo = ref.read(reviewRepositoryProvider);
    final old = widget.existing;
    if (old == null) {
      await CreateReviewUseCase(repo)(widget.productId, text);
    } else {
      await UpdateReviewUseCase(repo)(old.id, text);
    }
    ref.invalidate(reviewsProvider(widget.productId));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Create Review' : 'Edit Review'),
        leading: const BackButton(),
      ),
      bottomNavigationBar: const AppBottomNav(current: 2, detail: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          AppTextField(controller: _first, hint: 'First Name'),
          const SizedBox(height: 12),
          AppTextField(controller: _last, hint: 'Last Name'),
          const SizedBox(height: 12),
          AppTextField(controller: _comment, hint: 'Write Review', maxLines: 8),
          const SizedBox(height: 12),
          const SizedBox(height: 12),
          PrimaryButton(label: 'Submit', onPressed: _submit),
        ]),
      ),
    );
  }
}
