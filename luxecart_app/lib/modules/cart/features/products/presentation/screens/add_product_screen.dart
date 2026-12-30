import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../cubit/product_management_cubit.dart';
import '../../cubit/product_management_state.dart';
import '../../data/models/product_summary.dart';

/// `POST /api/products`. Every field the API asks for is here; categoryIds and
/// productPictureUrls are typed as comma-separated values to keep the form
/// short. Swap them for the team's category picker once it lands.
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key, required this.sellerId});

  final String sellerId;

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _nameAr = TextEditingController();
  final _description = TextEditingController();
  final _descriptionAr = TextEditingController();
  final _coverUrl = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController();
  final _weight = TextEditingController();
  final _color = TextEditingController();
  final _discount = TextEditingController();
  final _categoryIds = TextEditingController();
  final _pictureUrls = TextEditingController();

  @override
  void dispose() {
    for (final controller in [
      _name,
      _nameAr,
      _description,
      _descriptionAr,
      _coverUrl,
      _price,
      _stock,
      _weight,
      _color,
      _discount,
      _categoryIds,
      _pictureUrls,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductManagementCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('Add product')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            _Field(controller: _name, label: 'Name', isRequired: true),
            _Field(controller: _nameAr, label: 'Name (Arabic)'),
            _Field(controller: _description, label: 'Description', maxLines: 3),
            _Field(
              controller: _descriptionAr,
              label: 'Description (Arabic)',
              maxLines: 3,
            ),
            _Field(controller: _coverUrl, label: 'Cover picture URL'),
            _Field(
              controller: _price,
              label: 'Price',
              keyboardType: TextInputType.number,
              isRequired: true,
              validator: _numberValidator,
            ),
            _Field(
              controller: _stock,
              label: 'Stock',
              keyboardType: TextInputType.number,
              isRequired: true,
              validator: _intValidator,
            ),
            _Field(
              controller: _weight,
              label: 'Weight (grams)',
              keyboardType: TextInputType.number,
              validator: _numberValidator,
            ),
            _Field(controller: _color, label: 'Color'),
            _Field(
              controller: _discount,
              label: 'Discount %',
              keyboardType: TextInputType.number,
              validator: _intValidator,
            ),
            _Field(
              controller: _categoryIds,
              label: 'Category IDs (comma separated)',
            ),
            _Field(
              controller: _pictureUrls,
              label: 'Picture URLs (comma separated)',
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.lg),
            BlocBuilder<ProductManagementCubit, ProductManagementState>(
              buildWhen: (previous, current) =>
                  previous.isSubmitting != current.isSubmitting ||
                  previous.errorMessage != current.errorMessage,
              builder: (context, state) {
                return Column(
                  children: [
                    if (state.errorMessage != null) ...[
                      Text(
                        state.errorMessage!,
                        style: const TextStyle(color: AppColors.error),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    FilledButton(
                      onPressed:
                          state.isSubmitting ? null : () => _submit(cubit),
                      child: state.isSubmitting
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.warmCream,
                              ),
                            )
                          : const Text('Save product'),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(ProductManagementCubit cubit) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final request = CreateProductRequest(
      sellerId: widget.sellerId,
      name: _name.text.trim(),
      description: _description.text.trim(),
      nameArabic: _nameAr.text.trim(),
      descriptionArabic: _descriptionAr.text.trim(),
      coverPictureUrl: _coverUrl.text.trim(),
      price: double.tryParse(_price.text.trim()) ?? 0,
      stock: int.tryParse(_stock.text.trim()) ?? 0,
      weight: double.tryParse(_weight.text.trim()) ?? 0,
      color: _color.text.trim(),
      discountPercentage: int.tryParse(_discount.text.trim()) ?? 0,
      categoryIds: _split(_categoryIds.text),
      productPictureUrls: _split(_pictureUrls.text),
    );
    final created = await cubit.createProduct(request);
    if (created && mounted) Navigator.of(context).pop(true);
  }

  List<String> _split(String value) => value
      .split(',')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList(growable: false);

  String? _numberValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return double.tryParse(value.trim()) == null ? 'Numbers only' : null;
  }

  String? _intValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return int.tryParse(value.trim()) == null ? 'Whole numbers only' : null;
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.maxLines = 1,
    this.keyboardType,
    this.isRequired = false,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool isRequired;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: isRequired ? '$label *' : label),
        validator: (value) {
          if (isRequired && (value == null || value.trim().isEmpty)) {
            return 'Required';
          }
          return validator?.call(value);
        },
      ),
    );
  }
}
