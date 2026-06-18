import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../data/models/fashion_item_model.dart';

class FashionFormView extends ConsumerStatefulWidget {
  final String? itemId;

  const FashionFormView({super.key, this.itemId});

  @override
  ConsumerState<FashionFormView> createState() => _FashionFormViewState();
}

class _FashionFormViewState extends ConsumerState<FashionFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _colorController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();

  String? _selectedCategory;
  String? _selectedSize;
  bool _isLoading = false;
  bool _isInitialized = false;
  FashionItem? _existingItem;

  bool get isEditMode => widget.itemId != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _loadExistingItem();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _colorController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingItem() async {
    setState(() => _isLoading = true);
    try {
      final item = await ref
          .read(fashionRepositoryProvider)
          .getFashionItem(widget.itemId!);
      if (item != null && mounted) {
        _existingItem = item;
        _nameController.text = item.name;
        _brandController.text = item.brand;
        _colorController.text = item.color;
        _priceController.text = item.price.toStringAsFixed(0);
        _descriptionController.text = item.description;
        _imageUrlController.text = item.imageUrl;
        _selectedCategory = item.category;
        _selectedSize = item.size;
        setState(() {
          _isLoading = false;
          _isInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load item data.')),
        );
      }
    }
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category.')),
      );
      return;
    }
    if (_selectedSize == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a size.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authState = ref.read(authStateProvider);
      final uid = authState.when(
        data: (user) => user?.uid ?? '',
        loading: () => '',
        error: (e, s) => '',
      );

      final price =
          double.tryParse(_priceController.text.replaceAll(',', '')) ?? 0;

      if (isEditMode) {
        await ref.read(fashionRepositoryProvider).updateFashionItem(
              itemId: widget.itemId!,
              ownerId: uid,
              name: _nameController.text.trim(),
              category: _selectedCategory!,
              brand: _brandController.text.trim(),
              color: _colorController.text.trim(),
              size: _selectedSize!,
              price: price,
              description: _descriptionController.text.trim(),
              imageUrl: _imageUrlController.text.trim(),
              oldImageUrl: _existingItem?.imageUrl,
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          context.pop();
        }
      } else {
        await ref.read(fashionRepositoryProvider).addFashionItem(
              ownerId: uid,
              name: _nameController.text.trim(),
              category: _selectedCategory!,
              brand: _brandController.text.trim(),
              color: _colorController.text.trim(),
              size: _selectedSize!,
              price: price,
              description: _descriptionController.text.trim(),
              imageUrl: _imageUrlController.text.trim(),
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item added successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          context.pop();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isEditMode && !_isInitialized && _isLoading) {
      return const Scaffold(body: LoadingWidget());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Fashion Item' : 'Add Fashion Item'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImagePreview(),
              const SizedBox(height: 20),
              _buildImageUrlField(),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Item Name',
                hint: 'e.g. Classic White T-Shirt',
                controller: _nameController,
                validator: (v) =>
                    Validators.validateRequired(v, 'Item name'),
                prefixIcon: const Icon(Icons.checkroom_outlined,
                    color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              _buildCategoryDropdown(),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Brand',
                hint: 'e.g. Uniqlo, Zara, H&M',
                controller: _brandController,
                validator: (v) => Validators.validateRequired(v, 'Brand'),
                prefixIcon: const Icon(Icons.label_outlined,
                    color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Color',
                hint: 'e.g. White, Black, Navy Blue',
                controller: _colorController,
                validator: (v) => Validators.validateRequired(v, 'Color'),
                prefixIcon: const Icon(Icons.palette_outlined,
                    color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              _buildSizeDropdown(),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Price (Rp)',
                hint: 'e.g. 250000',
                controller: _priceController,
                keyboardType: TextInputType.number,
                validator: Validators.validatePrice,
                prefixIcon: const Icon(Icons.attach_money,
                    color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Description',
                hint: 'Describe your item...',
                controller: _descriptionController,
                maxLines: 4,
                validator: (v) =>
                    Validators.validateRequired(v, 'Description'),
                prefixIcon: const Icon(Icons.description_outlined,
                    color: AppColors.primary),
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                text: isEditMode ? 'Update Item' : 'Save Item',
                isLoading: _isLoading,
                onPressed: _saveItem,
                icon: isEditMode ? Icons.update : Icons.save,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    final imageUrl = _imageUrlController.text.trim();
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildPreviewPlaceholder(),
              )
            : _buildPreviewPlaceholder(),
      ),
    );
  }

  Widget _buildPreviewPlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image_outlined, size: 48, color: AppColors.primary),
        SizedBox(height: 8),
        Text('Image preview will appear here'),
      ],
    );
  }

  Widget _buildImageUrlField() {
    return CustomTextField(
      label: 'Image URL (optional)',
      hint: 'https://example.com/image.jpg',
      controller: _imageUrlController,
      keyboardType: TextInputType.url,
      prefixIcon:
          const Icon(Icons.link, color: AppColors.primary),
      onChanged: (value) => setState(() {}),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedCategory,
      decoration: InputDecoration(
        labelText: 'Category',
        prefixIcon: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Icon(Icons.category_outlined, color: AppColors.primary),
        ),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 48, minHeight: 48),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 2),
        ),
        filled: true,
        fillColor: AppColors.surface,
      ),
      hint: const Text('Select category'),
      items: AppConstants.fashionCategoriesWithoutAll
          .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
          .toList(),
      onChanged: (value) => setState(() => _selectedCategory = value),
      validator: (v) => Validators.validateDropdown(v, 'category'),
    );
  }

  Widget _buildSizeDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedSize,
      decoration: InputDecoration(
        labelText: 'Size',
        prefixIcon: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Icon(Icons.straighten_outlined, color: AppColors.primary),
        ),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 48, minHeight: 48),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 2),
        ),
        filled: true,
        fillColor: AppColors.surface,
      ),
      hint: const Text('Select size'),
      items: AppConstants.fashionSizes
          .map((size) => DropdownMenuItem(value: size, child: Text(size)))
          .toList(),
      onChanged: (value) => setState(() => _selectedSize = value),
      validator: (v) => Validators.validateDropdown(v, 'size'),
    );
  }
}