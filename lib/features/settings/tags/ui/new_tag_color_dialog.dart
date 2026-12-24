import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/settings/settings_cubit.dart';
import '../../../../core/tag_colors/tag_color.dart';
import '../../../../shared/ui/editor_dialog_shell.dart';
import '../../../../util.dart';
import 'tag_color_picker.dart';

class NewTagColorDialog extends StatefulWidget {
  const NewTagColorDialog({super.key});

  @override
  State<NewTagColorDialog> createState() => _NewTagColorDialogState();
}

class _NewTagColorDialogState extends State<NewTagColorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  late Color _color = nextTagColor(
    context.read<SettingsCubit>().state.tagColors,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsCubit = context.read<SettingsCubit>();

    return DialogShell(
      title: context.l10n.add_new_tag,
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: context.l10n.tag_name,
                  filled: true,
                ),
                validator: (value) => validate(
                  context.l10n,
                  value,
                  context.l10n.tag_name,
                  notIn: settingsCubit.state.tagColors.map((e) => e.tag),
                ),
              ),
              TagColorPicker(
                color: _color,
                onChanged: (color) => setState(() => _color = color),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          key: const Key('newtag_savebutton'),
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            final navigator = Navigator.of(context);
            await settingsCubit.addTagColor(TagColor(_name.text, _color));
            navigator.pop();
          },
          child: Text(context.l10n.save),
        ),
      ],
    );
  }
}
