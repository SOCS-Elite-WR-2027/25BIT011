import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../providers/app_state_controller.dart';

class DataManagementSection extends StatelessWidget {
  const DataManagementSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppStateScope.of(context);
    return Column(
      children: <Widget>[
        ListTile(
          leading: const Icon(Icons.upload_outlined),
          title: const Text(AppStrings.exportBackup),
          subtitle: const Text(AppStrings.exportReady),
          onTap: () => _export(context, controller),
        ),
        ListTile(
          leading: const Icon(Icons.download_outlined),
          title: const Text(AppStrings.importBackup),
          subtitle: const Text(AppStrings.backupJson),
          onTap: () => _import(context, controller),
        ),
        ListTile(
          leading: const Icon(Icons.restore_outlined),
          title: const Text(AppStrings.resetDemoData),
          subtitle: const Text(AppStrings.resetDemoDataConfirmBody),
          onTap: () => _confirmReset(context, controller),
        ),
      ],
    );
  }

  Future<void> _export(BuildContext context, AppStateController controller) async {
    final json = await controller.exportBackupJson();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.exportBackup),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(child: SelectableText(json, style: const TextStyle(fontSize: 12))),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(context), child: const Text(AppStrings.close)),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.copied)));
              }
            },
            icon: const Icon(Icons.copy_all_outlined),
            label: const Text(AppStrings.copyJson),
          ),
        ],
      ),
    );
  }

  Future<void> _import(BuildContext context, AppStateController controller) async {
    final textController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.importBackup),
        content: TextField(
          controller: textController,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText: AppStrings.pasteBackupHint,
            border: OutlineInputBorder(),
          ),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(AppStrings.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text(AppStrings.import)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await controller.importBackupJson(textController.text.trim());
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.importSuccess)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(AppStrings.importFailed)));
      }
    }
  }

  Future<void> _confirmReset(BuildContext context, AppStateController controller) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.resetDemoDataConfirmTitle),
        content: const Text(AppStrings.resetDemoDataConfirmBody),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(AppStrings.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text(AppStrings.reset)),
        ],
      ),
    );
    if (ok == true) {
      await controller.reset();
    }
  }
}
