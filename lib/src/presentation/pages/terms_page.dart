import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('用户协议')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text(
            '用户协议（简版）',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8),
          Text('更新时间：2026-03-17'),
          SizedBox(height: 12),
          Text('1. 服务说明'),
          SizedBox(height: 4),
          Text('• 本应用提供分段计时、提词器与用时报告等功能。'),
          Text('• 功能可能随版本升级而调整。'),
          SizedBox(height: 12),
          Text('2. 付费功能'),
          SizedBox(height: 4),
          Text('• Pro 为一次性买断内购，解锁高级功能。'),
          Text('• 付款与退款政策以 Apple/Google 平台规则为准。'),
          SizedBox(height: 12),
          Text('3. 责任限制'),
          SizedBox(height: 4),
          Text('• 本应用用于辅助计时，结果仅供参考。'),
          Text('• 因使用本应用产生的直接或间接损失不承担赔偿责任。'),
          SizedBox(height: 12),
          Text('4. 终止与变更'),
          SizedBox(height: 4),
          Text('• 我们保留随时修改或终止部分功能的权利。'),
        ],
      ),
    );
  }
}
