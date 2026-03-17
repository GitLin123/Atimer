import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../controllers/pro_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pro = ref.watch(proControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          const ListTile(
            title: Text('购买与订阅'),
            dense: true,
          ),
          ListTile(
            title: const Text('Pro 状态'),
            subtitle: Text(pro.isPro ? '已解锁' : '未解锁'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.pro),
          ),
          ListTile(
            title: const Text('恢复购买'),
            subtitle: const Text('iOS 必备：Restore Purchases'),
            onTap: () => ref.read(proControllerProvider.notifier).restore(),
          ),
          const Divider(),
          const ListTile(
            title: Text('隐私与协议'),
            dense: true,
          ),
          ListTile(
            title: const Text('隐私政策'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.privacy),
          ),
          ListTile(
            title: const Text('用户协议'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.terms),
          ),
        ],
      ),
    );
  }
}
