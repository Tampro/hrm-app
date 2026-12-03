import 'package:file_picker/file_picker.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/env.dart';
import '../../../core/ui/open_link.dart';
import '../ai_consent.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../ai_chat_controller.dart';
import '../data/ai_chat_models.dart';

/// Specom AI knowledge assistant: questions about internal rules and guides.
/// The question (and files) go to an external AI service: the privacy note
/// under the input and the warning on attachments are required.
class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final c = Get.find<AiChatController>();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _files = <AiAttachment>[];
  Worker? _follow;

  @override
  void initState() {
    super.initState();
    // Keep the newest text in view while the answer streams.
    _follow = ever(c.messages, (_) => _toBottom());
  }

  @override
  void dispose() {
    _follow?.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
      });

  Future<void> _send([String? text]) async {
    final question = text ?? _input.text;
    final files = List<AiAttachment>.of(_files);
    if (question.trim().isEmpty && files.isEmpty) return;
    if (!await _consent(AppLocalizations.of(context))) return;
    _input.clear();
    setState(_files.clear);
    await c.ask(question, files: files);
    _toBottom();
  }

  /// Asked once, before anything leaves the device for the third-party AI.
  Future<bool> _consent(AppLocalizations l) async {
    final consent = Get.find<AiConsent>();
    if (await consent.given) return true;
    if (!mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.privacy_tip_outlined),
        title: Text(l.aiConsentTitle),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.aiConsentBody),
          if (Env.privacyPolicyUrl.isNotEmpty)
            TestId(
              TestIds.privacyPolicyLink,
              child: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => openLink(Env.privacyPolicyUrl),
                child: Text(l.privacyPolicy),
              ),
            ),
        ]),
        actions: [
          TestId(TestIds.aiConsentCancel,
              child: TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel))),
          TestId(TestIds.aiConsentAccept,
              child: FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.aiConsentAccept))),
        ],
      ),
    );
    if (ok != true) return false;
    await consent.grant();
    return true;
  }

  Future<void> _attach(AppLocalizations l) async {
    if (!await _consent(l) || !mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.privacy_tip_outlined),
        content: Text(l.aiAttachWarning),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.continueLabel)),
        ],
      ),
    );
    if (ok != true) return;
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: AiAttachmentRules.allowedExtensions,
    );
    for (final f in picked) {
      if (_files.length >= AiAttachmentRules.maxFiles) {
        showError(l.aiTooManyFiles);
        break;
      }
      final problem = AiAttachmentRules.check((f.extension ?? '').replaceFirst('.', ''), await f.length() ?? 0);
      if (problem != null) {
        showError(problem == 'AIC_011' ? l.aiFileSize : l.aiFileType);
        continue;
      }
      final bytes = await f.readAsBytes();
      setState(() => _files.add(AiAttachment(name: f.name, bytes: bytes)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.aiAssistant, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(l.aiSubtitle, style: const TextStyle(fontSize: 12)),
        ]),
        actions: [
          TestId(
            TestIds.aiNew,
            child: IconButton(
              tooltip: l.aiNewConversation,
              icon: const Icon(Icons.add_comment_outlined),
              onPressed: () {
                c.newConversation();
                setState(_files.clear);
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: Obx(() => c.messages.isEmpty ? _empty(l) : _list(l))),
            _composer(l),
          ],
        ),
      ),
    );
  }

  Widget _empty(AppLocalizations l) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.smart_toy_outlined, size: 56, color: AppColors.accent),
          const SizedBox(height: 12),
          Text(l.aiSubtitle, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(l.aiNoErpData, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          for (final s in [l.aiSuggestion1, l.aiSuggestion2, l.aiSuggestion3])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(onPressed: () => _send(s), child: Text(s, textAlign: TextAlign.center)),
            ),
        ],
      );

  Widget _list(AppLocalizations l) => ListView.builder(
        controller: _scroll,
        padding: const EdgeInsets.all(12),
        itemCount: c.messages.length,
        itemBuilder: (_, i) => _bubble(l, i, c.messages[i]),
      );

  Widget _bubble(AppLocalizations l, int index, ChatMessage m) {
    final mine = m.role == ChatRole.user;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.85),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: mine ? AppColors.primary : const Color.fromARGB(255, 243, 240, 240),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Obx(() {
            final text = m.text.value;
            final error = m.error.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (m.files.isNotEmpty)
                  Wrap(spacing: 6, children: [
                    for (final f in m.files) Chip(avatar: const Icon(Icons.attach_file, size: 16), label: Text(f)),
                  ]),
                if (text.isNotEmpty)
                  TestId(
                    TestIds.aiMessage(index),
                    child: mine ? SelectableText(text) : MarkdownBody(data: text, selectable: true),
                  ),
                if (m.streaming.value)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                      const SizedBox(width: 8),
                      Text(l.aiAnswering, style: const TextStyle(color: Colors.grey)),
                    ]),
                  ),
                if (error != null)
                  TestId(
                    TestIds.aiError(index),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(error, style: const TextStyle(color: Colors.redAccent)),
                        if (m.errorCode.value != 'AIC_001' && index > 0)
                          TextButton.icon(
                            onPressed: c.busy.value ? null : () => _send(c.messages[index - 1].text.value),
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(l.aiRetry),
                          ),
                      ]),
                    ),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _composer(AppLocalizations l) => Material(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Obx(() {
            final busy = c.busy.value;
            return Column(mainAxisSize: MainAxisSize.min, children: [
              if (c.unavailable.value)
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(l.aiUnavailable, style: const TextStyle(color: Colors.redAccent)),
                ),
              if (_files.isNotEmpty)
                Wrap(spacing: 6, children: [
                  for (final f in _files)
                    InputChip(label: Text(f.name), onDeleted: busy ? null : () => setState(() => _files.remove(f))),
                ]),
              Row(children: [
                TestId(
                  TestIds.aiAttach,
                  child: IconButton(
                    tooltip: l.aiAttachWarning,
                    onPressed: busy ? null : () => _attach(l),
                    icon: const Icon(Icons.attach_file),
                  ),
                ),
                Expanded(
                  child: TestId(
                    TestIds.aiInput,
                    child: TextField(
                      controller: _input,
                      enabled: !busy && !c.unavailable.value,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 2000,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(hintText: l.aiAskHint, counterText: '', border: InputBorder.none),
                    ),
                  ),
                ),
                busy
                    ? TestId(
                        TestIds.aiStop,
                        child: IconButton(tooltip: l.aiStop, onPressed: c.stop, icon: const Icon(Icons.stop_circle)),
                      )
                    : TestId(
                        TestIds.aiSend,
                        child: IconButton(
                          tooltip: l.aiSend,
                          onPressed: c.unavailable.value ? null : _send,
                          icon: const Icon(Icons.send, color: AppColors.accent),
                        ),
                      ),
              ]),
              TestId(
                TestIds.aiPrivacyNote,
                child: Text(l.aiPrivacyNote, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ),
            ]);
          }),
        ),
      );
}
