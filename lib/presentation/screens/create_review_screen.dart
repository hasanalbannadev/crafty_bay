import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/usecases/review_usecases.dart';
import '../providers/auth_provider.dart';
import '../providers/product_providers.dart';
import '../providers/repository_providers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

/// Review লেখার পর্দা। `existing` দিলে সেটা edit হয় (update-review API)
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
  late int _rating;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).valueOrNull;
    _first = TextEditingController(text: user?.firstName ?? '');
    _last = TextEditingController(text: user?.lastName ?? '');
    _comment = TextEditingController(text: widget.existing?.comment ?? '');
    final old = widget.existing?.rating.round() ?? 0;
    _rating = old > 0 ? old : 5;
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
    if (text.isEmpty) throw const ApiException('Review লিখুন');

    final repo = ref.read(reviewRepositoryProvider);
    final old = widget.existing;
    if (old == null) {
      await CreateReviewUseCase(repo)(widget.productId, text, _rating);
    } else {
      await UpdateReviewUseCase(repo)(old.id, text, _rating);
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          AppTextField(controller: _first, hint: 'First Name'),
          const SizedBox(height: 12),
          AppTextField(controller: _last, hint: 'Last Name'),
          const SizedBox(height: 12),
          AppTextField(controller: _comment, hint: 'Write Review', maxLines: 8),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                onPressed: () => setState(() => _rating = i),
                icon: Icon(
                  i <= _rating ? Icons.star : Icons.star_border,
                  color: AppColors.star,
                  size: 30,
                ),
              ),
          ]),
          const SizedBox(height: 12),
          PrimaryButton(label: 'Submit', onPressed: _submit),
        ]),
      ),
    );
  }
}
