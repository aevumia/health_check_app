
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../core/models/app_user.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'medical_document_model.dart';
import 'medical_document_service.dart';

class MyDocumentsScreen extends StatefulWidget {
  const MyDocumentsScreen({super.key});

  @override
  State<MyDocumentsScreen> createState() => _MyDocumentsScreenState();
}

class _MyDocumentsScreenState extends State<MyDocumentsScreen> {
  final List<MedicalDocument> _documents = [];

  String _selectedCategory = 'Все';
  bool _isLoading = true;
  String? _errorMessage;

  final List<String> _categories = const [
    'Все',
    'Анализы',
    'Заключения врачей',
    'Обследования',
    'Справки',
    'Прочее',
  ];

  String get _profileId => AppUserData.instance.user.profileId;

  List<MedicalDocument> get _filteredDocuments {
    if (_selectedCategory == 'Все') return _documents;

    return _documents
        .where((document) => document.category == _selectedCategory)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    if (_profileId.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Не удалось определить профиль пользователя.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final documents =
          await MedicalDocumentService.instance.getDocuments(_profileId);

      if (!mounted) return;

      setState(() {
        _documents
          ..clear()
          ..addAll(documents);
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Не удалось загрузить документы.';
      });

      _showMessage('Ошибка загрузки: $error');
    }
  }

  Future<void> _addDocument() async {
    if (_profileId.isEmpty) {
      _showMessage('Не удалось определить профиль пользователя.');
      return;
    }

    final result = await showModalBottomSheet<MedicalDocument>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddDocumentSheet(profileId: _profileId),
    );

    if (result != null && mounted) {
      setState(() {
        _documents.insert(0, result);
      });

      _showMessage('Документ успешно загружен');
    }
  }

  Future<bool> _deleteDocument(MedicalDocument document) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить документ?'),
        content: Text(
          'Документ «${document.title}» будет удалён из приложения.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return false;

    try {
      await MedicalDocumentService.instance.deleteDocument(
        profileId: _profileId,
        documentId: document.id,
      );

      if (!mounted) return false;

      setState(() {
        _documents.removeWhere((item) => item.id == document.id);
      });

      _showMessage('Документ удалён');
      return true;
    } catch (error) {
      if (!mounted) return false;

      _showMessage('Не удалось удалить документ: $error');
      return false;
    }
  }

  Future<void> _openDocument(MedicalDocument document) async {
    if (_profileId.isEmpty) {
      _showMessage('Не удалось определить профиль пользователя.');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    messenger.showSnackBar(
      const SnackBar(
        content: Text('Загружаем документ...'),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      final baseUrl = MedicalDocumentService.instance
          .baseUrlForDownload;

      final url = Uri.parse(
        '${baseUrl.replaceFirst(RegExp(r'/+$'), '')}'
        '/api/v1/profiles/$_profileId/documents/${document.id}/download',
      ).toString();

      final response = await MedicalDocumentService.instance.dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );

      final bytes = response.data;

      if (bytes == null || bytes.isEmpty) {
        throw Exception('Сервер вернул пустой файл');
      }

      final directory = await getTemporaryDirectory();

      final extension = document.isPdf
          ? '.pdf'
          : document.mimeType == 'image/png'
              ? '.png'
              : document.mimeType == 'image/webp'
                  ? '.webp'
                  : '.jpg';

      final file = File(
        path.join(
          directory.path,
          'medical_document_${document.id}$extension',
        ),
      );

      await file.writeAsBytes(bytes, flush: true);

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => _DocumentPreviewScreen(
            document: document,
            filePath: file.path,
            onDelete: () => _deleteDocument(document),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage('Не удалось открыть документ: $error');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final documents = _filteredDocuments;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои документы'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadDocuments,
            tooltip: 'Обновить',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addDocument,
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadDocuments,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            AppCard(
              backgroundColor: colors.primaryContainer,
              child: Row(
                children: [
                  Icon(
                    Icons.folder_copy_outlined,
                    size: 38,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Медицинские документы',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Храните результаты анализов, справки и фотографии '
                          'документов в одном месте.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Все документы',
              subtitle: '${_documents.length} '
                  '${_documents.length == 1 ? 'документ' : 'документов'}',
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = _categories[index];

                  return ChoiceChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_errorMessage != null)
              _buildErrorState()
            else if (documents.isEmpty)
              _buildEmptyState(context)
            else
              ...documents.map(
                (document) => _buildDocumentTile(context, document),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 42),
          const SizedBox(height: 12),
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _loadDocuments,
            icon: const Icon(Icons.refresh),
            label: const Text('Повторить'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              Icons.folder_open_outlined,
              size: 38,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _selectedCategory == 'Все'
                ? 'Документов пока нет'
                : 'В этой категории пока пусто',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedCategory == 'Все'
                ? 'Добавьте фотографию справки или результата анализа.'
                : 'Добавьте документ или выберите другую категорию.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
          ),
          if (_selectedCategory == 'Все') ...[
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: _addDocument,
              icon: const Icon(Icons.add),
              label: const Text('Добавить документ'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDocumentTile(
    BuildContext context,
    MedicalDocument document,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: () => _openDocument(document),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 68,
                height: 78,
                color: colors.primaryContainer,
                child: Icon(
                  document.isPdf
                      ? Icons.picture_as_pdf_outlined
                      : Icons.image_outlined,
                  size: 32,
                  color: colors.primary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 7),
                  StatusBadge(
                    label: document.category,
                    icon: Icons.folder_outlined,
                  ),
                  const SizedBox(height: 7),
                  Text(
                    _formatDate(document.date),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                  if (document.fileSize != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      document.formattedFileSize,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: () => _deleteDocument(document),
              tooltip: 'Удалить',
              icon: Icon(
                Icons.delete_outline,
                color: colors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd.MM.yyyy').format(date);
  }
}

class _AddDocumentSheet extends StatefulWidget {
  final String profileId;

  const _AddDocumentSheet({
    required this.profileId,
  });

  @override
  State<_AddDocumentSheet> createState() => _AddDocumentSheetState();
}

class _AddDocumentSheetState extends State<_AddDocumentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  XFile? _image;
  String _category = 'Анализы';
  DateTime _date = DateTime.now();
  bool _isSaving = false;

  final List<String> _categories = const [
    'Анализы',
    'Заключения врачей',
    'Обследования',
    'Справки',
    'Прочее',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2400,
      );

      if (image != null && mounted) {
        setState(() {
          _image = image;
        });
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось выбрать изображение: $error'),
        ),
      );
    }
  }

  Future<void> _showImageSourcePicker() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Выбрать из галереи'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Сделать фотографию'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Дата документа',
    );

    if (selected != null && mounted) {
      setState(() {
        _date = selected;
      });
    }
  }

  Future<void> _saveDocument() async {
    if (!_formKey.currentState!.validate()) return;

    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Добавьте фотографию документа'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final document =
          await MedicalDocumentService.instance.uploadDocument(
        profileId: widget.profileId,
        title: _titleController.text.trim(),
        category: _category,
        filePath: _image!.path,
        documentDate: _date,
        notes: _notesController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pop(context, document);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось загрузить документ: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.outlineVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const SectionHeader(
                  title: 'Новый документ',
                  subtitle: 'Добавьте медицинский документ в свою коллекцию',
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: _isSaving ? null : _showImageSourcePicker,
                  child: Container(
                    width: double.infinity,
                    height: 190,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: colors.outlineVariant,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _image == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo_outlined,
                                size: 38,
                                color: colors.primary,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Добавить фотографию',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Галерея или камера',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                File(_image!.path),
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                right: 10,
                                top: 10,
                                child: IconButton.filled(
                                  onPressed: _showImageSourcePicker,
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Название документа',
                    hintText: 'Например: Общий анализ крови',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Введите название документа';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(
                    labelText: 'Категория',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: _isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() {
                              _category = value;
                            });
                          }
                        },
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: _isSaving ? null : _selectDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Дата документа',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(
                      DateFormat('dd.MM.yyyy').format(_date),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Комментарий',
                    hintText: 'Дополнительная информация',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _saveDocument,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.cloud_upload_outlined),
                    label: Text(
                      _isSaving ? 'Загрузка...' : 'Загрузить документ',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DocumentPreviewScreen extends StatelessWidget {
  final MedicalDocument document;
  final String filePath;
  final Future<bool> Function() onDelete;

  const _DocumentPreviewScreen({
    required this.document,
    required this.filePath,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final file = File(filePath);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Просмотр документа'),
        actions: [
          IconButton(
            onPressed: () async {
              final deleted = await onDelete();

              if (deleted && context.mounted) {
                Navigator.pop(context);
              }
            },
            icon: Icon(
              Icons.delete_outline,
              color: colors.error,
            ),
            tooltip: 'Удалить документ',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            padding: const EdgeInsets.all(10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: file.existsSync()
                  ? InteractiveViewer(
                      minScale: 0.8,
                      maxScale: 4,
                      child: Image.file(
                        file,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox(
                          height: 240,
                          child: Center(
                            child: Text('Не удалось открыть изображение'),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox(
                      height: 240,
                      child: Center(
                        child: Text('Файл не найден'),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(title: document.title),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailRow(context, 'Категория', document.category),
                const Divider(height: 22),
                _detailRow(
                  context,
                  'Дата документа',
                  DateFormat('dd.MM.yyyy').format(document.date),
                ),
                const Divider(height: 22),
                _detailRow(
                  context,
                  'Размер файла',
                  document.formattedFileSize,
                ),
                const Divider(height: 22),
                _detailRow(
                  context,
                  'Комментарий',
                  document.notes.trim().isEmpty
                      ? 'Нет комментария'
                      : document.notes,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Изображение можно увеличить жестом масштабирования.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    BuildContext context,
    String title,
    String value,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
