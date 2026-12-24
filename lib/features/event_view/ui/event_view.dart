import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:org_parser/org_parser.dart';

import '../../../core/files/cubit/org_files_cubit.dart';
import '../../../entities/org_entry/entry_edit.dart';
import '../../../entities/org_entry/org_entry.dart';
import '../../../entities/todo_states/todo_states_ignored.dart';
import '../../../shared/ui/date_tile.dart';
import '../../../shared/ui/editor_dialog_shell.dart';
import '../../../util.dart';
import '../../date_picker/model/date_picker_cubit.dart';
import '../../date_picker/ui/open_date_picker.dart';

class EventView extends StatefulWidget {
  final OrgEntry entry;
  final OrgTimestamp timestamp;

  const EventView({super.key, required this.entry, required this.timestamp});

  @override
  State<EventView> createState() => _EventViewState();
}

class _EventViewState extends State<EventView> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.entry.title);
  late var _timestamp = widget.timestamp;
  late var _keyword = widget.entry.todoKeyword;
  var _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final edit = EntryEdit(
      newTitle: _title.text == widget.entry.title ? null : _title.text,
      oldTimestamp: widget.timestamp,
      newTimestamp: _timestamp == widget.timestamp ? null : _timestamp,
      newState: _keyword == widget.entry.todoKeyword
          ? null
          : (keyword: _keyword),
    );
    if (!edit.isEmpty) {
      setState(() => _saving = true);
      await context.read<OrgFilesCubit>().applyEdit(widget.entry, edit);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return DialogShell(
      title: context.l10n.edit_event,
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              TextFormField(
                key: const Key('TitleField'),
                controller: _title,
                decoration: InputDecoration(
                  labelText: context.l10n.event_title,
                ),
                textCapitalization: TextCapitalization.sentences,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) =>
                    validate(context.l10n, value, context.l10n.event_title),
              ),
              DateTile(
                key: const Key('datePickerButton'),
                label: context.l10n.when,
                title: _timestamp.toMarkup(),
                onTap: () => openDatePicker(
                  context,
                  DatePickerState.initial(_timestamp),
                  (newTimestamp) => setState(() => _timestamp = newTimestamp),
                ),
              ),
              _StatePicker(
                selected: _keyword,
                todoStates: context.select(
                  (OrgFilesCubit cubit) => cubit.state.todoStates,
                ),
                onSelected: (keyword) => setState(() => _keyword = keyword),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('CancelButton'),
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          key: const Key('SaveButton'),
          onPressed: _saving ? null : _save,
          child: Text(context.l10n.save),
        ),
      ],
    );
  }
}

class _StatePicker extends StatelessWidget {
  final String? selected;
  final OrgTodoStatesWithIgnored todoStates;
  final ValueChanged<String?> onSelected;

  const _StatePicker({
    required this.selected,
    required this.todoStates,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final keywords = <String?>[
      null,
      ...todoStates.todo,
      ...todoStates.done,
      if (selected != null &&
          !todoStates.todo.contains(selected) &&
          !todoStates.done.contains(selected))
        selected,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        DialogSectionLabel(context.l10n.todo_state),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final keyword in keywords)
              ChoiceChip(
                key: Key('State${keyword ?? 'None'}'),
                label: Text(keyword ?? context.l10n.todo_state_none),
                selected: keyword == selected,
                showCheckmark: false,
                selectedColor: colors.onSurface,
                labelStyle: TextStyle(
                  color: keyword == selected
                      ? colors.surface
                      : colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => onSelected(keyword),
              ),
          ],
        ),
      ],
    );
  }
}
