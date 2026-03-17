import 'package:flutter/material.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('隐私政策')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text(
            '隐私政策（简版）',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8),
          Text('更新时间：2026-03-17'),
          SizedBox(height: 12),
          Text('1. 数据存储'),
          SizedBox(height: 4),
          Text('• 本应用不需要账号登录。'),
          Text('• 计划、用时记录、提词器内容等数据仅保存在设备本地。'),
          SizedBox(height: 12),
          Text('2. 数据收集与共享'),
          SizedBox(height: 4),
          Text('• 本应用不收集个人身份信息，不进行广告追踪。'),
          Text('• 不会向第三方出售或共享您的数据。'),
          SizedBox(height: 12),
          Text('3. 内购与支付'),
          SizedBox(height: 4),
          Text('• 内购由 Apple/Google 平台提供并处理支付。'),
          Text('• 本应用仅接收购买结果，用于解锁功能。'),
          SizedBox(height: 12),
          Text('4. 分享与导出'),
          SizedBox(height: 4),
          Text('• 分享图片在本地生成后通过系统分享面板发送。'),
          Text('• 未授权时不会访问您的相册或文件。'),
          SizedBox(height: 12),
          Text('5. 变更'),
          SizedBox(height: 4),
          Text('• 隐私政策可能随功能更新而调整。'),
        ],
      ),
    );
  }
}
