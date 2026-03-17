import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('关于')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '答辩计时器 Pro',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('版本 1.0.0'),
          const SizedBox(height: 8),
          const Text('一款专注于答辩计时的工具，帮助您更好地掌控时间。'),
          const SizedBox(height: 8),
          const Text('功能亮点：'),
          const SizedBox(height: 4),
          const Text('• 模板化计划创建（本科/研究生）'),
          const Text('• 实时计时与段落提醒（偏快/偏慢）'),
          const Text('• 提词器（自动滚动、字号/行距、锚点）'),
          const Text('• 用时报告（表格 + 导出图片分享）'),
          const Text('• Pro 解锁（无限计划 / 高清导出）'),
          const SizedBox(height: 8),
          const Text(
            '技术栈：Flutter + Riverpod + Hive + GoRouter + WakelockPlus + Screenshot + SharePlus + Vibration + AudioPlayers + InAppPurchase',
          ),
          const SizedBox(height: 12),
          const Text('法律与隐私'),
          const SizedBox(height: 4),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('隐私政策'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.privacy),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('用户协议'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.terms),
          ),
          const SizedBox(height: 8),
          const Text('© 2026 答辩计时器 Pro'),
        ],
      ),
    );
  }
}
