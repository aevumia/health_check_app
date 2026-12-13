
import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'family_member_model.dart';
import 'family_service.dart';
import 'family_medical_passport_screen.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  final FamilyService _familyService = FamilyService.instance;

  List<FamilyMember> members = [];

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _familyService.getProfiles();

      if (!mounted) return;

      setState(() {
        members = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Не удалось загрузить семейные профили';
      });
    }
  }

  Future<void> _addMember() async {
    final result = await showModalBottomSheet<_FamilyMemberDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _MemberFormSheet(),
    );

    if (!mounted || result == null) return;

    setState(() => _isSaving = true);

    try {
      final created = await _familyService.createProfile(
        fullName: result.fullName,
        birthDate: result.birthDate,
        gender: result.gender,
        relationType: result.relationType,
      );

      if (!mounted) return;

      setState(() {
        members = [...members, created];
        _isSaving = false;
      });

      _showMessage('Профиль «${created.fullName}» добавлен');
    } catch (e) {
      if (!mounted) return;

      setState(() => _isSaving = false);
      _showMessage('Не удалось создать профиль');
    }
  }

  Future<void> _editMember(FamilyMember member) async {
    if (member.isSelf) {
      _showMessage('Личные данные редактируются в разделе профиля');
      return;
    }

    final result = await showModalBottomSheet<_FamilyMemberDraft>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MemberFormSheet(member: member),
    );

    if (!mounted || result == null) return;

    setState(() => _isSaving = true);

    try {
      final updated = await _familyService.updateProfile(
        profileId: member.id,
        fullName: result.fullName,
        birthDate: result.birthDate,
        gender: result.gender,
      );

      if (!mounted) return;

      setState(() {
        members = members
            .map((item) => item.id == updated.id ? updated : item)
            .toList();
        _isSaving = false;
      });

      _showMessage('Профиль обновлён');
    } catch (e) {
      if (!mounted) return;

      setState(() => _isSaving = false);
      _showMessage('Не удалось обновить профиль');
    }
  }

  void _openMemberMedicalPassport(FamilyMember member) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FamilyMedicalPassportScreen(
          profileId: member.id,
          memberName: member.fullName,
        ),
      ),
    );
  }

  Future<void> _showMemberActions(FamilyMember member) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) {
        final colors = Theme.of(sheetContext).colorScheme;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  member.fullName,
                  style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  member.isSelf
                      ? 'Ваш личный профиль'
                      : 'Профиль участника семьи',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                if (!member.isSelf)
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text('Редактировать'),
                    onTap: () => Navigator.pop(sheetContext, 'edit'),
                  ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Информация о профиле'),
                  onTap: () => Navigator.pop(sheetContext, 'details'),
                ),
                ListTile(
                  leading: Icon(
                    Icons.medical_information_outlined,
                    color: colors.primary,
                  ),
                  title: const Text('Медицинский паспорт'),
                  subtitle: const Text('Медицинские сведения участника'),
                  onTap: () => Navigator.pop(sheetContext, 'medical'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    if (action == 'edit') {
      await _editMember(member);
    } else if (action == 'details') {
      _showMemberDetails(member);
    } else if (action == 'medical') {
      _openMemberMedicalPassport(member);
    }
  }

  void _showMemberDetails(FamilyMember member) {
    final colors = Theme.of(context).colorScheme;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: colors.surface,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.fullName,
                  style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 18),
                _detailRow('Родство', _relationLabel(member)),
                _detailRow('Возраст', member.ageLabel),
                _detailRow(
                  'Дата рождения',
                  member.birthDate == null
                      ? 'Не указана'
                      : _formatDate(member.birthDate!),
                ),
                _detailRow(
                  'Пол',
                  _genderLabel(member.gender),
                ),
                _detailRow(
                  'Телефон',
                  member.phone ?? 'Не указан',
                ),
                const SizedBox(height: 8),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.medical_information_outlined,
                    color: Theme.of(sheetContext).colorScheme.primary,
                  ),
                  title: const Text(
                    'Медицинский паспорт',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Группа крови, аллергии, лекарства и другое',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openMemberMedicalPassport(member);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _relationLabel(FamilyMember member) {
    if (member.isSelf) return 'Вы';

    return member.relationType?.isNotEmpty == true
        ? member.relationType!
        : 'Родственник';
  }

  String _genderLabel(String? gender) {
    switch (gender?.toLowerCase()) {
      case 'male':
      case 'мужской':
        return 'Мужской';
      case 'female':
      case 'женский':
        return 'Женский';
      default:
        return 'Не указан';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  Color _memberColor(FamilyMember member) {
    if (member.isSelf) return const Color(0xFF247C69);

    final relation = member.relationType?.toLowerCase() ?? '';

    if (relation.contains('мама') || relation.contains('жена')) {
      return const Color(0xFF9B83C7);
    }

    if (relation.contains('папа') || relation.contains('муж')) {
      return const Color(0xFF6594C7);
    }

    return const Color(0xFF247C69);
  }

  IconData _memberIcon(FamilyMember member) {
    return member.isSelf ? Icons.person : Icons.person_outline;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          const SectionHeader(
            title: 'Семья',
            subtitle: 'Заботьтесь о здоровье близких в одном месте',
          ),
          const SizedBox(height: 24),
          _buildFamilySummary(context),
          const SizedBox(height: 28),
          SectionHeader(
            title: 'Семейные профили',
            subtitle: 'Участники вашей семьи',
            trailing: StatusBadge(
              label: '${members.length}',
              color: colors.primary,
              icon: Icons.people_outline,
            ),
          ),
          const SizedBox(height: 14),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorMessage != null)
            _buildErrorState(context)
          else if (members.isEmpty)
            _buildEmptyState(context)
          else
            ...members.map(
              (member) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _memberCard(context, member),
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: _isLoading || _isSaving ? null : _addMember,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.person_add_alt_1_outlined),
              label: Text(_isSaving ? 'Сохранение...' : 'Добавить члена семьи'),
            ),
          ),
          const SizedBox(height: 24),
          _buildPrivacyNotice(context),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(
            Icons.cloud_off_outlined,
            size: 40,
            color: colors.error,
          ),
          const SizedBox(height: 12),
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _loadMembers,
            icon: const Icon(Icons.refresh),
            label: const Text('Повторить'),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilySummary(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 22,
      backgroundColor: colors.primary,
      borderColor: colors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.family_restroom_outlined,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(height: 14),
          const Text(
            'Семейное здоровье',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'У вас ${members.length} ${_memberWord(members.length)}. '
            'Добавляйте близких, чтобы вести их медицинские профили.',
            style: const TextStyle(
              color: Colors.white,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _stat('${members.length}', 'Участника'),
              const SizedBox(width: 30),
              _stat('0', 'Напоминаний'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _memberCard(BuildContext context, FamilyMember member) {
    final colors = Theme.of(context).colorScheme;
    final color = _memberColor(member);

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      onTap: () => _showMemberDetails(member),
      child: Row(
        children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: color.withValues(alpha: 0.13),
            child: Icon(
              _memberIcon(member),
              color: color,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.fullName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _relationLabel(member),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Text(
                      ' • ',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    Flexible(
                      child: Text(
                        member.ageLabel,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Действия с профилем',
            onPressed: () => _showMemberActions(member),
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          Icon(
            Icons.family_restroom_outlined,
            size: 42,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          const Text(
            'Пока нет семейных профилей',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Добавьте близкого человека, чтобы вести '
            'его медицинскую информацию отдельно.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyNotice(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(18),
      backgroundColor: colors.secondaryContainer.withValues(alpha: 0.55),
      borderColor: colors.secondaryContainer.withValues(alpha: 0.2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Создавая семейные профили, вы сможете отдельно '
              'хранить медицинскую информацию каждого близкого. '
              'Учитывайте согласие совершеннолетних участников '
              'на обработку их персональных данных.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                height: 1.5,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _memberWord(int count) {
    if (count % 10 == 1 && count % 100 != 11) return 'профиль';

    if ([2, 3, 4].contains(count % 10) &&
        ![12, 13, 14].contains(count % 100)) {
      return 'профиля';
    }

    return 'профилей';
  }
}

class _FamilyMemberDraft {
  final String fullName;
  final DateTime? birthDate;
  final String? gender;
  final String? relationType;

  const _FamilyMemberDraft({
    required this.fullName,
    this.birthDate,
    this.gender,
    this.relationType,
  });
}

class _MemberFormSheet extends StatefulWidget {
  final FamilyMember? member;

  const _MemberFormSheet({this.member});

  @override
  State<_MemberFormSheet> createState() => _MemberFormSheetState();
}

class _MemberFormSheetState extends State<_MemberFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  DateTime? _birthDate;
  String? _gender;
  String _relation = 'Ребёнок';

  final List<String> _relations = [
    'Ребёнок',
    'Мама',
    'Папа',
    'Супруг/супруга',
    'Другой родственник',
  ];

  bool get _isEditing => widget.member != null;

  @override
  void initState() {
    super.initState();

    final member = widget.member;

    _nameController = TextEditingController(
      text: member?.fullName ?? '',
    );

    _birthDate = member?.birthDate;
    _gender = member?.gender;

    if (member?.relationType != null &&
        _relations.contains(member!.relationType)) {
      _relation = member.relationType!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectBirthDate() async {
    final now = DateTime.now();

    final result = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 10, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Дата рождения',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
    );

    if (result != null && mounted) {
      setState(() => _birthDate = result);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.pop(
      context,
      _FamilyMemberDraft(
        fullName: _nameController.text.trim(),
        birthDate: _birthDate,
        gender: _gender,
        relationType: _isEditing
            ? widget.member?.relationType
            : _relation,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SectionHeader(
                  title: _isEditing
                      ? 'Редактирование профиля'
                      : 'Новый семейный профиль',
                  subtitle: _isEditing
                      ? 'Измените личные данные участника'
                      : 'Добавьте информацию о близком человеке',
                ),
                const SizedBox(height: 20),
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Имя и фамилия *',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Введите имя участника';
                          }

                          if (value.trim().length < 2) {
                            return 'Имя слишком короткое';
                          }

                          return null;
                        },
                      ),
                      if (!_isEditing) ...[
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: _relation,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Кем приходится',
                            prefixIcon: Icon(
                              Icons.family_restroom_outlined,
                            ),
                          ),
                          items: _relations.map((item) {
                            return DropdownMenuItem(
                              value: item,
                              child: Text(
                                item,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _relation = value);
                            }
                          },
                        ),
                      ],
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: _selectBirthDate,
                        borderRadius: BorderRadius.circular(12),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Дата рождения',
                            prefixIcon: Icon(Icons.cake_outlined),
                            suffixIcon: Icon(Icons.calendar_month_outlined),
                          ),
                          child: Text(
                            _birthDate == null
                                ? 'Не указана'
                                : _formatDate(_birthDate!),
                            style: TextStyle(
                              color: _birthDate == null
                                  ? colors.onSurfaceVariant
                                  : colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _gender,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Пол',
                          prefixIcon: Icon(Icons.wc_outlined),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'female',
                            child: Text('Женский'),
                          ),
                          DropdownMenuItem(
                            value: 'male',
                            child: Text('Мужской'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => _gender = value);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _save,
                    child: Text(_isEditing ? 'Сохранить' : 'Добавить'),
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
