import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:clone_whatsapp_round34/generated/l10n.dart';
import '../../../../core/routes/routes.dart';
import '../bloc/home_cubit.dart';

class StartConversationPage extends StatefulWidget {
  const StartConversationPage({super.key, this.isGroup = false});
  final bool isGroup;
  @override
  State<StartConversationPage> createState() => _StartConversationPageState();
}

class _StartConversationPageState extends State<StartConversationPage> {
  final _name = TextEditingController();
  final _phones = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _saving = false;
  String? _error;
  List<String> get _numbers => _phones.text
      .split(RegExp(r'[,;\n]'))
      .map((p) => p.replaceAll(RegExp(r'[\s()-]'), ''))
      .where((p) => p.isNotEmpty)
      .toSet()
      .toList();

  @override
  void dispose() {
    _name.dispose();
    _phones.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final cubit = context.read<HomeCubit>();
    final chat = widget.isGroup
        ? await cubit.createGroup(
            groupName: _name.text.trim(), memberNames: _numbers)
        : await cubit.openOrCreateDirectChat(
            name: _numbers.first, phone: _numbers.first);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = chat == null
          ? cubit.state.errorMessage ?? S.of(context).error_unknown
          : null;
    });
    if (chat == null) return;
    Navigator.of(context).pushReplacementNamed(RoutesName.chat, arguments: {
      'chatId': chat.id,
      'contactName': chat.name,
      'contactAvatar': chat.avatar,
      'isGroup': chat.isGroup,
      'isOnline': false,
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
          title:
              Text(widget.isGroup ? s.new_group_title : s.start_conversation)),
      body: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            Text(s.registered_numbers_help),
            const SizedBox(height: 24),
            if (widget.isGroup) ...[
              TextFormField(
                  controller: _name,
                  maxLength: 80,
                  decoration: InputDecoration(labelText: s.type_group_subject),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? s.required_field
                      : null),
              const SizedBox(height: 16),
            ],
            TextFormField(
                controller: _phones,
                keyboardType: widget.isGroup
                    ? TextInputType.multiline
                    : TextInputType.phone,
                minLines: widget.isGroup ? 3 : 1,
                maxLines: widget.isGroup ? 6 : 1,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                    labelText: s.international_phone,
                    hintText: '+201001234567'),
                validator: (_) => _numbers.isEmpty ||
                        _numbers.length > (widget.isGroup ? 49 : 1) ||
                        _numbers.any(
                            (p) => !RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(p))
                    ? s.phone_invalid_error
                    : null),
            if (_error != null)
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(_error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error))),
            const SizedBox(height: 24),
            FilledButton(
                onPressed: _saving ? null : _start,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(s.start_conversation)),
          ])),
    );
  }
}
